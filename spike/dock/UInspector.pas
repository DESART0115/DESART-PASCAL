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

{ Inspector de propiedades y eventos al estilo del Object Inspector de un IDE.
  - Filtro de busqueda.
  - Grupos y subgrupos plegables.
  - Editores nativos: checkbox (booleanos), combobox (enumerados),
    SpinEdit (enteros), dialogo de color (Hex/RGB/HSV), dialogo de texto
    multilinea, dialogo de fuente y boton de accion.
  - Panel inferior con la descripcion de la propiedad seleccionada. }

unit UInspector;
{$mode delphi}{$H+}{$CODEPAGE UTF8}

interface

uses
  Classes, SysUtils, Contnrs, Types, Math, Graphics, Controls, Forms, StdCtrls,
  Spin, ExtCtrls, LCLType, LCLIntf, Dialogs, TypInfo, UTema;

type
  TInspectorEditor = (ieTexto, ieBool, ieEntero, ieEnum, ieColor, ieObjeto,
    ieFuente, ieStrings, ieEvento, ieSoloLectura);

  TInspectorItem = class
  public
    Nombre: string;        { nombre que se muestra }
    Valor: string;         { valor actual (texto) }
    Descripcion: string;   { ayuda que se pinta en el panel inferior }
    RTTINombre: string;    { nombre de la propiedad real (puede ser distinto) }
    Aux: string;           { datos extra (p.ej. fsBold para Font.Style) }
    Nivel: Integer;        { 1 = grupo/propiedad, 2 = subpropiedad, 3 = ... }
    EsGrupo: Boolean;
    Expandido: Boolean;
    TieneHijos: Boolean;
    Editor: TInspectorEditor;
    Opciones: TStringList;
    Obj: TObject;          { objeto sobre el que se aplica la propiedad }
    P: PPropInfo;          { informacion RTTI }
    ColorVal: TColor;      { color real para el muestrario }
    ConBoton: Boolean;     { muestra el boton de acciones (...) }
    Min, Max: Integer;     { limites para SpinEdit }
    Visible: Boolean;
    Y, Alto: Integer;      { posicion calculada al pintar }
    constructor Create;
    destructor Destroy; override;
    procedure LimpiarOpciones;
  end;

  TInspectorSetValor = procedure(Item: TInspectorItem; const Nuevo: string) of object;
  TInspectorItemEvent = procedure(Item: TInspectorItem) of object;

  TInspector = class(TCustomControl)
  private
    FItems: TObjectList;
    FEstados: TStringList;
    FFilter: TEdit;
    FScroll: TScrollBar;
    FEdit: TEdit;
    FSpin: TSpinEdit;
    FCombo: TComboBox;
    FSel: Integer;
    FSelNombre: string;
    FEditItem: TInspectorItem;
    FMostrando: Boolean;
    FHiding: Boolean;
    FScrollTop: Integer;
    FScrollMax: Integer;
    FColVal: Integer;
    FDescH: Integer;
    FOnSetValor: TInspectorSetValor;
    FOnAccion: TInspectorItemEvent;
    FOnCrearEvento: TInspectorItemEvent;
    FOnSeleccion: TInspectorItemEvent;
    procedure CrearHijos;
    procedure SetFilterText(const Value: string);
    function  GetFilterText: string;
    procedure FilterChange(Sender: TObject);
    procedure FilterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ScrollChange(Sender: TObject);
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditExit(Sender: TObject);
    procedure SpinKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure SpinExit(Sender: TObject);
    procedure ComboSelect(Sender: TObject);
    procedure ComboExit(Sender: TObject);
    function  AlturaLista: Integer;
    function  AnchoUtil: Integer;
    function  AltoFila(Item: TInspectorItem): Integer;
    function  ItemEn(Y: Integer): TInspectorItem;
    procedure Recalcular;
    procedure OcultarEditores;
    procedure CommitEdit;
    procedure CancelarEdit;
    procedure MostrarEdit(Item: TInspectorItem);
    procedure MostrarSpin(Item: TInspectorItem);
    procedure MostrarCombo(Item: TInspectorItem);
    procedure Activar(Item: TInspectorItem);
    procedure Seleccionar(Item: TInspectorItem);
    procedure Alternar(Item: TInspectorItem);
    procedure GuardarEstado(Item: TInspectorItem);
    function  ClaveEstado(Item: TInspectorItem): string;
    procedure DibujarGrupo(Item: TInspectorItem);
    procedure DibujarPropiedad(Item: TInspectorItem);
    procedure DibujarDescripcion;
    procedure DibujarCheck(const R: TRect; Marcado: Boolean);
    procedure DibujarFlecha(X, Y: Integer);
    procedure DibujarPuntos(X, Y: Integer);
    procedure SetValor(Item: TInspectorItem; const Nuevo: string);
  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DblClick; override;
    function  DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Limpiar;
    function  AgregarGrupo(const Nombre, Descripcion: string; Nivel: Integer = 1;
      AExpandido: Boolean = True): TInspectorItem;
    function  AgregarPropiedad(const Nombre, Valor: string; AEditor: TInspectorEditor;
      AObj: TObject; AP: PPropInfo; const ADescripcion: string;
      Nivel: Integer = 1; AExpandido: Boolean = False): TInspectorItem;
    procedure AgregarOpcion(Item: TInspectorItem; const Opcion: string);
    procedure Finalizar;
    procedure Refrescar;
    procedure EnfocarFiltro;
    property FilterText: string read GetFilterText write SetFilterText;
    property OnSetValor: TInspectorSetValor read FOnSetValor write FOnSetValor;
    property OnAccion: TInspectorItemEvent read FOnAccion write FOnAccion;
    property OnCrearEvento: TInspectorItemEvent read FOnCrearEvento write FOnCrearEvento;
    property OnSeleccion: TInspectorItemEvent read FOnSeleccion write FOnSeleccion;
  end;

{ Dialogos reutilizables }
function DialogoTexto(const Titulo, TextoInicial: string; var Resultado: string): Boolean;
function DialogoColor(var Color: TColor): Boolean;
function ColorHex(const C: TColor): string;
function HexAColor(const S: string; out C: TColor): Boolean;

implementation

const
  ALTO_TOOLBAR = 28;
  ALTO_DESC = 60;
  ANCHO_SCROLL = 15;

