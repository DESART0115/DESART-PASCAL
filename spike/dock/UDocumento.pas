{ Desart Pascal IDE
  Copyright (C) 2026 DESART0115

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see <https://www.gnu.org/licenses/>.
}

unit UDocumento;
{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Contnrs, IniFiles, Graphics, SynEdit, SynEditMarks, UWidgets, UEditor, UTraza;

type
  { Un archivo abierto en la IDE. Cada documento tiene su propio editor y,
    opcionalmente, su propio formulario de diseno. }
  TDocumento = class
  public
    Archivo: string;      { ruta completa; vacia si no se ha guardado }
    Nombre: string;       { nombre visible (sin el asterisco de modificado) }
    Modificado: Boolean;
    Vista: Integer;       { 0 = codigo, 1 = formulario }
    Editor: TSynEdit;
    Hoja: THojaDiseno;    { nil si el documento no tiene formulario }
    Trazas: TObjectList;  { de TTrazapunto: marcadores de linea }
    Sistema: TSistemaTrazas; { configuracion unica de todas las trazas }
    SistemaRuta: string; { ruta del fichero de configuracion de la traza (.pt) }
    Breakpoints: TObjectList; { de TBreakpoint }
    constructor Create(AOwner: TComponent; const ATexto, ANombre: string;
      AConForm: Boolean; const ARect: TRect);
    destructor Destroy; override;
    function NombreMostrar: string;
    function TrazaEnLinea(ALinea: Integer): TTrazapunto;
    function TieneTraza(ALinea: Integer): Boolean;
    function TieneBreakpoint(ALinea: Integer): Boolean;
    procedure AlternarBreakpoint(ALinea: Integer);
    procedure AgregarTraza(ALinea: Integer);
    procedure QuitarTrazas(ALinea: Integer);
    procedure CargarSistema;
    procedure GuardarSistema;
    function RutaSistemaDe(const AP: string): string;
    procedure SincronizarTrazas;
  end;

implementation

{ Codifica saltos de linea para poder guardarlos en un INI de una sola linea. }
function CodificarMultilinea(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(S) do
    case S[i] of
      '\': Result := Result + '\\';
      #13: Result := Result + '\r';
      #10: Result := Result + '\n';
    else
      Result := Result + S[i];
    end;
end;

function DecodificarMultilinea(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  i := 1;
  while i <= Length(S) do
  begin
    if S[i] = '\' then
    begin
      if (i < Length(S)) and (S[i + 1] = 'r') then
      begin Result := Result + #13; Inc(i, 2); end
      else if (i < Length(S)) and (S[i + 1] = 'n') then
      begin Result := Result + #10; Inc(i, 2); end
      else if (i < Length(S)) and (S[i + 1] = '\') then
      begin Result := Result + '\'; Inc(i, 2); end
      else
      begin Result := Result + S[i]; Inc(i); end;
    end
    else
    begin Result := Result + S[i]; Inc(i); end;
  end;
end;

constructor TDocumento.Create(AOwner: TComponent; const ATexto, ANombre: string;
  AConForm: Boolean; const ARect: TRect);
begin
  inherited Create;
  Archivo := '';
  Nombre := ANombre;
  if Nombre = '' then Nombre := 'Sin titulo';
  Modificado := False;
  Vista := 0;
  Trazas := TObjectList.Create(True);
  Sistema := TSistemaTrazas.Create;
  SistemaRuta := '';
  Breakpoints := TObjectList.Create(True);

  Editor := CrearEditor(AOwner);
  Editor.Lines.Text := ATexto;

  if AConForm then
  begin
    Hoja := THojaDiseno.Create(AOwner);
    Hoja.FormRect := ARect;
    Hoja.Titulo := 'Formulario1';
  end
  else
    Hoja := nil;
end;

destructor TDocumento.Destroy;
begin
  Trazas.Free;
  Sistema.Free;
  Breakpoints.Free;
  if Editor <> nil then
  begin
    Editor.OnChange := nil;
    Editor.OnStatusChange := nil;
    Editor.Free;
  end;
  if Hoja <> nil then Hoja.Free;
  inherited Destroy;
end;

function TDocumento.NombreMostrar: string;
begin
  Result := Nombre;
  if Result = '' then Result := 'Sin titulo';
  if Modificado then Result := Result + ' *';
end;

function TDocumento.TrazaEnLinea(ALinea: Integer): TTrazapunto;
var
  i: Integer;
  t: TTrazapunto;
begin
  Result := nil;
  if Trazas = nil then Exit;
  for i := 0 to Trazas.Count - 1 do
  begin
    t := TTrazapunto(Trazas[i]);
    if t.Linea = ALinea then begin Result := t; Exit; end;
  end;
end;

function TDocumento.TieneTraza(ALinea: Integer): Boolean;
begin
  Result := TrazaEnLinea(ALinea) <> nil;
end;

function TDocumento.TieneBreakpoint(ALinea: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  if Breakpoints = nil then Exit;
  for i := 0 to Breakpoints.Count - 1 do
    if TBreakpoint(Breakpoints[i]).Linea = ALinea then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TDocumento.AlternarBreakpoint(ALinea: Integer);
var
  i: Integer;
begin
  if Breakpoints = nil then Exit;
  for i := 0 to Breakpoints.Count - 1 do
    if TBreakpoint(Breakpoints[i]).Linea = ALinea then
    begin
      Breakpoints.Delete(i);
      Exit;
    end;
  Breakpoints.Add(TBreakpoint.Create(ALinea));
end;

procedure TDocumento.AgregarTraza(ALinea: Integer);
begin
  if Trazas = nil then Exit;
  if TrazaEnLinea(ALinea) = nil then
    Trazas.Add(TTrazapunto.Create(ALinea));
end;

procedure TDocumento.QuitarTrazas(ALinea: Integer);
var
  i, k: Integer;
  m: TSynEditMark;
begin
  if Trazas = nil then Exit;
  for i := Trazas.Count - 1 downto 0 do
    if TTrazapunto(Trazas[i]).Linea = ALinea then
    begin
      { Evitar que una marca quede apuntando a un objeto ya liberado. }
      if Editor <> nil then
        for k := 0 to Editor.Marks.Count - 1 do
        begin
          m := Editor.Marks[k];
          if (m is TMarcaDesart) and (TMarcaDesart(m).Dato = Trazas[i]) then
            TMarcaDesart(m).Dato := nil;
        end;
      Trazas.Delete(i);
    end;
end;

{ Ruta del fichero de configuracion de la traza (.pt) asociado a un fuente. }
function TDocumento.RutaSistemaDe(const AP: string): string;
begin
  if AP = '' then Exit('');
  Result := IncludeTrailingPathDelimiter(ExtractFileDir(AP)) +
    ChangeFileExt(ExtractFileName(AP), 'pt');
end;

{ Carga el sistema de trazas desde su fichero .pt (si existe). }
procedure TDocumento.CargarSistema;
var
  ini: TIniFile;
  ruta: string;
  ntr, nbr, i, ncomp, ciComp: Integer;
  s: string;
  p: Integer;
  t: TTrazapunto;
  b: TBreakpoint;
  cc: TDesComp;
begin
  if Sistema = nil then Sistema := TSistemaTrazas.Create;
  if SistemaRuta = '' then Exit;
  ruta := SistemaRuta;
  if not FileExists(ruta) then Exit;
  ini := TIniFile.Create(ruta);
  try
    Sistema.Creado := ini.ReadInteger('Trazas', 'Creado', 0) = 1;
    Sistema.Activo := ini.ReadInteger('Trazas', 'Activo', 1) = 1;
    Sistema.Texto := ini.ReadString('Trazas', 'Texto', '');
    Sistema.Variable := ini.ReadString('Trazas', 'Variable', '');
    Sistema.Valor := ini.ReadInteger('Trazas', 'Valor', 1);
    Sistema.Nivel := TNivelTraza(ini.ReadInteger('Trazas', 'Nivel', Ord(ntInfo)));
    Sistema.IncluirFechaHora := ini.ReadInteger('Trazas', 'FechaHora', 1) = 1;
    Sistema.IncluirProc := ini.ReadInteger('Trazas', 'Proc', 1) = 1;
    ntr := ini.ReadInteger('Marcas', 'TrazaCount', 0);
    for i := 0 to ntr - 1 do
    begin
      s := ini.ReadString('Marcas', 'Traza' + IntToStr(i), '');
      p := Pos('|', s);
      if (p > 0) then
      begin
        t := TTrazapunto.Create(StrToInt(Trim(Copy(s, 1, p - 1))));
        t.Activa := StrToBoolDef(Trim(Copy(s, p + 1, MaxInt)), True);
        Trazas.Add(t);
      end;
    end;
    nbr := ini.ReadInteger('Breaks', 'BreakCount', 0);
    for i := 0 to nbr - 1 do
    begin
      s := ini.ReadString('Breaks', 'Break' + IntToStr(i), '');
      p := Pos('|', s);
      if (p > 0) then
      begin
        b := TBreakpoint.Create(StrToInt(Trim(Copy(s, 1, p - 1))));
        b.Activo := StrToBoolDef(Trim(Copy(s, p + 1, MaxInt)), True);
        Breakpoints.Add(b);
      end;
    end;
    if Hoja <> nil then
    begin
      Hoja.FormRect := Rect(
        ini.ReadInteger('Form', 'Left', Hoja.FormRect.Left),
        ini.ReadInteger('Form', 'Top', Hoja.FormRect.Top),
        ini.ReadInteger('Form', 'Right', Hoja.FormRect.Right),
        ini.ReadInteger('Form', 'Bottom', Hoja.FormRect.Bottom));
      Hoja.Titulo := ini.ReadString('Form', 'Titulo', Hoja.Titulo);
      ncomp := ini.ReadInteger('Form', 'CompCount', 0);
      for i := 0 to ncomp - 1 do
      begin
        s := ini.ReadString('Comp' + IntToStr(i), 'Tipo', '');
        if s = '' then Continue;
        ciComp := Hoja.AgregarComponente(
          s,
          ini.ReadString('Comp' + IntToStr(i), 'Nombre', s + IntToStr(i+1)),
          DecodificarMultilinea(ini.ReadString('Comp' + IntToStr(i), 'Caption', s)),
          Rect(
            ini.ReadInteger('Comp' + IntToStr(i), 'Left', 8),
            ini.ReadInteger('Comp' + IntToStr(i), 'Top', 8),
            ini.ReadInteger('Comp' + IntToStr(i), 'Right', 80),
            ini.ReadInteger('Comp' + IntToStr(i), 'Bottom', 30)));
        cc := Hoja.Comps[ciComp];
        cc.Texto := DecodificarMultilinea(ini.ReadString('Comp' + IntToStr(i), 'Texto', cc.Caption));
        cc.Marcado := ini.ReadBool('Comp' + IntToStr(i), 'Marcado', False);
        cc.Items := DecodificarMultilinea(ini.ReadString('Comp' + IntToStr(i), 'Items', ''));
        cc.Visible := ini.ReadBool('Comp' + IntToStr(i), 'Visible', True);
        cc.Enabled := ini.ReadBool('Comp' + IntToStr(i), 'Enabled', True);
        cc.Hint := DecodificarMultilinea(ini.ReadString('Comp' + IntToStr(i), 'Hint', ''));
        cc.TabOrder := ini.ReadInteger('Comp' + IntToStr(i), 'TabOrder', i);
        cc.Locked := ini.ReadBool('Comp' + IntToStr(i), 'Locked', False);
        cc.Color := TColor(ini.ReadInteger('Comp' + IntToStr(i), 'Color', Integer(clDefault)));
        cc.AutoSizeC := ini.ReadBool('Comp' + IntToStr(i), 'AutoSizeC', cc.Tipo = 'Label');
        cc.WordWrapC := ini.ReadBool('Comp' + IntToStr(i), 'WordWrapC', False);
        cc.ReadOnlyC := ini.ReadBool('Comp' + IntToStr(i), 'ReadOnlyC', False);
        cc.TransparentC := ini.ReadBool('Comp' + IntToStr(i), 'TransparentC', cc.Tipo = 'Label');
        cc.DefaultC := ini.ReadBool('Comp' + IntToStr(i), 'DefaultC', False);
        cc.CancelC := ini.ReadBool('Comp' + IntToStr(i), 'CancelC', False);
        cc.Alignment := ini.ReadString('Comp' + IntToStr(i), 'Alignment', 'taLeftJustify');
        cc.TextHint := ini.ReadString('Comp' + IntToStr(i), 'TextHint', '');
        cc.MaxLength := ini.ReadInteger('Comp' + IntToStr(i), 'MaxLength', 0);
        cc.ModalResult := ini.ReadInteger('Comp' + IntToStr(i), 'ModalResult', 0);
        cc.ActionName := DecodificarMultilinea(ini.ReadString('Comp' + IntToStr(i), 'ActionName', ''));
        Hoja.Comps[ciComp] := cc;
      end;
      Hoja.SincronizarTodos;
    end;
  finally
    ini.Free;
  end;
end;

{ Guarda el sistema de trazas en su fichero .pt y crea el fichero de
  documentacion asociado (.doc) si todavia no existia. }
procedure TDocumento.GuardarSistema;
var
  ini: TIniFile;
  rutaDoc: string;
  doc: TStringList;
  i: Integer;
begin
  if Sistema = nil then Sistema := TSistemaTrazas.Create;
  if SistemaRuta = '' then Exit;
  ForceDirectories(IncludeTrailingPathDelimiter(ExtractFileDir(SistemaRuta)));
  ini := TIniFile.Create(SistemaRuta);
  try
    ini.WriteInteger('Trazas', 'Creado', Ord(Sistema.Creado));
    ini.WriteInteger('Trazas', 'Activo', Ord(Sistema.Activo));
    ini.WriteString('Trazas', 'Texto', Sistema.Texto);
    ini.WriteString('Trazas', 'Variable', Sistema.Variable);
    ini.WriteInteger('Trazas', 'Valor', Sistema.Valor);
    ini.WriteInteger('Trazas', 'Nivel', Ord(Sistema.Nivel));
    ini.WriteInteger('Trazas', 'FechaHora', Ord(Sistema.IncluirFechaHora));
    ini.WriteInteger('Trazas', 'Proc', Ord(Sistema.IncluirProc));
    ini.WriteInteger('Marcas', 'TrazaCount', Trazas.Count);
    for i := 0 to Trazas.Count - 1 do
      ini.WriteString('Marcas', 'Traza' + IntToStr(i),
        IntToStr(TTrazapunto(Trazas[i]).Linea) + '|' + BoolToStr(TTrazapunto(Trazas[i]).Activa));
    ini.WriteInteger('Breaks', 'BreakCount', Breakpoints.Count);
    for i := 0 to Breakpoints.Count - 1 do
      ini.WriteString('Breaks', 'Break' + IntToStr(i),
        IntToStr(TBreakpoint(Breakpoints[i]).Linea) + '|' + BoolToStr(TBreakpoint(Breakpoints[i]).Activo));
    if Hoja <> nil then
    begin
      ini.WriteInteger('Form', 'Left', Hoja.FormRect.Left);
      ini.WriteInteger('Form', 'Top', Hoja.FormRect.Top);
      ini.WriteInteger('Form', 'Right', Hoja.FormRect.Right);
      ini.WriteInteger('Form', 'Bottom', Hoja.FormRect.Bottom);
      ini.WriteString('Form', 'Titulo', Hoja.Titulo);
      ini.WriteInteger('Form', 'CompCount', Hoja.CompCount);
      for i := 0 to Hoja.CompCount - 1 do
      begin
        ini.WriteString('Comp' + IntToStr(i), 'Tipo', Hoja.Comps[i].Tipo);
        ini.WriteString('Comp' + IntToStr(i), 'Nombre', Hoja.Comps[i].Nombre);
        ini.WriteString('Comp' + IntToStr(i), 'Caption', CodificarMultilinea(Hoja.Comps[i].Caption));
        ini.WriteString('Comp' + IntToStr(i), 'Texto', CodificarMultilinea(Hoja.Comps[i].Texto));
        ini.WriteInteger('Comp' + IntToStr(i), 'Left', Hoja.Comps[i].R.Left);
        ini.WriteInteger('Comp' + IntToStr(i), 'Top', Hoja.Comps[i].R.Top);
        ini.WriteInteger('Comp' + IntToStr(i), 'Right', Hoja.Comps[i].R.Right);
        ini.WriteInteger('Comp' + IntToStr(i), 'Bottom', Hoja.Comps[i].R.Bottom);
        ini.WriteBool('Comp' + IntToStr(i), 'Marcado', Hoja.Comps[i].Marcado);
        ini.WriteString('Comp' + IntToStr(i), 'Items', CodificarMultilinea(Hoja.Comps[i].Items));
        ini.WriteBool('Comp' + IntToStr(i), 'Visible', Hoja.Comps[i].Visible);
        ini.WriteBool('Comp' + IntToStr(i), 'Enabled', Hoja.Comps[i].Enabled);
        ini.WriteString('Comp' + IntToStr(i), 'Hint', CodificarMultilinea(Hoja.Comps[i].Hint));
        ini.WriteInteger('Comp' + IntToStr(i), 'TabOrder', Hoja.Comps[i].TabOrder);
        ini.WriteBool('Comp' + IntToStr(i), 'Locked', Hoja.Comps[i].Locked);
        ini.WriteInteger('Comp' + IntToStr(i), 'Color', Integer(Hoja.Comps[i].Color));
        ini.WriteBool('Comp' + IntToStr(i), 'AutoSizeC', Hoja.Comps[i].AutoSizeC);
        ini.WriteBool('Comp' + IntToStr(i), 'WordWrapC', Hoja.Comps[i].WordWrapC);
        ini.WriteBool('Comp' + IntToStr(i), 'ReadOnlyC', Hoja.Comps[i].ReadOnlyC);
        ini.WriteBool('Comp' + IntToStr(i), 'TransparentC', Hoja.Comps[i].TransparentC);
        ini.WriteBool('Comp' + IntToStr(i), 'DefaultC', Hoja.Comps[i].DefaultC);
        ini.WriteBool('Comp' + IntToStr(i), 'CancelC', Hoja.Comps[i].CancelC);
        ini.WriteString('Comp' + IntToStr(i), 'Alignment', Hoja.Comps[i].Alignment);
        ini.WriteString('Comp' + IntToStr(i), 'TextHint', Hoja.Comps[i].TextHint);
        ini.WriteInteger('Comp' + IntToStr(i), 'MaxLength', Hoja.Comps[i].MaxLength);
        ini.WriteInteger('Comp' + IntToStr(i), 'ModalResult', Hoja.Comps[i].ModalResult);
        ini.WriteString('Comp' + IntToStr(i), 'ActionName', CodificarMultilinea(Hoja.Comps[i].ActionName));
      end;
    end;
  finally
    ini.Free;
  end;
  rutaDoc := SistemaRuta;
  ChangeFileExt(rutaDoc, 'doc');
  if not FileExists(rutaDoc) then
  begin
    doc := TStringList.Create;
    try
      doc.Text :=
        'Documentacion del sistema de trazas - ' + Nombre + #13#10 +
        'Configuracion: ' + SistemaRuta + #13#10 +
        'Niveles: INFO, ADVERTENCIA, ERROR, CRITICO' + #13#10;
      doc.SaveToFile(rutaDoc);
    finally
      doc.Free;
    end;
  end;
end;

{ Las marcas del editor se mueven solas al insertar/borrar lineas, pero la
  lista Trazas guarda numeros fijos. Esto vuelve a leer la linea real de cada
  marca (asociada por Dato) antes de instrumentar o editar. }
procedure TDocumento.SincronizarTrazas;
var
  i: Integer;
  m: TSynEditMark;
begin
  if (Editor = nil) or (Trazas = nil) then Exit;
  for i := 0 to Editor.Marks.Count - 1 do
  begin
    m := Editor.Marks[i];
    if (m is TMarcaDesart) and (TMarcaDesart(m).Tipo = tmTraza) and
       (TMarcaDesart(m).Dato is TTrazapunto) then
      TTrazapunto(TMarcaDesart(m).Dato).Linea := m.Line;
  end;
end;

end.
