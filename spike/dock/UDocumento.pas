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
  Classes, SysUtils, Types, Contnrs, SynEdit, UWidgets, UEditor;

type
  TTrazapunto = class
  public
    Linea: Integer;       { línea 1-based en el editor }
    Activa: Boolean;
    Expresion: string;    { expresiones/valores a mostrar, ej: i, nombre }
    ContadorId: string;   { id del contador, ej: bucle1 }
    CadaN: Integer;       { 0 o 1 = siempre; >1 = cada N pases }
    IncluirHora: Boolean;
    IncluirFecha: Boolean;
    IncluirProc: Boolean; { incluir nombre de función/procedure }
  end;

  { Un archivo abierto en la IDE. Cada documento tiene su propio editor y,
    opcionalmente, su propio formulario de dise��o. }
  TDocumento = class
  public
    Archivo: string;      { ruta completa; vacia si no se ha guardado }
    Nombre: string;       { nombre visible (sin el asterisco de modificado) }
    Modificado: Boolean;
    Vista: Integer;       { 0 = codigo, 1 = formulario }
    Editor: TSynEdit;
    Hoja: THojaDiseno;    { nil si el documento no tiene formulario }
    Trazas: TObjectList;  { de TTrazapunto }
    constructor Create(AOwner: TComponent; const ATexto, ANombre: string;
      AConForm: Boolean; const ARect: TRect);
    destructor Destroy; override;
    function NombreMostrar: string;
    function TrazaEnLinea(ALinea: Integer): TTrazapunto;
  end;

implementation

constructor TDocumento.Create(AOwner: TComponent; const ATexto, ANombre: string;
  AConForm: Boolean; const ARect: TRect);
begin
  inherited Create;
  Archivo := '';
  Nombre := ANombre;
  if Nombre = '' then Nombre := 'Sin t��tulo';
  Modificado := False;
  Vista := 0;
  Trazas := TObjectList.Create(True);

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
  if Result = '' then Result := 'Sin t��tulo';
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

end.