type
  TDlgColor = class(TForm)
  private
    FColor: TColor;
    FUpdating: Boolean;
    FPreview: TPaintBox;
    FPaleta: TPaintBox;
    FHex: TEdit;
    FR, FG, FB, FH, FS, FV: TSpinEdit;
    procedure SetColor(Value: TColor);
    procedure Cambio(Sender: TObject);
    procedure PreviewPaint(Sender: TObject);
    procedure PaletaPaint(Sender: TObject);
    procedure PaletaMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Aceptar(Sender: TObject);
    procedure Sistema(Sender: TObject);
    procedure Mostrar(Sender: TObject);
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
  end;

function BoolDef(const S: string; Def: Boolean): Boolean;
var t: string;
begin
  t := LowerCase(Trim(S));
  if (t = 'true') or (t = '1') or (t = 'si') or (t = 'yes') then Result := True
  else if (t = 'false') or (t = '0') or (t = 'no') then Result := False
  else Result := Def;
end;

function ColorHex(const C: TColor): string;
var
  v: TColorRef;
begin
  v := ColorToRGB(C);
  Result := '#' + IntToHex(GetRValue(v), 2) + IntToHex(GetGValue(v), 2) +
    IntToHex(GetBValue(v), 2);
end;

function HexAColor(const S: string; out C: TColor): Boolean;
var
  h: string;
  i, r, g, b: Integer;
  function Digito(Car: Char): Integer;
  begin
    case Car of
      '0'..'9': Result := Ord(Car) - Ord('0');
      'a'..'f': Result := Ord(Car) - Ord('a') + 10;
      'A'..'F': Result := Ord(Car) - Ord('A') + 10;
    else
      Result := -1;
    end;
  end;
