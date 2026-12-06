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
  Classes, SysUtils, Graphics, SynEdit, SynEditMarks, SynGutterBase,
  SynGutterLineNumber, SynHighlighterPas, SynEditHighlighterFoldBase, UTema;

type
  TTipoMarca = (tmBreakpoint, tmTraza);

  { Marca propia de Desart: punto de ruptura o traza. }
  TMarcaDesart = class(TSynEditMark)
  public
    Tipo: TTipoMarca;
    Dato: TObject;  { objeto asociado (por ejemplo, el TTrazapunto) }
  end;

  { Columna del gutter que dibuja los puntos de ruptura y las trazas. }
  TSynGutterTrazas = class(TSynGutterPartBase)
  protected
    function PreferedWidth: Integer; override;
    procedure Paint(Canvas: TCanvas; AClip: TRect; FirstLine, LastLine: Integer); override;
  end;

function CrearEditor(AOwner: TComponent): TSynEdit;
procedure AplicarTemaEditor(E: TSynEdit);
procedure AlinearComentarios(E: TSynEdit);
function AgregarMarca(E: TSynEdit; ALinea: Integer; ATipo: TTipoMarca;
  ADato: TObject = nil): TMarcaDesart;
procedure LimpiarMarcas(E: TSynEdit);
function TextoDemo: string;
function TextoNuevo: string;

implementation

uses
  UOpciones;

{ TSynGutterTrazas }

function TSynGutterTrazas.PreferedWidth: Integer;
begin
  Result := 16;
end;

procedure TSynGutterTrazas.Paint(Canvas: TCanvas; AClip: TRect;
  FirstLine, LastLine: Integer);
var
  i, j, idx, linea, y, alto, ancho, top: Integer;
  E: TSynEdit;
  m: TSynEditMark;
  tipo: TTipoMarca;
  hay: Boolean;
  r: TRect;
  s: string;
begin
  if not Visible then Exit;
  E := TSynEdit(SynEdit);
  if E = nil then Exit;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := E.Gutter.Color;
  Canvas.FillRect(AClip);
  alto := E.LineHeight;
  ancho := AClip.Right - AClip.Left;
  top := GutterArea.TextArea.TopLine - 1;

  for i := FirstLine to LastLine do
  begin
    idx := top + i;
    linea := idx + 1;
    if (linea < 1) or (linea > E.Lines.Count) then Continue;
    hay := False;
    tipo := tmTraza;
    for j := 0 to E.Marks.Count - 1 do
    begin
      m := E.Marks[j];
      if m.Visible and (m is TMarcaDesart) and (m.Line = linea) then
      begin
        hay := True;
        tipo := TMarcaDesart(m).Tipo;
        Break;
      end;
    end;
    if not hay then Continue;

    y := AClip.Top + (i - FirstLine) * alto;
    r := Rect(AClip.Left + 1, y + 1, AClip.Left + ancho - 1, y + alto - 1);
    Canvas.Font.Name := 'Segoe UI';
    Canvas.Font.Size := 8;
    Canvas.Font.Style := [fsBold];
    if tipo = tmBreakpoint then
    begin
      Canvas.Brush.Color := clRed;
      Canvas.Pen.Color := clRed;
      Canvas.Font.Color := clWhite;
      s := '?';
    end
    else
    begin
      Canvas.Brush.Color := clNavy;
      Canvas.Pen.Color := clNavy;
      Canvas.Font.Color := clYellow;
      s := 'T';
    end;
    Canvas.Brush.Style := bsSolid;
    Canvas.Rectangle(r);
    Canvas.Brush.Style := bsClear;
    Canvas.TextOut(r.Left + (ancho - Canvas.TextWidth(s)) div 2,
      y + (alto - Canvas.TextHeight(s)) div 2, s);
  end;
  Canvas.Brush.Style := bsSolid;
end;

function AgregarMarca(E: TSynEdit; ALinea: Integer; ATipo: TTipoMarca;
  ADato: TObject = nil): TMarcaDesart;
var
  m: TMarcaDesart;
begin
  Result := nil;
  if (E = nil) or (ALinea < 1) then Exit;
  m := TMarcaDesart.Create(E);
  m.Line := ALinea;
  m.Visible := True;
  m.Tipo := ATipo;
  m.Dato := ADato;
  E.Marks.Add(m);
  E.InvalidateGutter;
  Result := m;
end;

