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
  Buttons, Spin, ExtCtrls, LCLType, LCLIntf, Dialogs, TypInfo, UTema;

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
    Padre: TInspectorItem;  { contenedor del que depende (grupo o propiedad) }
    TotalHijos: Integer;    { propiedades totales bajo este grupo }
    VisiblesHijos: Integer; { propiedades visibles bajo este grupo }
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
    FClear: TSpeedButton;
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
    procedure ClearFilter(Sender: TObject);
    procedure ScrollChange(Sender: TObject);
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditExit(Sender: TObject);
    procedure SpinKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure SpinExit(Sender: TObject);
    procedure ComboSelect(Sender: TObject);
    procedure ComboExit(Sender: TObject);
    procedure ComboKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ComboDrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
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
    procedure AplicarTema;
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
function TextoAColor(const S: string; out C: TColor): Boolean;
function NombreColor(C: TColor): string;
procedure LlenarColores(Lista: TStrings);

implementation

const
  ALTO_TOOLBAR = 28;
  ALTO_DESC = 60;
  ANCHO_SCROLL = 15;

{ captura de pantalla y teclado (win32) }
function WinGetDC(hWnd: PtrUInt): PtrUInt; stdcall; external 'user32.dll' name 'GetDC';
function WinReleaseDC(hWnd: PtrUInt; hDC: PtrUInt): Integer; stdcall; external 'user32.dll' name 'ReleaseDC';
function WinGetPixel(hDC: PtrUInt; X, Y: Integer): Cardinal; stdcall; external 'gdi32.dll' name 'GetPixel';
function WinGetAsyncKeyState(vKey: Integer): SmallInt; stdcall; external 'user32.dll' name 'GetAsyncKeyState';
function WinSetCapture(hWnd: PtrUInt): PtrUInt; stdcall; external 'user32.dll' name 'SetCapture';
function WinReleaseCapture: Integer; stdcall; external 'user32.dll' name 'ReleaseCapture';
function WinBitBlt(DestDC: PtrUInt; X, Y, W, H: Integer; SrcDC: PtrUInt;
  SrcX, SrcY: Integer; Rop: Cardinal): Integer; stdcall; external 'gdi32.dll' name 'BitBlt';

