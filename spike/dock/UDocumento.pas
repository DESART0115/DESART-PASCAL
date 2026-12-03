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
  Classes, SysUtils, Types, Contnrs, SynEdit, UWidgets, UEditor, UTraza;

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
  end;

implementation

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
  i: Integer;
begin
  if Trazas = nil then Exit;
  for i := Trazas.Count - 1 downto 0 do
    if TTrazapunto(Trazas[i]).Linea = ALinea then
      Trazas.Delete(i);
end;

end.
