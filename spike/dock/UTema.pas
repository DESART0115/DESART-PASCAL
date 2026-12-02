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

unit UTema;
{$mode delphi}{$H+}

interface

uses
  Graphics, SysUtils, IniFiles;

type
  TSintaxis = record
    Texto: TColor;
    Comentario: TColor;
    Cadena: TColor;
    Numero: TColor;
    Reservada: TColor;
    Identificador: TColor;
  end;

  TTema = record
    Nombre: string;
    Fondo: TColor;
    Panel: TColor;
    PanelAlt: TColor;
    Borde: TColor;
    Texto: TColor;
    TextoSuave: TColor;
    Acento: TColor;
    Seleccion: TColor;
    Editor: TColor;
    Sintaxis: TSintaxis;
  end;

var
  TemaActual: TTema;
  Temas: array[0..4] of TTema;

function Hx(const S: string): TColor;
procedure CargarTemas;
procedure CargarTemaUsuario(const Ruta: string);

implementation

function Hx(const S: string): TColor;
var
  h: string;
  r, g, b: Integer;
begin
  h := StringReplace(S, '#', '', []);
  r := StrToInt('$' + Copy(h, 1, 2));
  g := StrToInt('$' + Copy(h, 3, 2));
  b := StrToInt('$' + Copy(h, 5, 2));
  Result := TColor(r or (g shl 8) or (b shl 16));
end;

procedure CargarTemas;
begin
  { 0 - Oscuro }
  with Temas[0] do
  begin
    Nombre     := 'Oscuro';
    Fondo      := Hx('1E1E1E');
    Panel      := Hx('252526');
    PanelAlt   := Hx('2D2D30');
    Borde      := Hx('3F3F46');
    Texto      := Hx('D4D4D4');
    TextoSuave := Hx('9A9A9A');
    Acento     := Hx('0E639C');
    Seleccion  := Hx('264F78');
    Editor     := Hx('1E1E1E');
    Sintaxis.Texto         := Hx('D4D4D4');
    Sintaxis.Comentario    := Hx('6A9955');
    Sintaxis.Cadena        := Hx('CE9178');
    Sintaxis.Numero        := Hx('B5CEA8');
    Sintaxis.Reservada     := Hx('569CD6');
    Sintaxis.Identificador := Hx('DCDCAA');
  end;

  { 1 - Claro }
  with Temas[1] do
  begin
    Nombre     := 'Claro';
    Fondo      := Hx('FFFFFF');
    Panel      := Hx('F3F3F3');
    PanelAlt   := Hx('E7E7E7');
    Borde      := Hx('D0D0D0');
    Texto      := Hx('1F1F1F');
    TextoSuave := Hx('6A6A6A');
    Acento     := Hx('0078D4');
    Seleccion  := Hx('CCE4F7');
    Editor     := Hx('FFFFFF');
    Sintaxis.Texto         := Hx('1F1F1F');
    Sintaxis.Comentario    := Hx('008000');
    Sintaxis.Cadena        := Hx('A31515');
    Sintaxis.Numero        := Hx('098658');
    Sintaxis.Reservada     := Hx('0000FF');
    Sintaxis.Identificador := Hx('1F1F1F');
  end;

  { 2 - Godot }
  with Temas[2] do
  begin
    Nombre     := 'Godot';
    Fondo      := Hx('323232');
    Panel      := Hx('3B3B3B');
    PanelAlt   := Hx('454545');
    Borde      := Hx('212121');
    Texto      := Hx('E0E0E0');
    TextoSuave := Hx('A0A0A0');
    Acento     := Hx('478CBF');
    Seleccion  := Hx('4A6C88');
    Editor     := Hx('2A2A2A');
    Sintaxis.Texto         := Hx('E0E0E0');
    Sintaxis.Comentario    := Hx('7FAF7F');
    Sintaxis.Cadena        := Hx('E9C46A');
    Sintaxis.Numero        := Hx('C3A6FF');
    Sintaxis.Reservada     := Hx('57A5E0');
    Sintaxis.Identificador := Hx('E0E0E0');
  end;

  { 3 - Pastel }
  with Temas[3] do
  begin
    Nombre     := 'Pastel';
    Fondo      := Hx('FDF6F0');
    Panel      := Hx('F7EDE6');
    PanelAlt   := Hx('EFE2D8');
    Borde      := Hx('DCC9BC');
    Texto      := Hx('4A3F3A');
    TextoSuave := Hx('8A7A72');
    Acento     := Hx('D98E73');
    Seleccion  := Hx('F3D3C6');
    Editor     := Hx('FFFBF7');
    Sintaxis.Texto         := Hx('4A3F3A');
    Sintaxis.Comentario    := Hx('A08A7E');
    Sintaxis.Cadena        := Hx('B06A4F');
    Sintaxis.Numero        := Hx('8A6D3B');
    Sintaxis.Reservada     := Hx('7A5AA0');
    Sintaxis.Identificador := Hx('2F6F6A');
  end;

  { 4 - USUARIO (arranca como copia de Oscuro) }
  Temas[4] := Temas[0];
  Temas[4].Nombre := 'USUARIO';

  TemaActual := Temas[0];
end;

procedure CargarTemaUsuario(const Ruta: string);
var
  ini: TIniFile;

  function Leer(const Sec, Clave: string; Def: TColor): TColor;
  var
    s: string;
  begin
    s := ini.ReadString(Sec, Clave, '');
    if s = '' then Result := Def else Result := Hx(s);
  end;

begin
  if not FileExists(Ruta) then Exit;
  ini := TIniFile.Create(Ruta);
  try
    with Temas[4] do
    begin
      Fondo      := Leer('Shell', 'Fondo', Fondo);
      Panel      := Leer('Shell', 'Panel', Panel);
      PanelAlt   := Leer('Shell', 'PanelAlt', PanelAlt);
      Borde      := Leer('Shell', 'Borde', Borde);
      Texto      := Leer('Shell', 'Texto', Texto);
      TextoSuave := Leer('Shell', 'TextoSuave', TextoSuave);
      Acento     := Leer('Shell', 'Acento', Acento);
      Seleccion  := Leer('Shell', 'Seleccion', Seleccion);
      Editor     := Leer('Shell', 'Editor', Editor);
      Sintaxis.Texto         := Leer('Sintaxis', 'Texto', Sintaxis.Texto);
      Sintaxis.Comentario    := Leer('Sintaxis', 'Comentario', Sintaxis.Comentario);
      Sintaxis.Cadena        := Leer('Sintaxis', 'Cadena', Sintaxis.Cadena);
      Sintaxis.Numero        := Leer('Sintaxis', 'Numero', Sintaxis.Numero);
      Sintaxis.Reservada     := Leer('Sintaxis', 'Reservada', Sintaxis.Reservada);
      Sintaxis.Identificador := Leer('Sintaxis', 'Identificador', Sintaxis.Identificador);
    end;
  finally
    ini.Free;
  end;
end;

end.