type
  { Lupa de captura: sigue al raton, muestra 36x36 a 5x y permite coger el color. }
  TDlgLupa = class(TForm)
  private
    FPaint: TPaintBox;
    FLbl: TLabel;
    FTimer: TTimer;
    FBmp: TBitmap;
    FColor: TColor;
    procedure Tick(Sender: TObject);
    procedure PaintLupa(Sender: TObject);
    procedure Pick(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure AlMostrar(Sender: TObject);
    procedure AlOcultar(Sender: TObject);
    procedure Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
    destructor Destroy; override;
  end;

  { Captura de pantalla en una ventana modal: el usuario mueve el raton
    sobre la imagen y hace clic para coger el color. Sin bucles globales. }
  TDlgCaptura = class(TForm)
  private
    FImg: TImage;
    FScroll: TScrollBox;
    FLbl: TLabel;
    FZoom: TComboBox;
    FSwatch: TPanel;
    FBmp: TBitmap;
    FColor: TColor;
    procedure ImgMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ImgDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ZoomChange(Sender: TObject);
    procedure Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AplicarZoom;
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
    destructor Destroy; override;
  end;

  TDlgColor = class(TForm)
  private
    FColor: TColor;
    FOldColor: TColor;
    FUpdating: Boolean;
    FPreview: TPaintBox;
    FSV: TPaintBox;
    FHue: TPaintBox;
    FMem: TPaintBox;
    FHex: TEdit;
    FR, FG, FB, FH, FS, FV: TSpinEdit;
    FAlfa: TSpinEdit;
    FAlfaBar: TScrollBar;
    FLblSel: TLabel;
    FMemSel: Integer;
    procedure SetColor(Value: TColor);
    procedure ActualizarSel;
    procedure Cambio(Sender: TObject);
    procedure PreviewPaint(Sender: TObject);
    procedure SVPaint(Sender: TObject);
    procedure HuePaint(Sender: TObject);
    procedure MemPaint(Sender: TObject);
    procedure SVMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SVMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HueMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HueMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure MemMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure AlfaCambio(Sender: TObject);
    procedure AlfaBarCambio(Sender: TObject);
    procedure GuardarMemoria(Sender: TObject);
    procedure QuitarMemoria(Sender: TObject);
    procedure CuentaGotas(Sender: TObject);
    procedure Lupa(Sender: TObject);
    procedure Aceptar(Sender: TObject);
    procedure Sistema(Sender: TObject);
    procedure Mostrar(Sender: TObject);
    procedure AplicarHSV;
    procedure AplicarRGB;
    function ColorEfectivo: TColor;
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

{ Acepta nombres de color tipo clNavy, silver, maroon, etc. }
function ColorPorNombre(const S: string; out C: TColor): Boolean;
var
  t: string;
  function Es(const A: string): Boolean;
  begin
    Result := (t = A) or (t = 'cl' + A);
  end;
begin
  Result := True;
  t := LowerCase(Trim(S));
  if Es('black') or (t = 'negro') then C := clBlack
  else if Es('maroon') or (t = 'granate') then C := clMaroon
  else if Es('green') or (t = 'verde') then C := clGreen
  else if Es('olive') or (t = 'oliva') then C := clOlive
  else if Es('navy') or (t = 'azulmarino') then C := clNavy
  else if Es('purple') or (t = 'purpura') then C := clPurple
  else if Es('teal') or (t = 'verdeazulado') then C := clTeal
  else if Es('gray') or Es('grey') or (t = 'gris') then C := clGray
  else if Es('silver') or (t = 'plata') then C := clSilver
  else if Es('red') or (t = 'rojo') then C := clRed
  else if Es('lime') or (t = 'lima') then C := clLime
  else if Es('yellow') or (t = 'amarillo') then C := clYellow
  else if Es('blue') or (t = 'azul') then C := clBlue
  else if Es('fuchsia') or Es('magenta') then C := clFuchsia
  else if Es('aqua') or Es('cyan') then C := clAqua
  else if Es('white') or (t = 'blanco') then C := clWhite
  else if Es('moneygreen') then C := clMoneyGreen
  else if Es('skyblue') then C := clSkyBlue
  else if Es('cream') then C := clCream
  else if Es('medgray') then C := clMedGray
  else if Es('none') or (t = 'ninguno') then C := clNone
  else if Es('default') or (t = 'pordefecto') then C := clDefault
  else
    Result := False;
end;

{ Convierte texto libre (#RRGGBB, entero o nombre clXxx) en TColor. }
function TextoAColor(const S: string; out C: TColor): Boolean;
var
  t: string;
  n: Int64;
begin
  Result := False;
  t := Trim(S);
  if t = '' then Exit;
  if HexAColor(t, C) then Exit(True);
  if ColorPorNombre(t, C) then Exit(True);
  if TryStrToInt64(t, n) then
  begin
    C := TColor(n);
    Exit(True);
  end;
end;

function NombreColor(C: TColor): string;
begin
  if C = clNone then Result := 'clNone'
  else if C = clDefault then Result := 'clDefault'
  else if C = clBlack then Result := 'clBlack'
  else if C = clMaroon then Result := 'clMaroon'
  else if C = clGreen then Result := 'clGreen'
  else if C = clOlive then Result := 'clOlive'
  else if C = clNavy then Result := 'clNavy'
  else if C = clPurple then Result := 'clPurple'
  else if C = clTeal then Result := 'clTeal'
  else if C = clGray then Result := 'clGray'
  else if C = clSilver then Result := 'clSilver'
  else if C = clRed then Result := 'clRed'
  else if C = clLime then Result := 'clLime'
  else if C = clYellow then Result := 'clYellow'
  else if C = clBlue then Result := 'clBlue'
  else if C = clFuchsia then Result := 'clFuchsia'
  else if C = clAqua then Result := 'clAqua'
  else if C = clWhite then Result := 'clWhite'
  else if C = clMoneyGreen then Result := 'clMoneyGreen'
  else if C = clSkyBlue then Result := 'clSkyBlue'
  else if C = clCream then Result := 'clCream'
  else if C = clMedGray then Result := 'clMedGray'
  else Result := ColorHex(C);
end;

procedure LlenarColores(Lista: TStrings);
begin
  if Lista = nil then Exit;
  Lista.Clear;
  Lista.Add('clBlack');
  Lista.Add('clMaroon');
  Lista.Add('clGreen');
  Lista.Add('clOlive');
  Lista.Add('clNavy');
  Lista.Add('clPurple');
  Lista.Add('clTeal');
  Lista.Add('clGray');
  Lista.Add('clSilver');
  Lista.Add('clRed');
  Lista.Add('clLime');
  Lista.Add('clYellow');
  Lista.Add('clBlue');
  Lista.Add('clFuchsia');
  Lista.Add('clAqua');
  Lista.Add('clWhite');
  Lista.Add('clMoneyGreen');
  Lista.Add('clSkyBlue');
  Lista.Add('clCream');
  Lista.Add('clMedGray');
  Lista.Add('clNone');
  Lista.Add('clDefault');
end;

var
  FRecientes: TStringList;

function ListaRecientes: TStringList;
begin
  if FRecientes = nil then
  begin
    FRecientes := TStringList.Create;
    FRecientes.CaseSensitive := False;
    FRecientes.Duplicates := dupIgnore;
    FRecientes.Add('#000080'); { navy }
    FRecientes.Add('#C0C0C0'); { silver }
    FRecientes.Add('#800000'); { maroon }
    FRecientes.Add('#008080'); { teal }
    FRecientes.Add('#808000'); { olive }
    FRecientes.Add('#800080'); { purple }
    FRecientes.Add('#808080'); { gray }
    FRecientes.Add('#FF0000');
    FRecientes.Add('#00FF00');
    FRecientes.Add('#0000FF');
    FRecientes.Add('#FFFF00');
    FRecientes.Add('#00FFFF');
    FRecientes.Add('#FF00FF');
    FRecientes.Add('#000000');
    FRecientes.Add('#FFFFFF');
  end;
  Result := FRecientes;
end;

procedure AgregarReciente(const Hex: string);
var
  sl: TStringList;
  i: Integer;
begin
  sl := ListaRecientes;
  i := sl.IndexOf(Hex);
  if i >= 0 then sl.Delete(i);
  sl.Insert(0, Hex);
  while sl.Count > 30 do sl.Delete(sl.Count - 1);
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

function MezclarColor(C1, C2: TColor; A: Integer): TColor;
var
  v1, v2: TColorRef;
  r, g, b: Integer;
begin
  if A <= 0 then Exit(C2);
  if A >= 255 then Exit(C1);
  v1 := ColorToRGB(C1);
  v2 := ColorToRGB(C2);
  r := (GetRValue(v1) * A + GetRValue(v2) * (255 - A)) div 255;
  g := (GetGValue(v1) * A + GetGValue(v2) * (255 - A)) div 255;
  b := (GetBValue(v1) * A + GetBValue(v2) * (255 - A)) div 255;
  Result := TColor(r or (g shl 8) or (b shl 16));
end;

{ ---------------------------------------------------------------------------
  Dialogo de texto multilinea
  --------------------------------------------------------------------------- }

type
  TDialogoTextoHelper = class
  public
    Memo: TMemo;
    Estado: TLabel;
    procedure ActualizarEstado;
    procedure MemoChange(Sender: TObject);
    procedure MemoKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure MemoClick(Sender: TObject);
    procedure DoLimpiar(Sender: TObject);
    procedure DoCopiar(Sender: TObject);
    procedure DoPegar(Sender: TObject);
  end;

procedure TDialogoTextoHelper.ActualizarEstado;
begin
  if (Memo <> nil) and (Estado <> nil) then
    Estado.Caption := Format('Fila %d, Col %d',
      [Memo.CaretPos.Y + 1, Memo.CaretPos.X + 1]);
end;

procedure TDialogoTextoHelper.MemoChange(Sender: TObject);
begin
  ActualizarEstado;
end;

procedure TDialogoTextoHelper.MemoKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  ActualizarEstado;
end;

procedure TDialogoTextoHelper.MemoClick(Sender: TObject);
begin
  ActualizarEstado;
end;

procedure TDialogoTextoHelper.DoLimpiar(Sender: TObject);
begin
  Memo.Lines.Clear;
  Memo.SetFocus;
  ActualizarEstado;
end;

procedure TDialogoTextoHelper.DoCopiar(Sender: TObject);
begin
  Memo.CopyToClipboard;
end;

procedure TDialogoTextoHelper.DoPegar(Sender: TObject);
begin
  Memo.PasteFromClipboard;
  ActualizarEstado;
end;

function DialogoTexto(const Titulo, TextoInicial: string; var Resultado: string): Boolean;
var
  f: TForm;
  memo: TMemo;
  ok, cancel, bLimpiar, bCopiar, bPegar: TButton;
  lblEstado: TLabel;
  h: TDialogoTextoHelper;
begin
  Result := False;
  f := TForm.CreateNew(nil);
  h := TDialogoTextoHelper.Create;
  try
    f.Caption := Titulo;
    f.BorderStyle := bsSizeable;
    f.Position := poScreenCenter;
    f.ClientWidth := 560;
    f.ClientHeight := 410;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;

    memo := TMemo.Create(f);
    memo.Parent := f;
    memo.SetBounds(10, 10, f.ClientWidth - 20, f.ClientHeight - 96);
    memo.Anchors := [akLeft, akTop, akRight, akBottom];
    memo.ScrollBars := ssBoth;
    memo.WordWrap := False;
    memo.Font.Name := 'Consolas';
    memo.Font.Size := 10;
    memo.Lines.Text := TextoInicial;

    bLimpiar := TButton.Create(f);
    bLimpiar.Parent := f;
    bLimpiar.Caption := 'Limpiar';
    bLimpiar.SetBounds(10, f.ClientHeight - 76, 78, 28);
    bLimpiar.Anchors := [akLeft, akBottom];

    bCopiar := TButton.Create(f);
    bCopiar.Parent := f;
    bCopiar.Caption := 'Copiar';
    bCopiar.SetBounds(92, f.ClientHeight - 76, 78, 28);
    bCopiar.Anchors := [akLeft, akBottom];

    bPegar := TButton.Create(f);
    bPegar.Parent := f;
    bPegar.Caption := 'Pegar';
    bPegar.SetBounds(174, f.ClientHeight - 76, 78, 28);
    bPegar.Anchors := [akLeft, akBottom];

    lblEstado := TLabel.Create(f);
    lblEstado.Parent := f;
    lblEstado.Caption := '';
    lblEstado.SetBounds(262, f.ClientHeight - 70, 150, 18);
    lblEstado.Anchors := [akLeft, akBottom];

    ok := TButton.Create(f);
    ok.Parent := f;
    ok.Caption := 'Aceptar';
    ok.ModalResult := mrOk;
    ok.SetBounds(f.ClientWidth - 190, f.ClientHeight - 76, 84, 28);
    ok.Anchors := [akRight, akBottom];

    cancel := TButton.Create(f);
    cancel.Parent := f;
    cancel.Caption := 'Cancelar';
    cancel.ModalResult := mrCancel;
    cancel.SetBounds(f.ClientWidth - 100, f.ClientHeight - 76, 84, 28);
    cancel.Anchors := [akRight, akBottom];

    h.Memo := memo;
    h.Estado := lblEstado;
    memo.OnChange := h.MemoChange;
    memo.OnKeyUp := h.MemoKeyUp;
    memo.OnClick := h.MemoClick;
    bLimpiar.OnClick := h.DoLimpiar;
    bCopiar.OnClick := h.DoCopiar;
    bPegar.OnClick := h.DoPegar;

    f.ActiveControl := memo;
    h.ActualizarEstado;
    if f.ShowModal = mrOk then
    begin
      Resultado := memo.Lines.Text;
      Result := True;
    end;
  finally
    h.Free;
    f.Free;
  end;
end;

{ ---------------------------------------------------------------------------
  Dialogo de color (gradiente SV + barra de tono + memoria + Hex/RGB)
  --------------------------------------------------------------------------- }

const
  MEMCOLS = 9;
  MEMSW = 18;
  MEMGAP = 2;

{ ---------------------------------------------------------------------------
  Lupa de captura
  --------------------------------------------------------------------------- }

constructor TDlgLupa.CreateNew(AOwner: TComponent; Num: Integer);
begin
  inherited CreateNew(AOwner, Num);
  Caption := 'Lupa';
  BorderStyle := bsNone;
  FormStyle := fsStayOnTop;
  ClientWidth := 190;
  ClientHeight := 214;
  Color := clBlack;
  KeyPreview := True;
  OnShow := AlMostrar;
  OnHide := AlOcultar;
  OnKeyDown := Tecla;
  OnMouseDown := Pick;

  FPaint := TPaintBox.Create(Self);
  FPaint.Parent := Self;
  FPaint.SetBounds(5, 5, 180, 180);
  FPaint.OnPaint := PaintLupa;
  FPaint.OnMouseDown := Pick;

  FLbl := TLabel.Create(Self);
  FLbl.Parent := Self;
  FLbl.Font.Color := clWhite;
  FLbl.SetBounds(5, 190, 180, 18);
  FLbl.Caption := 'Flechas+Enter o clic';

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 60;
  FTimer.Enabled := False;
  FTimer.OnTimer := Tick;

  FBmp := TBitmap.Create;
  FBmp.SetSize(36, 36);
end;

destructor TDlgLupa.Destroy;
begin
  FBmp.Free;
  inherited Destroy;
end;

procedure TDlgLupa.AlMostrar(Sender: TObject);
begin
  FTimer.Enabled := True;
  Tick(nil);
end;

procedure TDlgLupa.AlOcultar(Sender: TObject);
begin
  FTimer.Enabled := False;
  WinReleaseCapture;
end;

procedure TDlgLupa.Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    FColor := FBmp.Canvas.Pixels[FBmp.Width div 2, FBmp.Height div 2];
    ModalResult := mrOk;
    Key := 0;
  end
  else if Key = VK_ESCAPE then
  begin
    ModalResult := mrCancel;
    Key := 0;
  end;
end;

procedure TDlgLupa.Tick(Sender: TObject);
var
  x, y, dx, dy: Integer;
  hdc: PtrUInt;
  c: Cardinal;
begin
  x := Mouse.CursorPos.X + 28;
  y := Mouse.CursorPos.Y + 28;
  if x + 190 > Screen.Width then x := Screen.Width - 190;
  if y + 214 > Screen.Height then y := Screen.Height - 214;
  if x < 0 then x := 0;
  if y < 0 then y := 0;
  SetBounds(x, y, 190, 214);
  FLbl.Caption := Format('Lupa: %d, %d a 5x',
    [Mouse.CursorPos.X, Mouse.CursorPos.Y]);

  hdc := WinGetDC(0);
  try
    for dy := 0 to 35 do
      for dx := 0 to 35 do
      begin
        x := Mouse.CursorPos.X - 18 + dx;
        y := Mouse.CursorPos.Y - 18 + dy;
        c := WinGetPixel(hdc, x, y);
        FBmp.Canvas.Pixels[dx, dy] := TColor(c);
      end;
  finally
    WinReleaseDC(0, hdc);
  end;
  FPaint.Invalidate;
end;

procedure TDlgLupa.PaintLupa(Sender: TObject);
begin
  FPaint.Canvas.StretchDraw(Rect(0, 0, FPaint.Width, FPaint.Height), FBmp);
  FPaint.Canvas.Pen.Color := clWhite;
  FPaint.Canvas.MoveTo(FPaint.Width div 2, FPaint.Height div 2 - 8);
  FPaint.Canvas.LineTo(FPaint.Width div 2, FPaint.Height div 2 + 8);
  FPaint.Canvas.MoveTo(FPaint.Width div 2 - 8, FPaint.Height div 2);
  FPaint.Canvas.LineTo(FPaint.Width div 2 + 8, FPaint.Height div 2);
  FPaint.Canvas.Pen.Color := clBlack;
  FPaint.Canvas.Rectangle(FPaint.Width div 2 - 2, FPaint.Height div 2 - 2,
    FPaint.Width div 2 + 2, FPaint.Height div 2 + 2);
end;

procedure TDlgLupa.Pick(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then Exit;
  FColor := FBmp.Canvas.Pixels[FBmp.Width div 2, FBmp.Height div 2];
  ModalResult := mrOk;
end;

function LupaColor(var C: TColor): Boolean;
var
  f: TDlgLupa;
begin
  Result := False;
  f := TDlgLupa.CreateNew(nil);
  try
    if f.ShowModal = mrOk then
    begin
      C := f.FColor;
      Result := True;
    end;
  finally
    f.Free;
  end;
end;

{ ---------------------------------------------------------------------------
  Captura de pantalla (sin bucles globales: todo ocurre en una ventana modal)
  --------------------------------------------------------------------------- }

constructor TDlgCaptura.CreateNew(AOwner: TComponent; Num: Integer);
var
  top, bottom: TPanel;
  bOk, bCancel: TButton;
  hdc: PtrUInt;
begin
  inherited CreateNew(AOwner, Num);
  Caption := 'Capturar color';
  BorderStyle := bsSizeable;
  Position := poScreenCenter;
  ClientWidth := 900;
  ClientHeight := 640;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  KeyPreview := True;
  OnKeyDown := Tecla;
  FColor := clWhite;

  FBmp := TBitmap.Create;
  FBmp.Width := Screen.Width;
  FBmp.Height := Screen.Height;
  FBmp.PixelFormat := pf24bit;
  hdc := WinGetDC(0);
  try
    WinBitBlt(FBmp.Canvas.Handle, 0, 0, FBmp.Width, FBmp.Height, hdc, 0, 0,
      Cardinal($00CC0020));
  finally
    WinReleaseDC(0, hdc);
  end;

  top := TPanel.Create(Self);
  top.Parent := Self;
  top.Align := alTop;
  top.Height := 32;
  top.BevelOuter := bvNone;

  FLbl := TLabel.Create(Self);
  FLbl.Parent := top;
  FLbl.SetBounds(8, 8, 700, 18);
  FLbl.Caption := 'Mueve el raton sobre la imagen y haz clic para coger el color.';

  FZoom := TComboBox.Create(Self);
  FZoom.Parent := top;
  FZoom.Style := csDropDownList;
  FZoom.SetBounds(760, 4, 120, 24);
  FZoom.Items.Add('1x');
  FZoom.Items.Add('2x');
  FZoom.Items.Add('4x');
  FZoom.ItemIndex := 0;
  FZoom.OnChange := ZoomChange;

  bottom := TPanel.Create(Self);
  bottom.Parent := Self;
  bottom.Align := alBottom;
  bottom.Height := 42;
  bottom.BevelOuter := bvNone;

  FSwatch := TPanel.Create(Self);
  FSwatch.Parent := bottom;
  FSwatch.SetBounds(8, 6, 60, 28);
  FSwatch.Color := FColor;
  FSwatch.BevelOuter := bvLowered;

  bOk := TButton.Create(Self);
  bOk.Parent := bottom;
  bOk.Caption := 'Coger color';
  bOk.ModalResult := mrOk;
  bOk.SetBounds(600, 6, 100, 28);
  bOk.Anchors := [akRight, akBottom];
  bOk.Default := True;

  bCancel := TButton.Create(Self);
  bCancel.Parent := bottom;
  bCancel.Caption := 'Cancelar';
  bCancel.ModalResult := mrCancel;
  bCancel.SetBounds(710, 6, 88, 28);
  bCancel.Anchors := [akRight, akBottom];
  bCancel.Cancel := True;

  FScroll := TScrollBox.Create(Self);
  FScroll.Parent := Self;
  FScroll.Align := alClient;
  FScroll.BorderStyle := bsNone;

  FImg := TImage.Create(Self);
  FImg.Parent := FScroll;
  FImg.Picture.Bitmap.Assign(FBmp);
  FImg.Stretch := True;
  FImg.AutoSize := False;
  FImg.OnMouseMove := ImgMove;
  FImg.OnMouseDown := ImgDown;
  FScroll.TabStop := True;
  ActiveControl := FScroll;
  AplicarZoom;
end;

destructor TDlgCaptura.Destroy;
begin
  FBmp.Free;
  inherited Destroy;
end;

procedure TDlgCaptura.AplicarZoom;
var
  f: Integer;
begin
  if (FZoom = nil) or (FImg = nil) then Exit;
  case FZoom.ItemIndex of
    1: f := 2;
    2: f := 4;
  else
    f := 1;
  end;
  FImg.SetBounds(0, 0, FBmp.Width * f, FBmp.Height * f);
end;

procedure TDlgCaptura.ZoomChange(Sender: TObject);
begin
  AplicarZoom;
end;

procedure TDlgCaptura.ImgMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  sx, sy: Integer;
  c: TColor;
begin
  if (FImg.Width <= 0) or (FImg.Height <= 0) then Exit;
  sx := X * FBmp.Width div FImg.Width;
  sy := Y * FBmp.Height div FImg.Height;
  if (sx < 0) or (sy < 0) or (sx >= FBmp.Width) or (sy >= FBmp.Height) then Exit;
  c := FBmp.Canvas.Pixels[sx, sy];
  FColor := c;
  FSwatch.Color := c;
  FLbl.Caption := Format('%d, %d   %s', [sx, sy, NombreColor(c)]);
end;

procedure TDlgCaptura.ImgDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then Exit;
  ImgMove(Sender, Shift, X, Y);
  ModalResult := mrOk;
end;

procedure TDlgCaptura.Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    ModalResult := mrCancel;
    Key := 0;
  end;
end;

function CapturarColor(var C: TColor; ZoomInicial: Integer): Boolean;
var
  f: TDlgCaptura;
begin
  Result := False;
  f := TDlgCaptura.CreateNew(nil);
  try
    if ZoomInicial >= 4 then f.FZoom.ItemIndex := 2
    else if ZoomInicial >= 2 then f.FZoom.ItemIndex := 1
    else f.FZoom.ItemIndex := 0;
    f.AplicarZoom;
    f.FColor := C;
    f.FSwatch.Color := C;
    if f.ShowModal = mrOk then
    begin
      C := f.FColor;
      Result := True;
    end;
  finally
    f.Free;
  end;
end;

constructor TDlgColor.CreateNew(AOwner: TComponent; Num: Integer);
var
  lbl: TLabel;
  bOk, bCancel, bSys, bMemSave, bMemDel, bGotero, bLupa: TButton;

  function NuevaEtiqueta(const S: string; X, Y: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Caption := S;
    Result.SetBounds(X, Y + 4, 22, 18);
  end;

  function NuevoSpin(X, Y: Integer): TSpinEdit;
  begin
    Result := TSpinEdit.Create(Self);
    Result.Parent := Self;
    Result.SetBounds(X, Y, 62, 24);
    Result.MinValue := 0;
    Result.MaxValue := 255;
    Result.OnChange := Cambio;
  end;

begin
  inherited CreateNew(AOwner, Num);
  Caption := 'Seleccionar color';
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  ClientWidth := 440;
  ClientHeight := 424;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  FColor := clBlack;
  FOldColor := clBlack;
  FMemSel := -1;
  OnShow := Mostrar;

  FSV := TPaintBox.Create(Self);
  FSV.Parent := Self;
  FSV.SetBounds(12, 12, 220, 150);
  FSV.OnPaint := SVPaint;
  FSV.OnMouseDown := SVMouseDown;
  FSV.OnMouseMove := SVMouseMove;

  FHue := TPaintBox.Create(Self);
  FHue.Parent := Self;
  FHue.SetBounds(12, 168, 220, 18);
  FHue.OnPaint := HuePaint;
  FHue.OnMouseDown := HueMouseDown;
  FHue.OnMouseMove := HueMouseMove;

  FPreview := TPaintBox.Create(Self);
  FPreview.Parent := Self;
  FPreview.SetBounds(244, 12, 180, 64);
  FPreview.OnPaint := PreviewPaint;

  FLblSel := TLabel.Create(Self);
  FLblSel.Parent := Self;
  FLblSel.SetBounds(244, 272, 184, 18);
  FLblSel.Font.Style := [fsBold];

  lbl := NuevaEtiqueta('Memoria', 244, 82);
  lbl.Width := 80;

  FMem := TPaintBox.Create(Self);
  FMem.Parent := Self;
  FMem.SetBounds(244, 102, MEMCOLS * (MEMSW + MEMGAP), 3 * (MEMSW + MEMGAP));
  FMem.OnPaint := MemPaint;
  FMem.OnMouseDown := MemMouseDown;

  lbl := NuevaEtiqueta('Hex/nombre', 244, 160);
  lbl.Width := 84;

  FHex := TEdit.Create(Self);
  FHex.Parent := Self;
  FHex.SetBounds(332, 158, 92, 24);
  FHex.OnChange := Cambio;

  lbl := NuevaEtiqueta('R', 244, 190);
  FR := NuevoSpin(266, 186);
  lbl := NuevaEtiqueta('G', 336, 190);
  FG := NuevoSpin(358, 186);
  lbl := NuevaEtiqueta('B', 244, 218);
  FB := NuevoSpin(266, 214);
  lbl := NuevaEtiqueta('H', 336, 218);
  FH := NuevoSpin(358, 214); FH.MaxValue := 359;
  lbl := NuevaEtiqueta('S', 244, 246);
  FS := NuevoSpin(266, 242); FS.MaxValue := 100;
  lbl := NuevaEtiqueta('V', 336, 246);
  FV := NuevoSpin(358, 242); FV.MaxValue := 100;

  bSys := TButton.Create(Self);
  bSys.Parent := Self;
  bSys.Caption := 'Mas colores...';
  bSys.SetBounds(12, 200, 120, 28);
  bSys.OnClick := Sistema;

  bMemSave := TButton.Create(Self);
  bMemSave.Parent := Self;
  bMemSave.Caption := 'Guardar color';
  bMemSave.SetBounds(12, 236, 104, 26);
  bMemSave.OnClick := GuardarMemoria;

  bMemDel := TButton.Create(Self);
  bMemDel.Parent := Self;
  bMemDel.Caption := 'Quitar color';
  bMemDel.SetBounds(122, 236, 104, 26);
  bMemDel.OnClick := QuitarMemoria;

  bGotero := TButton.Create(Self);
  bGotero.Parent := Self;
  bGotero.Caption := 'Gotero';
  bGotero.SetBounds(12, 268, 104, 26);
  bGotero.OnClick := CuentaGotas;

  bLupa := TButton.Create(Self);
  bLupa.Parent := Self;
  bLupa.Caption := 'Lupa';
  bLupa.SetBounds(122, 268, 104, 26);
  bLupa.OnClick := Lupa;

  lbl := NuevaEtiqueta('Alfa', 12, 302);
  FAlfa := NuevoSpin(44, 298);
  FAlfa.MaxValue := 255;
  FAlfa.Value := 255;
  FAlfa.OnChange := AlfaCambio;

  FAlfaBar := TScrollBar.Create(Self);
  FAlfaBar.Parent := Self;
  FAlfaBar.Kind := sbHorizontal;
  FAlfaBar.SetBounds(106, 300, 126, 18);
  FAlfaBar.Min := 0;
  FAlfaBar.Max := 255;
  FAlfaBar.Position := 255;
  FAlfaBar.OnChange := AlfaBarCambio;

  lbl := NuevaEtiqueta('(alfa se aplica al color)', 12, 328);
  lbl.Width := 220;

  bOk := TButton.Create(Self);
  bOk.Parent := Self;
  bOk.Caption := 'Aceptar';
  bOk.SetBounds(244, 376, 88, 30);
  bOk.ModalResult := mrOk;
  bOk.Default := True;
  bOk.OnClick := Aceptar;

  bCancel := TButton.Create(Self);
  bCancel.Parent := Self;
  bCancel.Caption := 'Cancelar';
  bCancel.SetBounds(340, 376, 88, 30);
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
  if FPreview <> nil then FPreview.Invalidate;
  if FSV <> nil then FSV.Invalidate;
  if FHue <> nil then FHue.Invalidate;
  ActualizarSel;
end;

procedure TDlgColor.Cambio(Sender: TObject);
var
  c: TColor;
  vr: TColorRef;
  h, s, v: Integer;
begin
  if FUpdating then Exit;
  if (FR = nil) or (FG = nil) or (FB = nil) or (FH = nil) or
     (FS = nil) or (FV = nil) or (FHex = nil) then Exit;
  if Sender = FHex then
  begin
    if HexAColor(FHex.Text, c) or ColorPorNombre(FHex.Text, c) then
    begin
      FColor := c;
      vr := ColorToRGB(c);
      FUpdating := True;
      try
        FR.Value := GetRValue(vr);
        FG.Value := GetGValue(vr);
        FB.Value := GetBValue(vr);
        h := FH.Value; s := FS.Value; v := FV.Value;
        RGBaHSV(FR.Value, FG.Value, FB.Value, h, s, v);
        FH.Value := h; FS.Value := s; FV.Value := v;
      finally
        FUpdating := False;
      end;
      FPreview.Invalidate;
      FSV.Invalidate;
      FHue.Invalidate;
    end;
  end
  else if (Sender = FH) or (Sender = FS) or (Sender = FV) then
    AplicarHSV
  else
    AplicarRGB;
end;

procedure TDlgColor.AplicarHSV;
var
  c: TColor;
  vr: TColorRef;
begin
  if FUpdating then Exit;
  c := HSVaColor(FH.Value, FS.Value, FV.Value);
  FColor := c;
  vr := ColorToRGB(c);
  FUpdating := True;
  try
    FR.Value := GetRValue(vr); FG.Value := GetGValue(vr); FB.Value := GetBValue(vr);
    FHex.Text := ColorHex(c);
  finally
    FUpdating := False;
  end;
  FPreview.Invalidate; FSV.Invalidate; FHue.Invalidate;
  ActualizarSel;
end;

procedure TDlgColor.AplicarRGB;
var
  c: TColor;
  vr: TColorRef;
  h, s, v: Integer;
begin
  if FUpdating then Exit;
  c := TColor(FR.Value or (FG.Value shl 8) or (FB.Value shl 16));
  FColor := c;
  vr := ColorToRGB(c);
  FUpdating := True;
  try
    h := FH.Value; s := FS.Value; v := FV.Value;
    RGBaHSV(GetRValue(vr), GetGValue(vr), GetBValue(vr), h, s, v);
    FH.Value := h; FS.Value := s; FV.Value := v;
    FHex.Text := ColorHex(c);
  finally
    FUpdating := False;
  end;
  FPreview.Invalidate; FSV.Invalidate; FHue.Invalidate;
  ActualizarSel;
end;

procedure TDlgColor.PreviewPaint(Sender: TObject);
begin
  FPreview.Canvas.Brush.Style := bsSolid;
  FPreview.Canvas.Brush.Color := TColor(ColorToRGB(FOldColor));
  FPreview.Canvas.FillRect(Rect(0, 0, 84, FPreview.Height));
  FPreview.Canvas.Brush.Color := ColorEfectivo;
  FPreview.Canvas.FillRect(Rect(96, 0, 180, FPreview.Height));
  FPreview.Canvas.Brush.Style := bsClear;
  FPreview.Canvas.Pen.Color := TemaActual.Borde;
  FPreview.Canvas.Rectangle(0, 0, 84, FPreview.Height);
  FPreview.Canvas.Rectangle(96, 0, 180, FPreview.Height);
  FPreview.Canvas.Brush.Style := bsSolid;
end;

procedure TDlgColor.SVPaint(Sender: TObject);
var
  x, y, w, h, s, v, px, py: Integer;
begin
  w := FSV.Width; h := FSV.Height;
  for y := 0 to h div 4 do
    for x := 0 to w div 4 do
    begin
      s := (x * 4) * 100 div w;
      v := 100 - (y * 4) * 100 div h;
      FSV.Canvas.Brush.Color := HSVaColor(FH.Value, s, v);
      FSV.Canvas.FillRect(Rect(x * 4, y * 4, x * 4 + 4, y * 4 + 4));
    end;
  FSV.Canvas.Brush.Style := bsClear;
  FSV.Canvas.Pen.Color := TemaActual.Borde;
  FSV.Canvas.Rectangle(0, 0, w, h);
  px := FS.Value * (w - 1) div 100;
  py := (100 - FV.Value) * (h - 1) div 100;
  FSV.Canvas.Pen.Width := 2;
  FSV.Canvas.Pen.Color := clWhite;
  FSV.Canvas.Ellipse(px - 4, py - 4, px + 5, py + 5);
  FSV.Canvas.Pen.Color := clBlack;
  FSV.Canvas.Ellipse(px - 5, py - 5, px + 4, py + 4);
  FSV.Canvas.Pen.Width := 1;
  FSV.Canvas.Brush.Style := bsSolid;
end;

procedure TDlgColor.HuePaint(Sender: TObject);
var
  x, w: Integer;
begin
  w := FHue.Width;
  for x := 0 to w - 1 do
  begin
    FHue.Canvas.Brush.Color := HSVaColor(x * 359 div Max(1, w - 1), 100, 100);
    FHue.Canvas.FillRect(Rect(x, 0, x + 1, FHue.Height));
  end;
  FHue.Canvas.Brush.Style := bsClear;
  FHue.Canvas.Pen.Color := TemaActual.Borde;
  FHue.Canvas.Rectangle(0, 0, w, FHue.Height);
  x := FH.Value * (w - 1) div 359;
  FHue.Canvas.Pen.Width := 2;
  FHue.Canvas.Pen.Color := clWhite;
  FHue.Canvas.MoveTo(x, 0);
  FHue.Canvas.LineTo(x, FHue.Height);
  FHue.Canvas.Pen.Width := 1;
  FHue.Canvas.Brush.Style := bsSolid;
end;

procedure TDlgColor.MemPaint(Sender: TObject);
var
  sl: TStringList;
  i, col, row: Integer;
  c: TColor;
begin
  sl := ListaRecientes;
  for i := 0 to sl.Count - 1 do
  begin
    col := i mod MEMCOLS;
    row := i div MEMCOLS;
    if row >= 3 then Break;
    if not HexAColor(sl[i], c) then Continue;
    FMem.Canvas.Brush.Style := bsSolid;
    FMem.Canvas.Brush.Color := c;
    FMem.Canvas.FillRect(Rect(col * (MEMSW + MEMGAP), row * (MEMSW + MEMGAP),
      col * (MEMSW + MEMGAP) + MEMSW, row * (MEMSW + MEMGAP) + MEMSW));
    FMem.Canvas.Brush.Style := bsClear;
    if i = FMemSel then
      FMem.Canvas.Pen.Color := clWhite
    else
      FMem.Canvas.Pen.Color := TemaActual.Borde;
    FMem.Canvas.Rectangle(col * (MEMSW + MEMGAP), row * (MEMSW + MEMGAP),
      col * (MEMSW + MEMGAP) + MEMSW + 1, row * (MEMSW + MEMGAP) + MEMSW + 1);
    FMem.Canvas.Brush.Style := bsSolid;
  end;
end;

procedure TDlgColor.SVMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    SVMouseMove(Sender, Shift + [ssLeft], X, Y);
end;

procedure TDlgColor.SVMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if not (ssLeft in Shift) then Exit;
  FUpdating := True;
  try
    FS.Value := EnsureRange(X * 100 div Max(1, FSV.Width - 1), 0, 100);
    FV.Value := 100 - EnsureRange(Y * 100 div Max(1, FSV.Height - 1), 0, 100);
  finally
    FUpdating := False;
  end;
  AplicarHSV;
end;

procedure TDlgColor.HueMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    HueMouseMove(Sender, Shift + [ssLeft], X, Y);
end;

procedure TDlgColor.HueMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if not (ssLeft in Shift) then Exit;
  FUpdating := True;
  try
    FH.Value := EnsureRange(X * 359 div Max(1, FHue.Width - 1), 0, 359);
  finally
    FUpdating := False;
  end;
  AplicarHSV;
end;

procedure TDlgColor.MemMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
  c: TColor;
  sl: TStringList;
begin
  if Button <> mbLeft then Exit;
  sl := ListaRecientes;
  i := (Y div (MEMSW + MEMGAP)) * MEMCOLS + (X div (MEMSW + MEMGAP));
  if (i >= 0) and (i < sl.Count) and HexAColor(sl[i], c) then
  begin
    FMemSel := i;
    FMem.Invalidate;
    SetColor(c);
  end;
end;

procedure TDlgColor.Mostrar(Sender: TObject);
begin
  FPreview.Invalidate;
  FSV.Invalidate;
  FHue.Invalidate;
  FMem.Invalidate;
end;

procedure TDlgColor.Aceptar(Sender: TObject);
begin
  { el alfa se aplica de verdad: se compone sobre el fondo del control }
  FColor := ColorEfectivo;
  AgregarReciente(ColorHex(FColor));
  ModalResult := mrOk;
end;

procedure TDlgColor.Sistema(Sender: TObject);
var
  d: TColorDialog;
begin
  d := TColorDialog.Create(Self);
  try
    d.Color := FColor;
    if d.Execute then
    begin
      SetColor(d.Color);
      AgregarReciente(ColorHex(d.Color));
    end;
  finally
    d.Free;
  end;
end;

procedure TDlgColor.ActualizarSel;
var
  nm: string;
  c: TColor;
begin
  if FLblSel = nil then Exit;
  c := ColorEfectivo;
  nm := NombreColor(c);
  if nm = ColorHex(c) then
    FLblSel.Caption := 'Sel: ' + ColorHex(c)
  else
    FLblSel.Caption := 'Sel: ' + ColorHex(c) + '  (' + nm + ')';
end;

procedure TDlgColor.AlfaCambio(Sender: TObject);
begin
  if FUpdating then Exit;
  FUpdating := True;
  try
    if FAlfaBar <> nil then FAlfaBar.Position := FAlfa.Value;
  finally
    FUpdating := False;
  end;
  if FPreview <> nil then FPreview.Invalidate;
  ActualizarSel;
end;

procedure TDlgColor.AlfaBarCambio(Sender: TObject);
begin
  if FUpdating then Exit;
  FUpdating := True;
  try
    FAlfa.Value := FAlfaBar.Position;
  finally
    FUpdating := False;
  end;
  if FPreview <> nil then FPreview.Invalidate;
  ActualizarSel;
end;

procedure TDlgColor.GuardarMemoria(Sender: TObject);
begin
  AgregarReciente(ColorHex(FColor));
  FMemSel := 0;
  if FMem <> nil then FMem.Invalidate;
end;

procedure TDlgColor.QuitarMemoria(Sender: TObject);
var
  sl: TStringList;
begin
  sl := ListaRecientes;
  if (FMemSel >= 0) and (FMemSel < sl.Count) then
  begin
    sl.Delete(FMemSel);
    FMemSel := -1;
    if FMem <> nil then FMem.Invalidate;
  end;
end;

procedure TDlgColor.CuentaGotas(Sender: TObject);
var
  c: TColor;
begin
  c := FColor;
  if CapturarColor(c, 1) then
    SetColor(c);
end;

procedure TDlgColor.Lupa(Sender: TObject);
var
  c: TColor;
begin
  c := FColor;
  if CapturarColor(c, 4) then
    SetColor(c);
end;

function TDlgColor.ColorEfectivo: TColor;
begin
  if FAlfa <> nil then
    Result := MezclarColor(FColor, clBtnFace, FAlfa.Value)
  else
    Result := FColor;
end;

function DialogoColor(var Color: TColor): Boolean;
var
  f: TDlgColor;
begin
  Result := False;
  f := TDlgColor.CreateNew(nil);
  try
    f.FOldColor := Color;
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
  FFilter.ParentColor := False;
  FFilter.Color := TemaActual.Editor;
  FFilter.Font.Color := TemaActual.Texto;
  FFilter.TextHint := 'Filtrar propiedades...';
  FFilter.OnChange := FilterChange;
  FFilter.OnKeyDown := FilterKeyDown;

  FClear := TSpeedButton.Create(Self);
  FClear.Parent := Self;
  FClear.Caption := 'x';
  FClear.Flat := True;
  FClear.Hint := 'Borrar filtro';
  FClear.ShowHint := True;
  FClear.OnClick := ClearFilter;

  FScroll := TScrollBar.Create(Self);
  FScroll.Parent := Self;
  FScroll.Kind := sbVertical;
  FScroll.Visible := False;
  FScroll.OnChange := ScrollChange;

  FEdit := TEdit.Create(Self);
  FEdit.Parent := Self;
  FEdit.AutoSize := False;
  FEdit.ParentColor := False;
  FEdit.Color := TemaActual.Editor;
  FEdit.Font.Color := TemaActual.Texto;
  FEdit.Visible := False;
  FEdit.OnKeyDown := EditKeyDown;
  FEdit.OnExit := EditExit;

  FSpin := TSpinEdit.Create(Self);
  FSpin.Parent := Self;
  FSpin.ParentColor := False;
  FSpin.Color := TemaActual.Editor;
  FSpin.Font.Color := TemaActual.Texto;
  FSpin.Visible := False;
  FSpin.MinValue := -1000000;
  FSpin.MaxValue := 1000000;
  FSpin.OnKeyDown := SpinKeyDown;
  FSpin.OnExit := SpinExit;

  FCombo := TComboBox.Create(Self);
  FCombo.Parent := Self;
  FCombo.Style := csOwnerDrawFixed;
  FCombo.ParentColor := False;
  FCombo.Color := TemaActual.Editor;
  FCombo.Font.Color := TemaActual.Texto;
  FCombo.Visible := False;
  FCombo.OnSelect := ComboSelect;
  FCombo.OnExit := ComboExit;
  FCombo.OnKeyDown := ComboKeyDown;
  FCombo.OnDrawItem := ComboDrawItem;
  AplicarTema;
end;

procedure TInspector.AplicarTema;
begin
  if FFilter <> nil then
  begin
    FFilter.Color := TemaActual.Editor;
    FFilter.Font.Color := TemaActual.Texto;
  end;
  if FClear <> nil then
    FClear.Font.Color := TemaActual.Texto;
  if FEdit <> nil then
  begin
    FEdit.Color := TemaActual.Editor;
    FEdit.Font.Color := TemaActual.Texto;
  end;
  if FSpin <> nil then
  begin
    FSpin.Color := TemaActual.Editor;
    FSpin.Font.Color := TemaActual.Texto;
  end;
  if FCombo <> nil then
  begin
    FCombo.Color := TemaActual.Editor;
    FCombo.Font.Color := TemaActual.Texto;
  end;
end;

procedure TInspector.ComboDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
begin
  if (FCombo = nil) or (Index < 0) or (Index >= FCombo.Items.Count) then Exit;
  FCombo.Canvas.Brush.Style := bsSolid;
  if odSelected in State then
    FCombo.Canvas.Brush.Color := TemaActual.Seleccion
  else
    FCombo.Canvas.Brush.Color := TemaActual.Editor;
  FCombo.Canvas.FillRect(ARect);
  FCombo.Canvas.Font.Assign(FCombo.Font);
  FCombo.Canvas.Font.Color := TemaActual.Texto;
  FCombo.Canvas.Brush.Style := bsClear;
  FCombo.Canvas.TextOut(ARect.Left + 2,
    ARect.Top + (ARect.Bottom - ARect.Top - FCombo.Canvas.TextHeight('Ag')) div 2,
    FCombo.Items[Index]);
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
  it, top, sig: TInspectorItem;
  pila: TList;
begin
  for i := 0 to FItems.Count - 1 do
  begin
    it := TInspectorItem(FItems[i]);
    it.Padre := nil;
    if i + 1 < FItems.Count then
    begin
      sig := TInspectorItem(FItems[i + 1]);
      if it.EsGrupo then
        it.TieneHijos := not (sig.EsGrupo and (sig.Nivel <= it.Nivel))
      else
        it.TieneHijos := sig.Nivel > it.Nivel;
    end
    else
      it.TieneHijos := False;
  end;

  { encadenar cada elemento con su contenedor real (grupo o propiedad) }
  pila := TList.Create;
  try
    for i := 0 to FItems.Count - 1 do
    begin
      it := TInspectorItem(FItems[i]);
      while pila.Count > 0 do
      begin
        top := TInspectorItem(pila[pila.Count - 1]);
        if top.EsGrupo then
        begin
          if (it.EsGrupo and (it.Nivel <= top.Nivel)) or
             ((not it.EsGrupo) and (it.Nivel < top.Nivel)) then
            pila.Delete(pila.Count - 1)
          else
            Break;
        end
        else
        begin
          if it.Nivel <= top.Nivel then
            pila.Delete(pila.Count - 1)
          else
            Break;
        end;
      end;
      if pila.Count > 0 then it.Padre := TInspectorItem(pila[pila.Count - 1]);
      if it.TieneHijos then pila.Add(it);
    end;
  finally
    pila.Free;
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

procedure TInspector.ClearFilter(Sender: TObject);
begin
  FFilter.Text := '';
  if FFilter.CanFocus then FFilter.SetFocus;
end;

procedure TInspector.ScrollChange(Sender: TObject);
begin
  if FHiding then Exit;
  if FScrollTop <> FScroll.Position then
  begin
    FScrollTop := FScroll.Position;
    Recalcular;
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
  i, y, total, listH: Integer;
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
      anc := it.Padre;
      while anc <> nil do
      begin
        if not anc.Expandido then
        begin
          coinc := False;
          Break;
        end;
        anc := anc.Padre;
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
        anc := it.Padre;
        while anc <> nil do
        begin
          anc.Visible := True;
          anc := anc.Padre;
        end;
      end;
    end;
  end;

  { contar propiedades por grupo: total y visibles con el filtro actual }
  for i := 0 to FItems.Count - 1 do
  begin
    it := TInspectorItem(FItems[i]);
    it.TotalHijos := 0;
    it.VisiblesHijos := 0;
  end;
  for i := 0 to FItems.Count - 1 do
  begin
    it := TInspectorItem(FItems[i]);
    if it.EsGrupo then Continue;
    anc := it.Padre;
    if anc <> nil then
    begin
      Inc(anc.TotalHijos);
      if it.Visible then Inc(anc.VisiblesHijos);
    end;
  end;

  { alto total visible y ajuste del scroll antes de pintar }
  total := 0;
  for i := 0 to FItems.Count - 1 do
    if TInspectorItem(FItems[i]).Visible then
      Inc(total, AltoFila(TInspectorItem(FItems[i])));

  FScrollMax := total - listH;
  if FScrollMax < 0 then FScrollMax := 0;
  if FScrollTop > FScrollMax then FScrollTop := FScrollMax;
  if FScrollTop < 0 then FScrollTop := 0;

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
  if (FFilter.Left <> 5) or (FFilter.Top <> 4) or (FFilter.Width <> Width - 34) or
     (FFilter.Height <> ALTO_TOOLBAR - 8) then
    FFilter.SetBounds(5, 4, Width - 34, ALTO_TOOLBAR - 8);
  if (FClear.Left <> Width - 29) or (FClear.Top <> 4) or
     (FClear.Width <> 24) or (FClear.Height <> ALTO_TOOLBAR - 8) then
    FClear.SetBounds(Width - 29, 4, 24, ALTO_TOOLBAR - 8);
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
  s, orig: string;
  habia: Boolean;
begin
  if (not FMostrando) or (FEditItem = nil) then Exit;
  it := FEditItem;
  habia := False;
  if FEdit.Visible then
  begin
    s := FEdit.Text;
    habia := True;
    orig := it.Valor;
    orig := StringReplace(orig, #13#10, ' ', [rfReplaceAll]);
    orig := StringReplace(orig, #10, ' ', [rfReplaceAll]);
    orig := StringReplace(orig, #13, ' ', [rfReplaceAll]);
    if s = orig then habia := False;
  end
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
  if Item.Editor = ieColor then
    FCombo.Style := csDropDown
  else
    FCombo.Style := csOwnerDrawFixed;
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
      MostrarCombo(Item);
    ieStrings:
      MostrarEdit(Item);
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
  x, tx, ty: Integer;
  sTot, sVis: string;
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
  ty := Item.Y + (Item.Alto - Canvas.TextHeight('Ag')) div 2;
  Canvas.TextOut(x + 18, ty, Item.Nombre);

  { contadores: visibles (acento) y total (suave) a la derecha del grupo }
  if Item.TotalHijos > 0 then
  begin
    Canvas.Font.Style := [];
    sTot := IntToStr(Item.TotalHijos);
    sVis := IntToStr(Item.VisiblesHijos);
    tx := AnchoUtil - 8 - Canvas.TextWidth(sTot);
    Canvas.Font.Color := TemaActual.TextoSuave;
    Canvas.TextOut(tx, ty, sTot);
    tx := tx - 12 - Canvas.TextWidth(sVis);
    Canvas.Font.Color := TemaActual.Acento;
    Canvas.TextOut(tx, ty, sVis);
  end;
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
  else
    Canvas.TextOut(tx, ty, s);
  end;

  if Item.Editor in [ieEnum, ieEvento] then
    DibujarFlecha(rv.Right - 15, Item.Y + 8);

  if Item.ConBoton then
  begin
    if Item.Editor = ieColor then
    begin
      v := ColorToRGB(Item.ColorVal);
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := TColor(v);
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(Rect(rv.Right - 40, Item.Y + 3, rv.Right - 5, Item.Y + Item.Alto - 3));
      if Item.ColorVal = clNone then
      begin
        Canvas.Pen.Color := clRed;
        Canvas.MoveTo(rv.Right - 39, Item.Y + Item.Alto - 4);
        Canvas.LineTo(rv.Right - 6, Item.Y + 4);
      end;
      Canvas.Brush.Style := bsSolid;
    end
    else
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(Rect(rv.Right - 40, Item.Y + 3, rv.Right - 5, Item.Y + Item.Alto - 3));
      DibujarPuntos(rv.Right - 33, Item.Y + 7);
    end;
  end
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

  if it.ConBoton and (X >= AnchoUtil - 44) and (X <= AnchoUtil - 6) then
  begin
    if it.Editor = ieEvento then
    begin
      if Assigned(FOnCrearEvento) then FOnCrearEvento(it);
    end
    else if (it.Editor = ieFuente) or (it.Editor = ieObjeto) or
            (it.Editor = ieStrings) or (it.Editor = ieColor) then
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
  else if (it.Editor = ieStrings) and Assigned(FOnAccion) then
    FOnAccion(it)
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
  Recalcular;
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

procedure TInspector.ComboKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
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

finalization
  FRecientes.Free;

end.