procedure LimpiarMarcas(E: TSynEdit);
var
  i: Integer;
  m: TSynEditMark;
begin
  if E = nil then Exit;
  for i := E.Marks.Count - 1 downto 0 do
  begin
    m := E.Marks[i];
    if m is TMarcaDesart then
      m.Free;
  end;
  E.InvalidateGutter;
end;



function CrearEditor(AOwner: TComponent): TSynEdit;
var
  p: TSynGutterLineNumber;
  hf: TSynCustomFoldHighlighter;
  i: Integer;
begin
  Result := TSynEdit.Create(AOwner);
  Result.Font.Name := 'Consolas';
  Result.Font.Size := 10;
  Result.TabWidth := 4;
  Result.Gutter.Visible := True;
  p := Result.Gutter.LineNumberPart;
  if Assigned(p) then
  begin
    p.DigitCount := 3;
    p.AutoSize := True;
    p.LeadingZeros := False;
  end;
  { El gutter propio dibuja ? (rojo) y T (azul marino) al lado del numero. }
  if Result.Gutter.MarksPart <> nil then Result.Gutter.MarksPart.Visible := False;
  if Result.Gutter.ChangesPart <> nil then Result.Gutter.ChangesPart.Visible := False;
  if Result.Gutter.SeparatorPart <> nil then Result.Gutter.SeparatorPart.Visible := False;
  if Result.Gutter.CodeFoldPart <> nil then Result.Gutter.CodeFoldPart.Visible := True;
  with TSynGutterTrazas.Create(Result.Gutter.Parts) do
  begin
    Visible := True;
    AutoSize := False;
    Width := 16;
  end;
  Result.Highlighter := TSynPasSyn.Create(Result);
  if Result.Highlighter is TSynCustomFoldHighlighter then
  begin
    hf := TSynCustomFoldHighlighter(Result.Highlighter);
    for i := 0 to hf.FoldConfigCount - 1 do
      hf.FoldConfig[i].Enabled := True;
  end;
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
    destino, col: Integer;
  begin
    Result := Codigo;
    if Comentario = '' then Exit;
    col := ColumnaComentarioIDE;
    destino := Length(Codigo) + 8;
    if destino < col then destino := col;
    while Length(Result) < destino do Result := Result + ' ';
    Result := Result + '// ' + Comentario;
  end;

