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

unit UEditor;
{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Graphics, SynEdit, SynGutterLineNumber, SynHighlighterPas, UTema;

function CrearEditor(AOwner: TComponent): TSynEdit;
procedure AplicarTemaEditor(E: TSynEdit);
procedure AlinearComentarios(E: TSynEdit);
function TextoDemo: string;
function TextoNuevo: string;

implementation

function CrearEditor(AOwner: TComponent): TSynEdit;
var
  p: TSynGutterLineNumber;
begin
  Result := TSynEdit.Create(AOwner);
  Result.Font.Name := 'Consolas';
  Result.Font.Size := 10;
  Result.TabWidth := 4;
  Result.Gutter.Visible := True;
  Result.Gutter.MarksPart.Visible := True;
  Result.Gutter.MarksPart.Width := 14;
  p := Result.Gutter.LineNumberPart;
  if Assigned(p) then
  begin
    p.DigitCount := 3;
    p.AutoSize := True;
    p.LeadingZeros := False;
  end;
  Result.Highlighter := TSynPasSyn.Create(Result);
  AplicarTemaEditor(Result);
end;

procedure AplicarTemaEditor(E: TSynEdit);
var
  s: TSintaxis;
  p: TSynGutterLineNumber;
begin
  s := TemaActual.Sintaxis;
  E.Color := TemaActual.Editor;
  E.Font.Color := s.Texto;
  E.Gutter.Color := TemaActual.PanelAlt;
  p := E.Gutter.LineNumberPart;
  if Assigned(p) then
  begin
    p.MarkupInfo.Foreground := TemaActual.TextoSuave;
    p.MarkupInfo.Background := TemaActual.PanelAlt;
  end;
  E.SelectedColor.Background := TemaActual.Seleccion;
  E.SelectedColor.Foreground := s.Texto;
  E.RightEdgeColor := TemaActual.Borde;
  if E.Highlighter is TSynPasSyn then
    with TSynPasSyn(E.Highlighter) do
    begin
      CommentAttri.Foreground    := s.Comentario;
      StringAttri.Foreground     := s.Cadena;
      NumberAttri.Foreground     := s.Numero;
      KeyAttri.Foreground        := s.Reservada;
      IdentifierAttri.Foreground := s.Identificador;
      SymbolAttri.Foreground     := s.Texto;
      DirectiveAttri.Foreground  := s.Numero;
    end;
  E.Invalidate;
end;

{ Alinea los comentarios de cola de un fuente Pascal.
  Regla del lenguaje: la guia esta en la columna 60, pero nunca menos de
  8 espacios entre el codigo y "//". Solo afecta a comentarios de cola;
  los comentarios de linea completa se dejan intactos. Ignora "//" que
  aparezcan dentro de cadenas, comentarios de llaves o de parentesis-asterisco.
  Es idempotente y todo el proceso forma un unico paso de deshacer. }
procedure AlinearComentarios(E: TSynEdit);
var
  i, j, codeEnd, spaces, commentPos: Integer;
  line, code, comm: string;
  inStr, inBrace, inParen: Boolean;
  ch: Char;
begin
  if E = nil then Exit;
  E.BeginUndoBlock;
  try
    inBrace := False;
    inParen := False;
    for i := 0 to E.Lines.Count - 1 do
    begin
      line := E.Lines[i];
      inStr := False;
      commentPos := 0;
      j := 1;
      while j <= Length(line) do
      begin
        ch := line[j];
        if inBrace then
        begin
          if ch = '}' then inBrace := False;
          Inc(j);
          Continue;
        end;
        if inParen then
        begin
          if (ch = '*') and (j < Length(line)) and (line[j + 1] = ')') then
          begin
            inParen := False;
            Inc(j, 2);
            Continue;
          end;
          Inc(j);
          Continue;
        end;
        if inStr then
        begin
          if ch = '''' then
          begin
            if (j < Length(line)) and (line[j + 1] = '''') then Inc(j, 2)
            else
            begin
              inStr := False;
              Inc(j);
            end;
          end
          else Inc(j);
          Continue;
        end;
        case ch of
          '''':
            begin
              inStr := True;
              Inc(j);
            end;
          '{':
            begin
              inBrace := True;
              Inc(j);
            end;
          '(':
            begin
              if (j < Length(line)) and (line[j + 1] = '*') then
              begin
                inParen := True;
                Inc(j, 2);
              end
              else Inc(j);
            end;
          '/':
            begin
              if (j < Length(line)) and (line[j + 1] = '/') then
              begin
                commentPos := j;
                Break;
              end
              else Inc(j);
            end;
        else
          Inc(j);
        end;
      end;
      if commentPos = 0 then Continue;
      code := Copy(line, 1, commentPos - 1);
      codeEnd := Length(code);
      while (codeEnd > 0) and (code[codeEnd] = ' ') do Dec(codeEnd);
      if codeEnd = 0 then Continue;
      comm := Trim(Copy(line, commentPos, MaxInt));
      spaces := 59 - codeEnd;
      if spaces < 8 then spaces := 8;
      line := Copy(code, 1, codeEnd) + StringOfChar(' ', spaces) + comm;
      if line <> E.Lines[i] then E.Lines[i] := line;
    end;
  finally
    E.EndUndoBlock;
  end;
end;

{ El demo se alinea solo con la regla del lenguaje: guia en la columna 60 y
  nunca menos de 8 espacios. }
function TextoDemo: string;

  function L(const Codigo, Comentario: string): string;
  var
    destino: Integer;
  begin
    Result := Codigo;
    if Comentario = '' then Exit;
    { guia en la 60, pero nunca menos de 8 espacios tras el codigo }
    destino := Length(Codigo) + 8;
    if destino < 59 then destino := 59;
    while Length(Result) < destino do Result := Result + ' ';
    Result := Result + '//' + Comentario;
  end;

begin
  Result :=
    L('program DemoDesart;', '') + sLineBreak +
    L('{$mode delphi}', '') + sLineBreak +
    L('', '') + sLineBreak +
    L('uses', '') + sLineBreak +
    L('  SysUtils;', '') + sLineBreak +
    L('', '') + sLineBreak +
    L('type', '') + sLineBreak +
    L('  TBienvenida = class', '') + sLineBreak +
    L('  private', '') + sLineBreak +
    L('    FNombre: string;', 'Nombre que muestra el saludo') + sLineBreak +
    L('    FVeces: Integer;', 'Cuantas veces saluda') + sLineBreak +
    L('  public', '') + sLineBreak +
    L('    constructor Create(const ANombre: string; AVeces: Integer);', '') + sLineBreak +
    L('    procedure Saludar;', 'Escribe el saludo en consola') + sLineBreak +
    L('  end;', '') + sLineBreak +
    L('', '') + sLineBreak +
    L('constructor TBienvenida.Create(const ANombre: string; AVeces: Integer);', '') + sLineBreak +
    L('begin', '') + sLineBreak +
    L('  FNombre := ANombre;', '') + sLineBreak +
    L('  FVeces := AVeces;', '') + sLineBreak +
    L('end;', '') + sLineBreak +
    L('', '') + sLineBreak +
    L('procedure TBienvenida.Saludar;', '') + sLineBreak +
    L('var', '') + sLineBreak +
    L('  I: Integer;', 'Contador del bucle') + sLineBreak +
    L('begin', '') + sLineBreak +
    L('  for I := 1 to FVeces do', '') + sLineBreak +
    L('    WriteLn(''Hola, '' + FNombre);', 'Una linea por saludo') + sLineBreak +
    L('end;', '') + sLineBreak +
    L('', '') + sLineBreak +
    L('var', '') + sLineBreak +
    L('  B: TBienvenida;', '') + sLineBreak +
    L('begin', '') + sLineBreak +
    L('  B := TBienvenida.Create(''Desart'', 3);', '') + sLineBreak +
    L('  try', '') + sLineBreak +
    L('    B.Saludar;', '') + sLineBreak +
    L('  finally', '') + sLineBreak +
    L('    B.Free;', '') + sLineBreak +
    L('  end;', '') + sLineBreak +
    L('end.', '');
end;

function TextoNuevo: string;
begin
  Result :=
    'program Nuevo;' + sLineBreak +
    '{$mode delphi}' + sLineBreak +
    sLineBreak +
    'begin' + sLineBreak +
    'end.';
end;

end.