begin
  Result := False;
  h := Trim(S);
  if (h <> '') and (h[1] = '#') then Delete(h, 1, 1);
  if Length(h) = 3 then
  begin
    { #F80 -> #FF8800 }
    h := h[1] + h[1] + h[2] + h[2] + h[3] + h[3];
  end;
  if Length(h) <> 6 then Exit;
  r := 0; g := 0; b := 0;
  for i := 1 to 6 do
  begin
    if Digito(h[i]) < 0 then Exit;
    case (i - 1) div 2 of
      0: r := r * 16 + Digito(h[i]);
      1: g := g * 16 + Digito(h[i]);
      2: b := b * 16 + Digito(h[i]);
    end;
  end;
  C := TColor(r or (g shl 8) or (b shl 16));
  Result := True;
end;

procedure RGBaHSV(R, G, B: Integer; out H, S, V: Integer);
var
  mx, mn, d: Integer;
  rf, gf, bf, hf: Double;
begin
  mx := Max(R, Max(G, B));
  mn := Min(R, Min(G, B));
  V := mx;
  if mx = 0 then S := 0 else S := Round((mx - mn) * 100 / mx);
  if mx = mn then
  begin
    H := 0;
    Exit;
  end;
  d := mx - mn;
  rf := (mx - R) / d;
  gf := (mx - G) / d;
  bf := (mx - B) / d;
  if R = mx then hf := bf - gf
  else if G = mx then hf := 2 + rf - bf
  else hf := 4 + gf - rf;
  hf := hf * 60;
  while hf < 0 do hf := hf + 360;
  H := Round(hf) mod 360;
end;

function HSVaColor(H, S, V: Integer): TColor;
var
  hh, f, p, q, t: Double;
  r, g, b: Integer;
  i: Integer;
begin
  if H < 0 then H := 0;
  if H > 359 then H := 359;
  if S < 0 then S := 0;
  if S > 100 then S := 100;
  if V < 0 then V := 0;
  if V > 100 then V := 100;
  if S = 0 then
  begin
    r := V * 255 div 100; g := r; b := r;
    Result := TColor(r or (g shl 8) or (b shl 16));
    Exit;
  end;
  hh := H / 60;
  i := Trunc(hh);
  f := hh - i;
  p := V * (100 - S) / 100;
  q := V * (100 - S * f) / 100;
  t := V * (100 - S * (1 - f)) / 100;
  case i of
    0: begin r := V; g := Round(t); b := Round(p); end;
    1: begin r := Round(q); g := V; b := Round(p); end;
    2: begin r := Round(p); g := V; b := Round(t); end;
    3: begin r := Round(p); g := Round(q); b := V; end;
    4: begin r := Round(t); g := Round(p); b := V; end;
  else
    begin r := V; g := Round(p); b := Round(q); end;
  end;
  r := r * 255 div 100; g := g * 255 div 100; b := b * 255 div 100;
  Result := TColor(r or (g shl 8) or (b shl 16));
end;

{ ---------------------------------------------------------------------------
  Dialogo de texto multilinea
  --------------------------------------------------------------------------- }

function DialogoTexto(const Titulo, TextoInicial: string; var Resultado: string): Boolean;
var
  f: TForm;
  memo: TMemo;
  ok, cancel: TButton;
begin
  Result := False;
  f := TForm.CreateNew(nil);
  try
    f.Caption := Titulo;
    f.BorderStyle := bsSizeable;
    f.Position := poScreenCenter;
    f.ClientWidth := 540;
    f.ClientHeight := 380;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;

    memo := TMemo.Create(f);
    memo.Parent := f;
    memo.SetBounds(10, 10, f.ClientWidth - 20, f.ClientHeight - 58);
    memo.Anchors := [akLeft, akTop, akRight, akBottom];
    memo.ScrollBars := ssBoth;
    memo.WordWrap := False;
    memo.Font.Name := 'Consolas';
    memo.Font.Size := 10;
    memo.Lines.Text := TextoInicial;

    ok := TButton.Create(f);
    ok.Parent := f;
    ok.Caption := 'Aceptar';
    ok.ModalResult := mrOk;
    ok.SetBounds(f.ClientWidth - 190, f.ClientHeight - 38, 84, 28);
    ok.Anchors := [akRight, akBottom];

    cancel := TButton.Create(f);
    cancel.Parent := f;
    cancel.Caption := 'Cancelar';
    cancel.ModalResult := mrCancel;
    cancel.SetBounds(f.ClientWidth - 100, f.ClientHeight - 38, 84, 28);
    cancel.Anchors := [akRight, akBottom];

    f.ActiveControl := memo;
    if f.ShowModal = mrOk then
    begin
      Resultado := memo.Lines.Text;
      Result := True;
    end;
  finally
    f.Free;
  end;
end;

{ ---------------------------------------------------------------------------
  Dialogo de color (paleta + Hex + RGB + HSV)
  --------------------------------------------------------------------------- }

const
  PALETA: array[0..47] of string = (
    '000000', '404040', '808080', 'BFBFBF', 'FFFFFF', 'F2F2F2', 'D9D9D9', 'A6A6A6',
    '7F0000', 'FF0000', 'FF7F7F', '7F3F00', 'FF7F00', 'FFBF7F', '7F7F00', 'FFFF00',
    'FFFF7F', '007F00', '00FF00', '7FFF7F', '007F7F', '00FFFF', '7FFFFF', '00007F',
    '0000FF', '7F7FFF', '7F007F', 'FF00FF', 'FF7FFF', '4B0082', '8A2BE2', '9400D3',
    '1E90FF', '00BFFF', '87CEEB', '20B2AA', '3CB371', '2E8B57', '556B2F', '6B8E23',
    'B8860B', 'DAA520', 'F0E68C', 'CD853F', 'A0522D', '8B4513', 'FFE4C4', 'F5DEB3');

constructor TDlgColor.CreateNew(AOwner: TComponent; Num: Integer);
var
  lbl: TLabel;
  bOk, bCancel, bSys: TButton;
  y: Integer;

  function NuevaEtiqueta(const S: string; X, Y: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Caption := S;
    Result.SetBounds(X, Y + 4, 18, 18);
  end;

  function NuevoSpin(X, Y: Integer): TSpinEdit;
  begin
    Result := TSpinEdit.Create(Self);
    Result.Parent := Self;
    Result.SetBounds(X, Y, 66, 24);
    Result.MinValue := 0;
    Result.MaxValue := 255;
    Result.OnChange := Cambio;
  end;

begin
  inherited CreateNew(AOwner, Num);
  Caption := 'Seleccionar color';
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  ClientWidth := 392;
  ClientHeight := 318;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  FColor := clBlack;
  OnShow := Mostrar;

  FPreview := TPaintBox.Create(Self);
  FPreview.Parent := Self;
  FPreview.SetBounds(12, 12, 150, 44);
  FPreview.OnPaint := PreviewPaint;

  FPaleta := TPaintBox.Create(Self);
  FPaleta.Parent := Self;
  FPaleta.SetBounds(12, 66, 176, 132);
  FPaleta.OnPaint := PaletaPaint;
  FPaleta.OnMouseDown := PaletaMouseDown;

  lbl := TLabel.Create(Self); lbl.Parent := Self;
  lbl.Caption := 'Hex'; lbl.SetBounds(200, 16, 34, 18);

  FHex := TEdit.Create(Self);
  FHex.Parent := Self;
  FHex.SetBounds(238, 12, 140, 24);
  FHex.OnChange := Cambio;

  lbl := NuevaEtiqueta('R', 200, 46);
  FR := NuevoSpin(220, 42); FR.MaxValue := 255;
  lbl := NuevaEtiqueta('G', 200, 74);
  FG := NuevoSpin(220, 70); FG.MaxValue := 255;
  lbl := NuevaEtiqueta('B', 200, 102);
  FB := NuevoSpin(220, 98); FB.MaxValue := 255;

  lbl := NuevaEtiqueta('H', 296, 46);
  FH := NuevoSpin(316, 42); FH.MaxValue := 359;
  lbl := NuevaEtiqueta('S', 296, 74);
  FS := NuevoSpin(316, 70); FS.MaxValue := 100;
  lbl := NuevaEtiqueta('V', 296, 102);
  FV := NuevoSpin(316, 98); FV.MaxValue := 100;

  bSys := TButton.Create(Self);
  bSys.Parent := Self;
  bSys.Caption := 'Mas colores...';
  bSys.SetBounds(12, 208, 110, 26);
  bSys.OnClick := Sistema;

  bOk := TButton.Create(Self);
  bOk.Parent := Self;
  bOk.Caption := 'Aceptar';
  bOk.SetBounds(196, 276, 88, 30);
  bOk.ModalResult := mrOk;
  bOk.Default := True;

  bCancel := TButton.Create(Self);
  bCancel.Parent := Self;
  bCancel.Caption := 'Cancelar';
  bCancel.SetBounds(292, 276, 88, 30);
  bCancel.ModalResult := mrCancel;
  bCancel.Cancel := True;

  SetColor(clBlack);
end;

procedure TDlgColor.SetColor(Value: TColor);
var
  r, g, b, h, s, v: Integer;
  vr: TColorRef;
begin
  FColor := Value;
  vr := ColorToRGB(Value);
  r := GetRValue(vr); g := GetGValue(vr); b := GetBValue(vr);
  RGBaHSV(r, g, b, h, s, v);
  FUpdating := True;
  try
    FR.Value := r; FG.Value := g; FB.Value := b;
    FH.Value := h; FS.Value := s; FV.Value := v;
    FHex.Text := ColorHex(Value);
  finally
    FUpdating := False;
  end;
  FPreview.Invalidate;
end;

procedure TDlgColor.Cambio(Sender: TObject);
var
  c: TColor;
  h, s, v: Integer;
begin
  if FUpdating then Exit;
  if (FR = nil) or (FG = nil) or (FB = nil) or (FH = nil) or
     (FS = nil) or (FV = nil) or (FHex = nil) then Exit;
  if Sender = FHex then
  begin
    if not HexAColor(FHex.Text, c) then Exit;
    FUpdating := True;
    try
      FColor := c;
      { actualizar solo RGB/HSV, no reescribir el Hex mientras se escribe }
      FR.Value := GetRValue(ColorToRGB(c));
      FG.Value := GetGValue(ColorToRGB(c));
      FB.Value := GetBValue(ColorToRGB(c));
      RGBaHSV(FR.Value, FG.Value, FB.Value, H, S, V);
      FH.Value := H; FS.Value := S; FV.Value := V;
    finally
      FUpdating := False;
    end;
    FPreview.Invalidate;
  end
  else
  begin
    c := HSVaColor(FH.Value, FS.Value, FV.Value);
    if (Sender = FR) or (Sender = FG) or (Sender = FB) then
      c := TColor(FR.Value or (FG.Value shl 8) or (FB.Value shl 16));
    SetColor(c);
  end;
end;

procedure TDlgColor.PreviewPaint(Sender: TObject);
begin
  FPreview.Canvas.Brush.Color := FColor;
  FPreview.Canvas.FillRect(FPreview.ClientRect);
  FPreview.Canvas.Brush.Style := bsClear;
  FPreview.Canvas.Pen.Color := clGray;
  FPreview.Canvas.Rectangle(FPreview.ClientRect);
  FPreview.Canvas.Font.Color := clBlack;
end;

procedure TDlgColor.PaletaPaint(Sender: TObject);
var
  i, col, row: Integer;
  c: TColor;
begin
  for i := 0 to High(PALETA) do
  begin
    col := i mod 8;
    row := i div 8;
    HexAColor(PALETA[i], c);
    FPaleta.Canvas.Brush.Color := c;
    FPaleta.Canvas.FillRect(Rect(col * 22, row * 22, col * 22 + 21, row * 22 + 21));
    FPaleta.Canvas.Brush.Style := bsClear;
    FPaleta.Canvas.Pen.Color := clGray;
    FPaleta.Canvas.Rectangle(col * 22, row * 22, col * 22 + 22, row * 22 + 22);
  end;
end;

procedure TDlgColor.PaletaMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
  c: TColor;
begin
  i := (Y div 22) * 8 + (X div 22);
  if (i >= 0) and (i <= High(PALETA)) and HexAColor(PALETA[i], c) then
    SetColor(c);
end;

procedure TDlgColor.Mostrar(Sender: TObject);
begin
  FPreview.Invalidate;
  FPaleta.Invalidate;
end;

procedure TDlgColor.Aceptar(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TDlgColor.Sistema(Sender: TObject);
var
  d: TColorDialog;
begin
  d := TColorDialog.Create(Self);
  try
    d.Color := FColor;
    if d.Execute then SetColor(d.Color);
  finally
    d.Free;
  end;
end;

function DialogoColor(var Color: TColor): Boolean;
var
  f: TDlgColor;
begin
  Result := False;
  f := TDlgColor.CreateNew(nil);
  try
    f.SetColor(Color);
    if f.ShowModal = mrOk then
    begin
      Color := f.FColor;
      Result := True;
    end;
  finally
    f.Free;
  end;
end;

{ ---------------------------------------------------------------------------
  TInspectorItem
  --------------------------------------------------------------------------- }

constructor TInspectorItem.Create;
begin
  inherited Create;
  Opciones := TStringList.Create;
  ColorVal := clNone;
  Min := -1000000;
  Max := 1000000;
  Alto := 22;
end;

destructor TInspectorItem.Destroy;
begin
  Opciones.Free;
  inherited Destroy;
end;

procedure TInspectorItem.LimpiarOpciones;
begin
  Opciones.Clear;
end;

{ ---------------------------------------------------------------------------
  TInspector
  --------------------------------------------------------------------------- }

constructor TInspector.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csDoubleClicks];
  DoubleBuffered := True;
  TabStop := True;
  FItems := TObjectList.Create(True);
  FEstados := TStringList.Create;
  FEstados.Sorted := False;
  FSel := -1;
  FDescH := ALTO_DESC;
  CrearHijos;
end;

destructor TInspector.Destroy;
begin
  FItems.Free;
  FEstados.Free;
  inherited Destroy;
end;

procedure TInspector.CrearHijos;
begin
  FFilter := TEdit.Create(Self);
  FFilter.Parent := Self;
  FFilter.BorderStyle := bsSingle;
  FFilter.AutoSize := False;
  FFilter.TextHint := 'Filtrar propiedades...';
  FFilter.OnChange := FilterChange;
  FFilter.OnKeyDown := FilterKeyDown;

  FScroll := TScrollBar.Create(Self);
  FScroll.Parent := Self;
  FScroll.Kind := sbVertical;
  FScroll.Visible := False;
  FScroll.OnChange := ScrollChange;

  FEdit := TEdit.Create(Self);
  FEdit.Parent := Self;
  FEdit.AutoSize := False;
  FEdit.Visible := False;
  FEdit.OnKeyDown := EditKeyDown;
  FEdit.OnExit := EditExit;

  FSpin := TSpinEdit.Create(Self);
  FSpin.Parent := Self;
  FSpin.Visible := False;
  FSpin.MinValue := -1000000;
  FSpin.MaxValue := 1000000;
  FSpin.OnKeyDown := SpinKeyDown;
  FSpin.OnExit := SpinExit;

  FCombo := TComboBox.Create(Self);
  FCombo.Parent := Self;
  FCombo.Style := csDropDownList;
  FCombo.Visible := False;
  FCombo.OnSelect := ComboSelect;
  FCombo.OnExit := ComboExit;
end;

procedure TInspector.Limpiar;
var
  it: TInspectorItem;
begin
  if (FSel >= 0) and (FSel < FItems.Count) then
  begin
    it := TInspectorItem(FItems[FSel]);
    FSelNombre := it.Nombre;
  end;
  OcultarEditores;
  FEditItem := nil;
  FItems.Clear;
  FSel := -1;
  FScrollTop := 0;
  FScrollMax := 0;
  FFilter.Text := '';
end;

function TInspector.AgregarGrupo(const Nombre, Descripcion: string;
  Nivel: Integer; AExpandido: Boolean): TInspectorItem;
var
  key, v: string;
begin
  Result := TInspectorItem.Create;
  Result.Nombre := Nombre;
  Result.Descripcion := Descripcion;
  Result.Nivel := Nivel;
  Result.EsGrupo := True;
  Result.Expandido := AExpandido;
  Result.Editor := ieSoloLectura;
  key := IntToStr(Nivel) + '|' + Nombre;
  v := FEstados.Values[key];
  if v = '0' then Result.Expandido := False
  else if v = '1' then Result.Expandido := True;
  FItems.Add(Result);
end;

function TInspector.AgregarPropiedad(const Nombre, Valor: string;
  AEditor: TInspectorEditor; AObj: TObject; AP: PPropInfo;
  const ADescripcion: string; Nivel: Integer; AExpandido: Boolean): TInspectorItem;
var
  key, v: string;
begin
  Result := TInspectorItem.Create;
  Result.Nombre := Nombre;
  Result.Valor := Valor;
  Result.RTTINombre := Nombre;
  Result.Descripcion := ADescripcion;
  Result.Nivel := Nivel;
  Result.EsGrupo := False;
  Result.Editor := AEditor;
  Result.Obj := AObj;
  Result.P := AP;
  Result.Expandido := AExpandido;
  key := IntToStr(Nivel) + '|' + Nombre;
  v := FEstados.Values[key];
  if v = '0' then Result.Expandido := False
  else if v = '1' then Result.Expandido := True;
  FItems.Add(Result);
end;

procedure TInspector.AgregarOpcion(Item: TInspectorItem; const Opcion: string);
begin
  if Item <> nil then Item.Opciones.Add(Opcion);
end;

procedure TInspector.Finalizar;
var
  i: Integer;
  it: TInspectorItem;
begin
  for i := 0 to FItems.Count - 1 do
  begin
    it := TInspectorItem(FItems[i]);
    it.TieneHijos := (i + 1 < FItems.Count) and
      (TInspectorItem(FItems[i + 1]).Nivel > it.Nivel);
  end;
  if FSelNombre <> '' then
  begin
    FSel := -1;
    for i := 0 to FItems.Count - 1 do
      if (not TInspectorItem(FItems[i]).EsGrupo) and
         (TInspectorItem(FItems[i]).Nombre = FSelNombre) then
      begin
        FSel := i;
        Break;
      end;
  end;
  Recalcular;
end;

procedure TInspector.Refrescar;
begin
  Recalcular;
  Invalidate;
end;

procedure TInspector.EnfocarFiltro;
begin
  if FFilter.CanFocus then FFilter.SetFocus;
end;

procedure TInspector.SetFilterText(const Value: string);
begin
  FFilter.Text := Value;
end;

function TInspector.GetFilterText: string;
begin
  Result := FFilter.Text;
end;

procedure TInspector.FilterChange(Sender: TObject);
begin
  OcultarEditores;
  Recalcular;
  Invalidate;
end;

procedure TInspector.FilterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    FFilter.Text := '';
    Key := 0;
  end;
end;

procedure TInspector.ScrollChange(Sender: TObject);
begin
  if FScrollTop <> FScroll.Position then
  begin
    FScrollTop := FScroll.Position;
    Invalidate;
  end;
end;

function TInspector.AnchoUtil: Integer;
begin
  Result := Width - ANCHO_SCROLL - 4;
  if Result < 60 then Result := Width - 4;
end;

function TInspector.AlturaLista: Integer;
begin
  Result := Height - ALTO_TOOLBAR - FDescH;
  if Result < 20 then Result := 20;
end;

function TInspector.AltoFila(Item: TInspectorItem): Integer;
begin
  if Item.EsGrupo then Result := 24 else Result := 22;
end;

procedure TInspector.Recalcular;
var
  i, j, y, lvl, total, listH: Integer;
  it, anc: TInspectorItem;
  f: string;
  coinc: Boolean;
begin
  if (FItems = nil) then Exit;

  if Width < 120 then FColVal := 60
  else
  begin
    FColVal := (AnchoUtil) * 44 div 100;
    if FColVal < 90 then FColVal := 90;
    if FColVal > AnchoUtil - 70 then FColVal := AnchoUtil - 70;
  end;

  if Height > 200 then FDescH := ALTO_DESC else FDescH := 0;
  listH := AlturaLista;

  for i := 0 to FItems.Count - 1 do
    TInspectorItem(FItems[i]).Visible := False;

  f := LowerCase(Trim(FFilter.Text));

  if f = '' then
  begin
    for i := 0 to FItems.Count - 1 do
    begin
      it := TInspectorItem(FItems[i]);
      coinc := True;
      lvl := it.Nivel;
      for j := i - 1 downto 0 do
      begin
        anc := TInspectorItem(FItems[j]);
        if anc.Nivel < lvl then
        begin
          if not anc.Expandido then
          begin
            coinc := False;
            Break;
          end;
          lvl := anc.Nivel;
          if lvl <= 1 then Break;
        end;
      end;
      it.Visible := coinc;
    end;
  end
  else
  begin
    for i := 0 to FItems.Count - 1 do
    begin
      it := TInspectorItem(FItems[i]);
      if (not it.EsGrupo) and (Pos(f, LowerCase(it.Nombre)) > 0) then
      begin
        it.Visible := True;
        lvl := it.Nivel;
        for j := i - 1 downto 0 do
        begin
          anc := TInspectorItem(FItems[j]);
          if anc.Nivel < lvl then
          begin
            anc.Visible := True;
            lvl := anc.Nivel;
            if lvl <= 1 then Break;
          end;
        end;
      end;
    end;
  end;

  y := ALTO_TOOLBAR - FScrollTop;
  for i := 0 to FItems.Count - 1 do
  begin
    it := TInspectorItem(FItems[i]);
    if it.Visible then
    begin
      it.Y := y;
      it.Alto := AltoFila(it);
      Inc(y, it.Alto);
    end
    else
    begin
      it.Y := -1000;
      it.Alto := 0;
    end;
  end;
  total := y - (ALTO_TOOLBAR - FScrollTop);

  FScrollMax := total - listH;
  if FScrollMax < 0 then FScrollMax := 0;
  if FScrollTop > FScrollMax then FScrollTop := FScrollMax;
  if FScrollTop < 0 then FScrollTop := 0;

  FHiding := True;
  try
    FScroll.Min := 0;
    FScroll.Max := FScrollMax;
    FScroll.PageSize := listH;
    FScroll.LargeChange := listH div 2;
    if FScrollMax > 0 then FScroll.Position := FScrollTop else FScroll.Position := 0;
    FScroll.Visible := FScrollMax > 0;
  finally
    FHiding := False;
  end;

  if (FScroll.Left <> Width - ANCHO_SCROLL) or (FScroll.Top <> ALTO_TOOLBAR) or
     (FScroll.Width <> ANCHO_SCROLL) or (FScroll.Height <> listH) then
    FScroll.SetBounds(Width - ANCHO_SCROLL, ALTO_TOOLBAR, ANCHO_SCROLL, listH);
  if (FFilter.Left <> 5) or (FFilter.Top <> 4) or (FFilter.Width <> Width - 12) or
     (FFilter.Height <> ALTO_TOOLBAR - 8) then
    FFilter.SetBounds(5, 4, Width - 12, ALTO_TOOLBAR - 8);
  FFilter.Font.Assign(Font);
end;

procedure TInspector.OcultarEditores;
begin
  FHiding := True;
  try
    FMostrando := False;
    FEdit.Visible := False;
    FSpin.Visible := False;
    FCombo.Visible := False;
  finally
    FHiding := False;
  end;
end;

procedure TInspector.CommitEdit;
var
  it: TInspectorItem;
  s: string;
  habia: Boolean;
begin
  if (not FMostrando) or (FEditItem = nil) then Exit;
  it := FEditItem;
  habia := False;
  if FEdit.Visible then begin s := FEdit.Text; habia := True; end
  else if FSpin.Visible then begin s := IntToStr(FSpin.Value); habia := True; end
  else if FCombo.Visible then begin s := FCombo.Text; habia := True; end
  else s := it.Valor;
  FEditItem := nil;
  OcultarEditores;
  if habia and (not FHiding) then SetValor(it, s);
end;

procedure TInspector.CancelarEdit;
begin
  FEditItem := nil;
  OcultarEditores;
end;

procedure TInspector.MostrarEdit(Item: TInspectorItem);
var
  r: TRect;
  s: string;
begin
  if Item = nil then Exit;
  OcultarEditores;
  FEditItem := Item;
  r := Rect(FColVal + 2, Item.Y + 2, AnchoUtil - 2, Item.Y + Item.Alto - 2);
  FEdit.SetBounds(r.Left, r.Top, r.Right - r.Left, r.Bottom - r.Top);
  FEdit.Font.Assign(Font);
  s := Item.Valor;
  s := StringReplace(s, #13#10, ' ', [rfReplaceAll]);
  s := StringReplace(s, #10, ' ', [rfReplaceAll]);
  s := StringReplace(s, #13, ' ', [rfReplaceAll]);
  FEdit.Text := s;
  FEdit.Visible := True;
  FMostrando := True;
  FEdit.SetFocus;
  FEdit.SelectAll;
end;

procedure TInspector.MostrarSpin(Item: TInspectorItem);
var
  r: TRect;
begin
  if Item = nil then Exit;
  OcultarEditores;
  FEditItem := Item;
  r := Rect(FColVal + 2, Item.Y + 2, AnchoUtil - 2, Item.Y + Item.Alto - 2);
  FSpin.SetBounds(r.Left, r.Top, r.Right - r.Left, r.Bottom - r.Top);
  FSpin.Font.Assign(Font);
  FSpin.MinValue := Item.Min;
  FSpin.MaxValue := Item.Max;
  FSpin.Value := StrToIntDef(Trim(Item.Valor), 0);
  FSpin.Visible := True;
  FMostrando := True;
  FSpin.SetFocus;
  FSpin.SelectAll;
end;

procedure TInspector.MostrarCombo(Item: TInspectorItem);
var
  r: TRect;
  i: Integer;
begin
  if Item = nil then Exit;
  OcultarEditores;
  FEditItem := Item;
  r := Rect(FColVal + 2, Item.Y + 2, AnchoUtil - 2, Item.Y + Item.Alto - 2);
  FCombo.SetBounds(r.Left, r.Top, r.Right - r.Left, r.Bottom - r.Top);
  FCombo.Font.Assign(Font);
  FMostrando := False;
  FCombo.Items.Clear;
  for i := 0 to Item.Opciones.Count - 1 do FCombo.Items.Add(Item.Opciones[i]);
  FCombo.ItemIndex := FCombo.Items.IndexOf(Item.Valor);
  FCombo.Text := Item.Valor;
  FCombo.Visible := True;
  FMostrando := True;
  FCombo.SetFocus;
  FCombo.DroppedDown := True;
end;

procedure TInspector.SetValor(Item: TInspectorItem; const Nuevo: string);
begin
  if Assigned(FOnSetValor) and (Item <> nil) then
    FOnSetValor(Item, Nuevo);
end;

procedure TInspector.Activar(Item: TInspectorItem);
var
  c: TColor;
  s: string;
begin
  if Item = nil then Exit;
  case Item.Editor of
    ieBool:
      SetValor(Item, BoolToStr(not BoolDef(Item.Valor, False), True));
    ieEnum:
      MostrarCombo(Item);
    ieEntero:
      MostrarSpin(Item);
    ieTexto:
      MostrarEdit(Item);
    ieColor:
      begin
        c := Item.ColorVal;
        if DialogoColor(c) then
          SetValor(Item, IntToStr(Integer(c)));
      end;
    ieStrings:
      begin
        s := Item.Valor;
        if DialogoTexto('Editar ' + Item.Nombre, s, s) then
          SetValor(Item, s);
      end;
    ieEvento:
      MostrarCombo(Item);
    ieFuente, ieObjeto:
      if Assigned(FOnAccion) then FOnAccion(Item);
    ieSoloLectura:
      ;
  end;
end;

procedure TInspector.Seleccionar(Item: TInspectorItem);
begin
  if Item = nil then Exit;
  FSel := FItems.IndexOf(Item);
  Invalidate;
  if Assigned(FOnSeleccion) then FOnSeleccion(Item);
end;

procedure TInspector.GuardarEstado(Item: TInspectorItem);
var
  i: Integer;
  key: string;
begin
  key := ClaveEstado(Item);
  i := FEstados.IndexOfName(key);
  if i >= 0 then FEstados.Delete(i);
  if Item.Expandido then FEstados.Add(key + '=1')
  else FEstados.Add(key + '=0');
end;

function TInspector.ClaveEstado(Item: TInspectorItem): string;
begin
  Result := IntToStr(Item.Nivel) + '|' + Item.Nombre;
end;

procedure TInspector.Alternar(Item: TInspectorItem);
begin
  if Item = nil then Exit;
  Item.Expandido := not Item.Expandido;
  GuardarEstado(Item);
  Recalcular;
  Invalidate;
end;

function TInspector.ItemEn(Y: Integer): TInspectorItem;
var
  i: Integer;
  it: TInspectorItem;
begin
  Result := nil;
  if Y < ALTO_TOOLBAR then Exit;
  if Y >= ALTO_TOOLBAR + AlturaLista then Exit;
  for i := 0 to FItems.Count - 1 do
  begin
    it := TInspectorItem(FItems[i]);
    if it.Visible and (Y >= it.Y) and (Y < it.Y + it.Alto) then
    begin
      Result := it;
      Exit;
    end;
  end;
end;

procedure TInspector.DibujarCheck(const R: TRect; Marcado: Boolean);
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.Editor;
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.Rectangle(R);
  if Marcado then
  begin
    Canvas.Pen.Color := TemaActual.Acento;
    Canvas.Pen.Width := 2;
    Canvas.MoveTo(R.Left + 2, R.Top + 6);
    Canvas.LineTo(R.Left + 5, R.Bottom - 3);
    Canvas.LineTo(R.Right - 2, R.Top + 2);
    Canvas.Pen.Width := 1;
  end;
end;

procedure TInspector.DibujarFlecha(X, Y: Integer);
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.TextoSuave;
  Canvas.Pen.Color := TemaActual.TextoSuave;
  Canvas.Polygon([Point(X, Y), Point(X + 8, Y), Point(X + 4, Y + 5)]);
end;

procedure TInspector.DibujarPuntos(X, Y: Integer);
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.TextoSuave;
  Canvas.Pen.Color := TemaActual.TextoSuave;
  Canvas.Ellipse(X, Y + 4, X + 2, Y + 6);
  Canvas.Ellipse(X + 4, Y + 4, X + 6, Y + 6);
  Canvas.Ellipse(X + 8, Y + 4, X + 10, Y + 6);
end;

procedure TInspector.DibujarGrupo(Item: TInspectorItem);
var
  r, rb: TRect;
  x: Integer;
begin
  r := Rect(0, Item.Y, AnchoUtil + ANCHO_SCROLL, Item.Y + Item.Alto);
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.PanelAlt;
  Canvas.FillRect(r);
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.MoveTo(r.Left, r.Bottom - 1);
  Canvas.LineTo(r.Right, r.Bottom - 1);

  x := 6 + (Item.Nivel - 1) * 12;
  rb := Rect(x, Item.Y + 6, x + 12, Item.Y + 18);
  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.Pen.Color := TemaActual.TextoSuave;
  Canvas.Rectangle(rb);
  Canvas.Pen.Color := TemaActual.Texto;
  Canvas.MoveTo(rb.Left + 3, (rb.Top + rb.Bottom) div 2);
  Canvas.LineTo(rb.Right - 3, (rb.Top + rb.Bottom) div 2);
  if not Item.Expandido then
  begin
    Canvas.MoveTo((rb.Left + rb.Right) div 2, rb.Top + 3);
    Canvas.LineTo((rb.Left + rb.Right) div 2, rb.Bottom - 3);
  end;

  Canvas.Font.Assign(Font);
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Color := TemaActual.Texto;
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(x + 18, Item.Y + (Item.Alto - Canvas.TextHeight('Ag')) div 2,
    Item.Nombre);
  Canvas.Font.Style := [];
end;

procedure TInspector.DibujarPropiedad(Item: TInspectorItem);
var
  r, rv: TRect;
  x, tx, ty, i: Integer;
  s: string;
  v: TColorRef;
begin
  r := Rect(0, Item.Y, AnchoUtil + ANCHO_SCROLL, Item.Y + Item.Alto);
  if FItems.IndexOf(Item) = FSel then
    Canvas.Brush.Color := TemaActual.Seleccion
  else if (FItems.IndexOf(Item) mod 2) = 0 then
    Canvas.Brush.Color := TemaActual.Panel
  else
    Canvas.Brush.Color := TemaActual.Panel;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(r);
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.MoveTo(0, r.Bottom - 1);
  Canvas.LineTo(AnchoUtil, r.Bottom - 1);

  x := 8 + (Item.Nivel - 1) * 14;
  if Item.TieneHijos then
  begin
    Canvas.Brush.Color := TemaActual.PanelAlt;
    Canvas.Pen.Color := TemaActual.TextoSuave;
    Canvas.Rectangle(Rect(x - 1, Item.Y + 6, x + 10, Item.Y + 17));
    Canvas.Pen.Color := TemaActual.Texto;
    Canvas.MoveTo(x + 1, Item.Y + 11);
    Canvas.LineTo(x + 8, Item.Y + 11);
    if not Item.Expandido then
    begin
      Canvas.MoveTo(x + 4, Item.Y + 7);
      Canvas.LineTo(x + 4, Item.Y + 15);
    end;
    Inc(x, 15);
  end;

  Canvas.Font.Assign(Font);
  Canvas.Font.Color := TemaActual.Texto;
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(x, Item.Y + (Item.Alto - Canvas.TextHeight('Ag')) div 2,
    Item.Nombre);

  rv := Rect(FColVal, Item.Y + 1, AnchoUtil - 2, Item.Y + Item.Alto - 2);
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.Editor;
  Canvas.FillRect(rv);
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.MoveTo(rv.Left, rv.Top);
  Canvas.LineTo(rv.Left, rv.Bottom);
  Canvas.MoveTo(rv.Left, rv.Bottom - 1);
  Canvas.LineTo(rv.Right, rv.Bottom - 1);

  tx := rv.Left + 5;
  ty := Item.Y + (Item.Alto - Canvas.TextHeight('Ag')) div 2;

  Canvas.Font.Color := TemaActual.Texto;
  if Item.Editor = ieSoloLectura then Canvas.Font.Color := TemaActual.TextoSuave;

  s := Item.Valor;
  s := StringReplace(s, #13#10, ' ', [rfReplaceAll]);
  s := StringReplace(s, #10, ' ', [rfReplaceAll]);
  s := StringReplace(s, #13, ' ', [rfReplaceAll]);

  case Item.Editor of
    ieBool:
      begin
        DibujarCheck(Rect(rv.Left + 4, Item.Y + 4, rv.Left + 17, Item.Y + 17),
          BoolDef(Item.Valor, False));
        tx := rv.Left + 23;
        Canvas.Brush.Style := bsClear;
        Canvas.TextOut(tx, ty, s);
      end;
    ieColor:
      begin
        v := ColorToRGB(Item.ColorVal);
        Canvas.Brush.Color := TColor(v);
        Canvas.Pen.Color := TemaActual.Borde;
        Canvas.Rectangle(Rect(rv.Left + 4, Item.Y + 4, rv.Left + 24, Item.Y + 18));
        if Item.ColorVal = clNone then
        begin
          Canvas.Pen.Color := clRed;
          Canvas.MoveTo(rv.Left + 4, Item.Y + 17);
          Canvas.LineTo(rv.Left + 23, Item.Y + 4);
        end;
        Canvas.Brush.Style := bsClear;
        tx := rv.Left + 29;
        Canvas.TextOut(tx, ty, s);
      end;
  else
    Canvas.TextOut(tx, ty, s);
  end;

  if Item.Editor in [ieEnum, ieEvento] then
    DibujarFlecha(rv.Right - 15, Item.Y + 8);

  if Item.ConBoton then
    DibujarPuntos(rv.Right - 40, Item.Y + 5)
  else if Item.Editor in [ieEntero] then
  begin
    Canvas.Brush.Color := TemaActual.TextoSuave;
    Canvas.Pen.Color := TemaActual.TextoSuave;
    Canvas.Polygon([Point(rv.Right - 14, Item.Y + 7), Point(rv.Right - 6, Item.Y + 7),
      Point(rv.Right - 10, Item.Y + 4)]);
    Canvas.Polygon([Point(rv.Right - 14, Item.Y + 14), Point(rv.Right - 6, Item.Y + 14),
      Point(rv.Right - 10, Item.Y + 17)]);
  end;
end;

procedure TInspector.DibujarDescripcion;
var
  r: TRect;
  s: string;
  ts: TTextStyle;
begin
  if FDescH <= 0 then Exit;
  r := Rect(0, Height - FDescH, Width, Height);
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.PanelAlt;
  Canvas.FillRect(r);
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.MoveTo(0, r.Top);
  Canvas.LineTo(Width, r.Top);

  if (FSel >= 0) and (FSel < FItems.Count) then
  begin
    s := TInspectorItem(FItems[FSel]).Descripcion;
    if s = '' then s := TInspectorItem(FItems[FSel]).Nombre;
  end
  else
    s := 'Selecciona una propiedad para ver su descripcion.';

  Canvas.Font.Assign(Font);
  Canvas.Font.Color := TemaActual.TextoSuave;
  Canvas.Brush.Style := bsClear;
  ts := Canvas.TextStyle;
  ts.Alignment := taLeftJustify;
  ts.Layout := tlTop;
  ts.SingleLine := False;
  ts.Clipping := True;
  ts.WordBreak := True;
  ts.ShowPrefix := False;
  Canvas.TextRect(Rect(r.Left + 8, r.Top + 6, r.Right - 8, r.Bottom - 4),
    r.Left + 8, r.Top + 6, s, ts);
end;

procedure TInspector.Paint;
var
  i: Integer;
  it: TInspectorItem;
  r: TRect;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.FillRect(ClientRect);

  if FItems <> nil then
    for i := 0 to FItems.Count - 1 do
    begin
      it := TInspectorItem(FItems[i]);
      if not it.Visible then Continue;
      if it.Y + it.Alto <= ALTO_TOOLBAR then Continue;
      if it.Y >= ALTO_TOOLBAR + AlturaLista then Break;
      if it.EsGrupo then DibujarGrupo(it) else DibujarPropiedad(it);
    end;

  { barra superior y borde }
  r := Rect(0, 0, Width, ALTO_TOOLBAR);
  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.FillRect(r);
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.MoveTo(0, ALTO_TOOLBAR - 1);
  Canvas.LineTo(Width, ALTO_TOOLBAR - 1);

  DibujarDescripcion;
end;

procedure TInspector.Resize;
begin
  inherited Resize;
  if (FItems = nil) or (FFilter = nil) then Exit;
  Recalcular;
  Invalidate;
end;

procedure TInspector.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  it: TInspectorItem;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then Exit;
  it := ItemEn(Y);
  if it = nil then Exit;

  if it.EsGrupo then
  begin
    Alternar(it);
    Exit;
  end;

  Seleccionar(it);

  if it.TieneHijos and (X < 8 + (it.Nivel - 1) * 14 + 16) then
  begin
    Alternar(it);
    Exit;
  end;

  if X < FColVal then Exit;

  if it.ConBoton and (X >= AnchoUtil - 46) and (X <= AnchoUtil - 28) then
  begin
    if it.Editor = ieEvento then
    begin
      if Assigned(FOnCrearEvento) then FOnCrearEvento(it);
    end
    else if (it.Editor = ieFuente) or (it.Editor = ieObjeto) then
    begin
      if Assigned(FOnAccion) then FOnAccion(it);
    end
    else
      Activar(it);
    Exit;
  end;

  if (it.Editor in [ieEnum, ieEvento]) and (X >= AnchoUtil - 22) then
  begin
    MostrarCombo(it);
    Exit;
  end;

  Activar(it);
end;

procedure TInspector.DblClick;
var
  it: TInspectorItem;
begin
  inherited DblClick;
  it := ItemEn(ScreenToClient(Mouse.CursorPos).Y);
  if it = nil then Exit;
  if it.EsGrupo then
  begin
    Alternar(it);
    Exit;
  end;
  Seleccionar(it);
  if (it.Editor = ieEvento) and Assigned(FOnCrearEvento) then
    FOnCrearEvento(it)
  else if it.TieneHijos then
    Alternar(it)
  else
    Activar(it);
end;

function TInspector.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if FScrollMax <= 0 then Exit;
  Dec(FScrollTop, WheelDelta div 4);
  if FScrollTop < 0 then FScrollTop := 0;
  if FScrollTop > FScrollMax then FScrollTop := FScrollMax;
  FHiding := True;
  try
    FScroll.Position := FScrollTop;
  finally
    FHiding := False;
  end;
  Invalidate;
  Result := True;
end;

procedure TInspector.EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    CommitEdit;
    Key := 0;
  end
  else if Key = VK_ESCAPE then
  begin
    CancelarEdit;
    Key := 0;
  end;
end;

procedure TInspector.EditExit(Sender: TObject);
begin
  if not FHiding then CommitEdit;
end;

procedure TInspector.SpinKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    CommitEdit;
    Key := 0;
  end
  else if Key = VK_ESCAPE then
  begin
    CancelarEdit;
    Key := 0;
  end;
end;

procedure TInspector.SpinExit(Sender: TObject);
begin
  if not FHiding then CommitEdit;
end;

procedure TInspector.ComboSelect(Sender: TObject);
begin
  if FMostrando and (not FHiding) then CommitEdit;
end;

procedure TInspector.ComboExit(Sender: TObject);
begin
  { sin seleccion no se aplica nada; solo se oculta }
  if not FHiding then OcultarEditores;
end;

end.
