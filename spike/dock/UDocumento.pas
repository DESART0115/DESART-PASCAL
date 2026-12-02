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
  Classes, SysUtils, Types, SynEdit, UWidgets, UEditor;

type
  { Un archivo abierto en la IDE. Cada documento tiene su propio editor y,
    opcionalmente, su propio formulario de diseño. }
  TDocumento = class
  public
    Archivo: string;      { ruta completa; vacia si no se ha guardado }
    Nombre: string;       { nombre visible (sin el asterisco de modificado) }
    Modificado: Boolean;
    Vista: Integer;       { 0 = codigo, 1 = formulario }
    Editor: TSynEdit;
    Hoja: THojaDiseno;    { nil si el documento no tiene formulario }
    constructor Create(AOwner: TComponent; const ATexto, ANombre: string;
      AConForm: Boolean; const ARect: TRect);
    destructor Destroy; override;
    function NombreMostrar: string;
  end;

implementation

constructor TDocumento.Create(AOwner: TComponent; const ATexto, ANombre: string;
  AConForm: Boolean; const ARect: TRect);
begin
  inherited Create;
  Archivo := '';
  Nombre := ANombre;
  if Nombre = '' then Nombre := 'Sin título';
  Modificado := False;
  Vista := 0;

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
  if Result = '' then Result := 'Sin título';
  if Modificado then Result := Result + ' *';
end;

end.