begin
  Result :=
    'unit uDemo;' + sLineBreak +
    '{ ' + StringOfChar('=', 58) + sLineBreak +
    '  UNIDAD     : uDemo' + sLineBreak +
    '  PROYECTO   : Desart' + sLineBreak +
    '  PROPÓSITO  : Mostrar el estilo de comentarios de Desart' + sLineBreak +
    '  AUTOR      : Desart            VERSIÓN: 1.0.0' + sLineBreak +
    '  LICENCIA   : GPL v3' + sLineBreak +
    '  DEPENDE DE : Classes, SysUtils, Forms, Controls, StdCtrls' + sLineBreak +
    '  HISTORIAL  : 1.0.0  Creación de la unidad' + sLineBreak +
    '  ' + StringOfChar('=', 58) + ' }' + sLineBreak +
    L('{$mode objfpc}{$H+}', '') + sLineBreak +
    L('', '') + sLineBreak +
    L('interface', 'parte pública: lo que otras unidades ven') + sLineBreak +
    L('', '') + sLineBreak +
    L('uses', 'LCL básica y utilidades') + sLineBreak +
    L('  Classes, SysUtils, Forms, Controls, StdCtrls;', '') + sLineBreak +
    L('', '') + sLineBreak +
    L('type', 'tipos propios de la unidad') + sLineBreak +
    L('  { TBienvenida: clase auxiliar de ejemplo }', '') + sLineBreak +
    L('  TBienvenida = class', '') + sLineBreak +
    L('  private', 'solo visible dentro de la clase') + sLineBreak +
    L('    FNombre: string;', 'Nombre que muestra el saludo') + sLineBreak +
    L('    FVeces: Integer;', 'Cuántas veces saluda') + sLineBreak +
    L('  public', 'visible desde fuera de la clase') + sLineBreak +
    L('    constructor Create(const ANombre: string; AVeces: Integer);', '') + sLineBreak +
    L('    procedure Saludar;', 'Escribe el saludo en consola') + sLineBreak +
    L('  end;', 'cierra la clase') + sLineBreak +
    L('', '') + sLineBreak +
    L('  { TForm1 }', '') + sLineBreak +
    L('  TForm1 = class(TForm)', '') + sLineBreak +
    L('    procedure FormCreate(Sender: TObject);', 'evento de creación') + sLineBreak +
    L('  private', 'solo visible dentro de la clase') + sLineBreak +
    L('  public', 'visible desde fuera de la clase') + sLineBreak +
    L('  end;', 'cierra la clase') + sLineBreak +
    L('', '') + sLineBreak +
    L('var', 'variables de la unidad') + sLineBreak +
    L('  Form1: TForm1;', 'instancia del formulario') + sLineBreak +
    L('', '') + sLineBreak +
    L('implementation', 'parte privada: el código real') + sLineBreak +
    L('', '') + sLineBreak +
    L('{ *.lfm}', 'enlaza el diseño visual con este código') + sLineBreak +
    L('', '') + sLineBreak +
    '{ ---------------------------------------------------------' + sLineBreak +
    '  CONSTRUCTOR: TBienvenida.Create' + sLineBreak +
    '  PARÁMETROS : ANombre: string; AVeces: Integer' + sLineBreak +
    '  PROPÓSITO  : Inicializa el nombre y el número de saludos' + sLineBreak +
    '  --------------------------------------------------------- }' + sLineBreak +
    L('constructor TBienvenida.Create(const ANombre: string; AVeces: Integer);', '') + sLineBreak +
    L('begin', 'comienza el cuerpo de TBienvenida.Create') + sLineBreak +
    L('  FNombre := ANombre;', 'guarda el nombre') + sLineBreak +
    L('  FVeces := AVeces;', 'guarda el número de saludos') + sLineBreak +
    L('end;', 'fin de TBienvenida.Create') + sLineBreak +
    L('', '') + sLineBreak +
    '{ ---------------------------------------------------------' + sLineBreak +
    '  PROCEDIMIENTO: TBienvenida.Saludar' + sLineBreak +
    '  PROPÓSITO    : Escribe el saludo en consola' + sLineBreak +
    '  --------------------------------------------------------- }' + sLineBreak +
    L('procedure TBienvenida.Saludar;', '') + sLineBreak +
    L('var', 'variables locales de la rutina') + sLineBreak +
    L('  I: Integer;', 'contador del bucle') + sLineBreak +
    L('begin', 'comienza el cuerpo de TBienvenida.Saludar') + sLineBreak +
    L('  for I := 1 to FVeces do', '') + sLineBreak +
    L('  begin', 'abre un bloque de instrucciones') + sLineBreak +
    L('    WriteLn(''Hola, '' + FNombre);', 'una línea por saludo') + sLineBreak +
    L('  end;', 'cierra el bloque abierto') + sLineBreak +
    L('end;', 'fin de TBienvenida.Saludar') + sLineBreak +
    L('', '') + sLineBreak +
    '{ ---------------------------------------------------------' + sLineBreak +
    '  PROCEDIMIENTO: TForm1.FormCreate' + sLineBreak +
    '  PARÁMETROS : Sender: TObject' + sLineBreak +
    '  PROPÓSITO  : Ejemplo de uso con try/finally' + sLineBreak +
    '  --------------------------------------------------------- }' + sLineBreak +
    L('procedure TForm1.FormCreate(Sender: TObject);', '') + sLineBreak +
    L('var', 'variables locales de la rutina') + sLineBreak +
    L('  B: TBienvenida;', 'instancia de prueba') + sLineBreak +
    L('begin', 'comienza el cuerpo de TForm1.FormCreate') + sLineBreak +
    L('  B := TBienvenida.Create(''Desart'', 3);', 'crea la instancia') + sLineBreak +
    L('  try', 'zona protegida: si algo falla salta a except/finally') + sLineBreak +
    L('    B.Saludar;', 'ejecuta el saludo') + sLineBreak +
    L('  finally', 'se ejecuta siempre') + sLineBreak +
    L('    B.Free;', 'libera la instancia') + sLineBreak +
    L('  end;', 'fin de try') + sLineBreak +
    L('end;', 'fin de TForm1.FormCreate') + sLineBreak +
    L('', '') + sLineBreak +
    L('end.', 'fin de la unidad!');
end;

function TextoNuevo: string;
begin
  Result :=
    'program Nuevo;' + sLineBreak +
    '{$mode objfpc}{$H+}' + sLineBreak +
    sLineBreak +
    'begin' + sLineBreak +
    'end.';
end;

end.
