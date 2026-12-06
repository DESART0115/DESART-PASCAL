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

unit UWidgets;
{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Forms, Graphics, Controls, LCLType, LCLIntf, StdCtrls, ExtCtrls, Menus, Math, Buttons, ComCtrls, Spin, Grids, CheckLst, ColorBox, MaskEdit, ValEdit, DateTimePicker, UTema;

type
  TBotonTema = class(TCustomControl)
  private
    FHover: Boolean;
    FPulsado: Boolean;
    FDestacado: Boolean;
  protected
    procedure Paint; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    property Destacado: Boolean read FDestacado write FDestacado;
  end;

  TPestanas = class(TCustomControl)
  private
    FPaginas: TStringList;
    FIndice: Integer;
    FOnCambio: TNotifyEvent;
    procedure SetIndice(const Value: Integer);
    function AnchoTab(Index: Integer): Integer;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property Paginas: TStringList read FPaginas;
    property Indice: Integer read FIndice write SetIndice;
    property OnCambio: TNotifyEvent read FOnCambio write FOnCambio;
  end;

  { Lista desplegable: ventana sin borde, se cierra al perder el foco }
  TListaDesplegable = class;
  TIndiceEvent = procedure(Index: Integer) of object;

  TListaCuerpo = class(TCustomControl)
  private
    FDueno: TListaDesplegable;
    FHover: Integer;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TListaDesplegable = class(TForm)
  private
    FItems: TStringList;
    FSel: Integer;
    FOnElegir: TIndiceEvent;
    FCuerpo: TListaCuerpo;
    FDueno: TCustomForm;
    procedure Elegir(Index: Integer);
    procedure AlTecla(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AlDesactivar(Sender: TObject);
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
    destructor Destroy; override;
    procedure MostrarEn(Dueno: TCustomForm; const AItems: TStrings; Sel: Integer;
      X, Y, Ancho: Integer);
    property Items: TStringList read FItems;
    property Sel: Integer read FSel write FSel;
    property OnElegir: TIndiceEvent read FOnElegir write FOnElegir;
  end;

  { Boton con desplegable propio (no usa TComboBox: hay que poder tematizarlo) }
  TDesplegable = class(TCustomControl)
  private
    FItems: TStringList;
    FItemIndex: Integer;
    FOnCambio: TNotifyEvent;
    FHover: Boolean;
    FMuestra: TColor;
    FConMuestra: Boolean;
    FLista: TListaDesplegable;
    procedure AlElegir(Index: Integer);
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Abrir;
    property Items: TStringList read FItems;
    property ItemIndex: Integer read FItemIndex write FItemIndex;
    property OnCambio: TNotifyEvent read FOnCambio write FOnCambio;
    property Muestra: TColor read FMuestra write FMuestra;
    property ConMuestra: Boolean read FConMuestra write FConMuestra;
  end;

  { Barra de estado con paneles }
  TPanelEstado = record
    Texto: string;
    Ancho: Integer;
  end;

  TBarraEstado = class(TCustomControl)
  private
    FPaneles: array[0..11] of TPanelEstado;
    FCount: Integer;
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Limpiar;
    procedure Agregar(Ancho: Integer; const Texto: string);
    procedure Poner(Index: Integer; const Texto: string);
  end;

  TDesComp = record
    Tipo, Nombre, Caption, Texto: string;
    R: TRect; { coords dentro del area cliente del form }
    Marcado: Boolean;
    Items: string; { items separados por | }
    Visible: Boolean;
    Enabled: Boolean;
    Hint: string;
    TabOrder: Integer;
    Locked: Boolean;
    Color: TColor;
    { propiedades extra (OI) }
    AutoSizeC: Boolean;
    WordWrapC: Boolean;
    ReadOnlyC: Boolean;
    TransparentC: Boolean;
    DefaultC: Boolean;
    CancelC: Boolean;
    Alignment: string;
    TextHint: string;
    MaxLength: Integer;
    ModalResult: Integer;
    ActionName: string;
    Control: TControl; { control LCL real (runtime) }
  end;

  { Hoja del disenador }
  THojaDiseno = class(TCustomControl)
  private
    FTitulo: string;
    FPista: string;
    FFormRect: TRect;
    FDrag: Boolean;
    FResize: Integer;
    FDragOff: TPoint;
    FCentrado: Boolean;
    FAnchorX, FAnchorY: Integer;
    FOnRectChange: TNotifyEvent;
    FComps: array of TDesComp;
    FCompCount: Integer;
    FSelComp: Integer; { -1 = form, -2 = ninguno }
    FSelMarks: array of Boolean;
    FSelCount: Integer;
    FRubber: Boolean;
    FRubberAdd: Boolean;
    FRubberStart, FRubberEnd: TPoint;
    FLadoNoVisual: Integer;
    FCompNuevo: string;
    FCompDrag: Boolean;
    FCompResize: Integer;
    FCompDragOff: TPoint;
    FGuiaV: array[0..2] of Integer;
    FGuiaVKind: array[0..2] of Integer;
    FGuiaVCount: Integer;
    FGuiaH: array[0..2] of Integer;
    FGuiaHKind: array[0..2] of Integer;
    FGuiaHCount: Integer;
    FOnSelChange: TNotifyEvent;
    FZoom: Double;
    FScrollX, FScrollY: Integer;
    FHScroll, FVScroll: TScrollBar;
    FPanning: Boolean;
    FPanStart, FPanScroll: TPoint;
    FFormPanel: TPanel;
    procedure SetZoom(const Value: Double);
    procedure DoScroll(Sender: TObject);
    procedure ActualizarScrollbars(const fr: TRect; scale: Double);
    function FormRectPantalla(out fr: TRect; out scale: Double): Boolean;
    function CompAt(const P: TPoint; const fr: TRect; scale: Double): Integer;
    function RectComp(ci: Integer; const fr: TRect; scale: Double): TRect;
    procedure CalcularGuias(var nr: TRect; Ignorar: Integer);
    function EsNoVisual(ci: Integer): Boolean;
    function GetComp(Index: Integer): TDesComp;
    procedure SetComp(Index: Integer; const V: TDesComp);
    procedure SetFormRect(const Value: TRect);
    procedure AjustarAnclajes(oldW, oldH, newW, newH: Integer);
    procedure AsegurarMarcas;
    procedure LimpiarMarcas;
    procedure Marcar(Index: Integer; Activo: Boolean);
    function EstaMarcado(Index: Integer): Boolean;
    procedure SetSelComp(Value: Integer);
    procedure SeleccionarRect(const R: TRect; Agregar: Boolean);
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    function AgregarComponente(const Tipo, Nombre, Caption: string; const R: TRect): Integer;
    procedure EliminarComponente(Index: Integer);
    procedure EliminarSeleccionado;
    procedure TraerAlFrente;
    procedure EnviarAlFondo;
    function DuplicarSeleccionado: Integer;
    procedure SincronizarControl(Index: Integer);
    procedure SincronizarTodos;
    procedure SeleccionarTodos;
    function SelCount: Integer;
    function SelIndex(N: Integer): Integer;
    function EstaSeleccionado(Index: Integer): Boolean;
    function LadoNoVisualStr: string;
    procedure SetLadoNoVisualStr(const S: string);
    property LadoNoVisual: Integer read FLadoNoVisual write FLadoNoVisual;
    property Titulo: string read FTitulo write FTitulo;
    property Pista: string read FPista write FPista;
    property FormRect: TRect read FFormRect write SetFormRect;
    property Centrado: Boolean read FCentrado write FCentrado;
    property OnRectChange: TNotifyEvent read FOnRectChange write FOnRectChange;
    property SelComp: Integer read FSelComp write SetSelComp;
    property CompNuevo: string read FCompNuevo write FCompNuevo;
    property CompCount: Integer read FCompCount;
    property Comps[Index: Integer]: TDesComp read GetComp write SetComp;
    property OnSelChange: TNotifyEvent read FOnSelChange write FOnSelChange;
    property Zoom: Double read FZoom write SetZoom;
  end;

implementation

function Recortar(C: TCanvas; const S: string; Ancho: Integer): string;
begin
  Result := S;
  if C.TextWidth(Result) <= Ancho then Exit;
  while (Length(Result) > 1) and (C.TextWidth(Result + '...') > Ancho) do
    Delete(Result, Length(Result), 1);
  Result := Result + '...';
end;

function ColorContraste(C: TColor): TColor;
var
  v: TColorRef;
begin
  v := ColorToRGB(C);
  if (GetRValue(v) * 299 + GetGValue(v) * 587 + GetBValue(v) * 114) div 1000 > 140 then
    Result := clBlack
  else
    Result := clWhite;
end;

procedure TextoMultilinea(C: TCanvas; const R: TRect; const S: string;
  CentrarH, CentrarV: Boolean);
var
  sl: TStringList;
  i, x, y, lh: Integer;
  linea: string;
begin
  sl := TStringList.Create;
  try
    sl.Text := AdjustLineBreaks(S);
    if sl.Count = 0 then Exit;
    lh := C.TextHeight('Ag');
    if CentrarV then
      y := R.Top + ((R.Bottom - R.Top) - sl.Count * lh) div 2
    else
      y := R.Top;
    for i := 0 to sl.Count - 1 do
    begin
      linea := sl[i];
      if CentrarH then
        x := R.Left + ((R.Right - R.Left) - C.TextWidth(linea)) div 2
      else
        x := R.Left;
      C.TextOut(x, y, linea);
      Inc(y, lh);
    end;
  finally
    sl.Free;
  end;
end;

{ ---------------- TBotonTema ---------------- }

constructor TBotonTema.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Cursor := crHandPoint;
  Width := 90;
  Height := 28;
end;

procedure TBotonTema.Paint;
var
  r: TRect;
begin
  r := ClientRect;
  Canvas.Brush.Style := bsSolid;
  if FPulsado then
    Canvas.Brush.Color := TemaActual.Acento
  else if FDestacado then
    Canvas.Brush.Color := TemaActual.Seleccion
  else if FHover then
    Canvas.Brush.Color := TemaActual.PanelAlt
  else
    Canvas.Brush.Color := TemaActual.Fondo;
  Canvas.FillRect(r);
  Canvas.Brush.Style := bsClear;
  if FDestacado then
    Canvas.Pen.Color := TemaActual.Acento
  else
    Canvas.Pen.Color := TemaActual.Borde;
  Canvas.Rectangle(r);
  Canvas.Font.Color := TemaActual.Texto;
  if FDestacado then Canvas.Font.Style := [fsBold] else Canvas.Font.Style := [];
  Canvas.TextOut((Width - Canvas.TextWidth(Caption)) div 2,
                 (Height - Canvas.TextHeight(Caption)) div 2, Caption);
end;

procedure TBotonTema.MouseEnter;
begin
  FHover := True;
  Invalidate;
  inherited MouseEnter;
end;

procedure TBotonTema.MouseLeave;
begin
  FHover := False;
  FPulsado := False;
  Invalidate;
  inherited MouseLeave;
end;

procedure TBotonTema.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FPulsado := True;
    Invalidate;
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TBotonTema.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FPulsado := False;
    Invalidate;
  end;
  inherited MouseUp(Button, Shift, X, Y);
end;

{ ---------------- TPestanas ---------------- }

constructor TPestanas.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  FPaginas := TStringList.Create;
  FIndice := 0;
  Height := 30;
end;

destructor TPestanas.Destroy;
begin
  FPaginas.Free;
  inherited Destroy;
end;

function TPestanas.AnchoTab(Index: Integer): Integer;
begin
  Result := Canvas.TextWidth(FPaginas[Index]) + 26;
end;

procedure TPestanas.SetIndice(const Value: Integer);
begin
  if (Value < 0) or (Value >= FPaginas.Count) then Exit;
  if Value = FIndice then Exit;
  FIndice := Value;
  Invalidate;
  if Assigned(FOnCambio) then FOnCambio(Self);
end;

procedure TPestanas.Paint;
var
  i, x, w: Integer;
  r: TRect;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.FillRect(ClientRect);
  x := 0;
  for i := 0 to FPaginas.Count - 1 do
  begin
    w := AnchoTab(i);
    r := Rect(x, 0, x + w, Height);
    if i = FIndice then
      Canvas.Brush.Color := TemaActual.Fondo
    else
      Canvas.Brush.Color := TemaActual.PanelAlt;
    Canvas.FillRect(r);
    Canvas.Pen.Color := TemaActual.Borde;
    Canvas.MoveTo(x + w - 1, 5);
    Canvas.LineTo(x + w - 1, Height - 1);
    if i = FIndice then
    begin
      Canvas.Brush.Color := TemaActual.Acento;
      Canvas.FillRect(Rect(x + 1, Height - 3, x + w - 1, Height));
    end;
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color := TemaActual.Texto;
    Canvas.TextOut(x + 13, (Height - Canvas.TextHeight(FPaginas[i])) div 2, FPaginas[i]);
    Canvas.Brush.Style := bsSolid;
    Inc(x, w);
  end;
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.MoveTo(0, Height - 1);
  Canvas.LineTo(Width, Height - 1);
end;

procedure TPestanas.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  i, px: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  px := 0;
  for i := 0 to FPaginas.Count - 1 do
  begin
    if (X >= px) and (X < px + AnchoTab(i)) then
    begin
      SetIndice(i);
      Exit;
    end;
    Inc(px, AnchoTab(i));
  end;
end;

{ ---------------- TListaCuerpo ---------------- }

const
  ALTO_ITEM = 26;

constructor TListaCuerpo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  FHover := -1;
end;

procedure TListaCuerpo.Paint;
var
  i: Integer;
  r: TRect;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.FillRect(ClientRect);
  for i := 0 to FDueno.Items.Count - 1 do
  begin
    r := Rect(1, 1 + i * ALTO_ITEM, Width - 1, 1 + (i + 1) * ALTO_ITEM);
    if (i = FDueno.Sel) or (i = FHover) then
    begin
      Canvas.Brush.Color := TemaActual.Seleccion;
      Canvas.FillRect(r);
    end;
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color := TemaActual.Texto;
    Canvas.TextOut(12, r.Top + (ALTO_ITEM - Canvas.TextHeight('Ag')) div 2,
      Recortar(Canvas, FDueno.Items[i], Width - 24));
    Canvas.Brush.Style := bsSolid;
  end;
end;

procedure TListaCuerpo.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  i := (Y - 1) div ALTO_ITEM;
  if (i >= 0) and (i < FDueno.Items.Count) then
    FDueno.Elegir(i);
end;

procedure TListaCuerpo.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  i := (Y - 1) div ALTO_ITEM;
  if i <> FHover then
  begin
    FHover := i;
    Invalidate;
  end;
end;

{ ---------------- TListaDesplegable ---------------- }

constructor TListaDesplegable.CreateNew(AOwner: TComponent; Num: Integer);
begin
  inherited CreateNew(AOwner, Num);
  BorderStyle := bsNone;
  FormStyle := fsStayOnTop;
  KeyPreview := True;
  Color := TemaActual.Borde;
  DoubleBuffered := True;
  OnKeyDown := AlTecla;
  OnDeactivate := AlDesactivar;
  FItems := TStringList.Create;
  FSel := -1;
  FCuerpo := TListaCuerpo.Create(Self);
  FCuerpo.FDueno := Self;
  FCuerpo.Parent := Self;
  FCuerpo.SetBounds(1, 1, 100, 100);
end;

destructor TListaDesplegable.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

procedure TListaDesplegable.MostrarEn(Dueno: TCustomForm; const AItems: TStrings;
  Sel: Integer; X, Y, Ancho: Integer);
var
  alto: Integer;
begin
  FDueno := Dueno;
  FItems.Assign(AItems);
  FSel := Sel;
  alto := FItems.Count * ALTO_ITEM + 2;
  if Y + alto > Screen.Height - 8 then
    Y := Screen.Height - alto - 8;
  if X + Ancho > Screen.Width - 8 then
    X := Screen.Width - Ancho - 8;
  SetBounds(X, Y, Ancho, alto);
  FCuerpo.SetBounds(1, 1, Ancho - 2, alto - 2);
  FCuerpo.Invalidate;
  Show;
  SetFocus;
end;

procedure TListaDesplegable.Elegir(Index: Integer);
begin
  FSel := Index;
  Hide;
  if Assigned(FOnElegir) then FOnElegir(Index);
  if Assigned(FDueno) then FDueno.SetFocus;
end;

procedure TListaDesplegable.AlDesactivar(Sender: TObject);
begin
  Hide;
end;

procedure TListaDesplegable.AlTecla(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_ESCAPE:
      begin
        Hide;
        if Assigned(FDueno) then FDueno.SetFocus;
      end;
    VK_DOWN:
      begin
        if FSel < FItems.Count - 1 then Inc(FSel);
        FCuerpo.Invalidate;
      end;
    VK_UP:
      begin
        if FSel > 0 then Dec(FSel);
        FCuerpo.Invalidate;
      end;
    VK_RETURN:
      if (FSel >= 0) and (FSel < FItems.Count) then Elegir(FSel);
  end;
end;

{ ---------------- TDesplegable ---------------- }

constructor TDesplegable.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Cursor := crHandPoint;
  FItems := TStringList.Create;
  FItemIndex := -1;
  FConMuestra := False;
  Width := 140;
  Height := 26;
end;

destructor TDesplegable.Destroy;
begin
  FItems.Free;
  if Assigned(FLista) then FLista.Free;
  inherited Destroy;
end;

procedure TDesplegable.Paint;
var
  r: TRect;
  s: string;
  x, ty: Integer;
  pts: array[0..2] of TPoint;
begin
  r := ClientRect;
  Canvas.Brush.Style := bsSolid;
  if FHover then
    Canvas.Brush.Color := TemaActual.Seleccion
  else
    Canvas.Brush.Color := TemaActual.PanelAlt;
  Canvas.FillRect(r);
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.Rectangle(r);

  x := 8;
  if FConMuestra then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := FMuestra;
    Canvas.FillRect(Rect(x, (Height - 12) div 2, x + 12, (Height - 12) div 2 + 12));
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Color := TemaActual.Borde;
    Canvas.Rectangle(Rect(x, (Height - 12) div 2, x + 12, (Height - 12) div 2 + 12));
    Inc(x, 18);
  end;

  if (FItemIndex >= 0) and (FItemIndex < FItems.Count) then
    s := FItems[FItemIndex]
  else
    s := Caption;
  Canvas.Font.Color := TemaActual.Texto;
  ty := (Height - Canvas.TextHeight('Ag')) div 2;
  Canvas.TextOut(x, ty, Recortar(Canvas, s, Width - x - 26));

  pts[0] := Point(Width - 16, Height div 2 - 2);
  pts[1] := Point(Width - 8, Height div 2 - 2);
  pts[2] := Point(Width - 12, Height div 2 + 3);
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.TextoSuave;
  Canvas.Polygon(pts);
end;

procedure TDesplegable.Abrir;
var
  p: TPoint;
  f: TCustomForm;
begin
  if FItems.Count = 0 then Exit;
  f := GetParentForm(Self);
  if not Assigned(FLista) then
  begin
    FLista := TListaDesplegable.CreateNew(Application);
    FLista.OnElegir := AlElegir;
  end;
  p := ClientToScreen(Point(0, Height));
  FLista.MostrarEn(f, FItems, FItemIndex, p.X, p.Y, Width);
end;

procedure TDesplegable.AlElegir(Index: Integer);
begin
  FItemIndex := Index;
  Invalidate;
  if Assigned(FOnCambio) then FOnCambio(Self);
end;

procedure TDesplegable.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then Abrir;
end;

procedure TDesplegable.MouseEnter;
begin
  FHover := True;
  Invalidate;
  inherited MouseEnter;
end;

procedure TDesplegable.MouseLeave;
begin
  FHover := False;
  Invalidate;
  inherited MouseLeave;
end;

{ ---------------- TBarraEstado ---------------- }

constructor TBarraEstado.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  FCount := 0;
  Height := 26;
end;

procedure TBarraEstado.Limpiar;
begin
  FCount := 0;
  Invalidate;
end;

procedure TBarraEstado.Agregar(Ancho: Integer; const Texto: string);
begin
  if FCount > High(FPaneles) then Exit;
  FPaneles[FCount].Ancho := Ancho;
  FPaneles[FCount].Texto := Texto;
  Inc(FCount);
  Invalidate;
end;

procedure TBarraEstado.Poner(Index: Integer; const Texto: string);
begin
  if (Index < 0) or (Index >= FCount) then Exit;
  if FPaneles[Index].Texto = Texto then Exit;
  FPaneles[Index].Texto := Texto;
  Invalidate;
end;

procedure TBarraEstado.Paint;
var
  i, x, w, fijo, flex, th: Integer;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.PanelAlt;
  Canvas.FillRect(ClientRect);
  Canvas.Pen.Color := TemaActual.Acento;
  Canvas.MoveTo(0, 0);
  Canvas.LineTo(Width, 0);
  Canvas.Pen.Color := TemaActual.Borde;
  Canvas.MoveTo(0, Height - 1);
  Canvas.LineTo(Width, Height - 1);

  fijo := 0;
  flex := -1;
  for i := 0 to FCount - 1 do
    if FPaneles[i].Ancho = 0 then flex := i
    else Inc(fijo, FPaneles[i].Ancho);

  th := (Height - Canvas.TextHeight('Ag')) div 2;
  x := 0;
  for i := 0 to FCount - 1 do
  begin
    if FPaneles[i].Ancho = 0 then
      w := Width - fijo
    else
      w := FPaneles[i].Ancho;
    if w < 1 then w := 1;

    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color := TemaActual.TextoSuave;
    Canvas.TextOut(x + 9, th, Recortar(Canvas, FPaneles[i].Texto, w - 16));

    Canvas.Pen.Color := TemaActual.Borde;
    if i < FCount - 1 then
    begin
      Canvas.MoveTo(x + w - 1, 1);
      Canvas.LineTo(x + w - 1, Height - 1);
    end;
    Inc(x, w);
  end;
end;

{ ---------------- THojaDiseno ---------------- }

constructor THojaDiseno.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  FTitulo := 'Formulario1';
  FPista := '';
  FFormRect := Rect(120, 80, 620, 430);
  FResize := 0;
  FCentrado := True;
  FCompCount := 0;
  FSelComp := -1;
  FSelCount := 0;
  FRubber := False;
  FRubberAdd := False;
  FRubberStart := Point(0, 0);
  FRubberEnd := Point(0, 0);
  FLadoNoVisual := 0;
  FCompNuevo := '';
  FCompDrag := False;
  FCompResize := 0;
  FZoom := 1.0;
  FScrollX := 0; FScrollY := 0;
  FPanning := False;
  FPanStart := Point(0, 0);
  FPanScroll := Point(0, 0);
  FHScroll := TScrollBar.Create(Self);
  FHScroll.Parent := Self;
  FHScroll.Kind := sbHorizontal;
  FHScroll.Align := alBottom;
  FHScroll.Visible := False;
  FHScroll.OnChange := DoScroll;
  FVScroll := TScrollBar.Create(Self);
  FVScroll.Parent := Self;
  FVScroll.Kind := sbVertical;
  FVScroll.Align := alRight;
  FVScroll.Visible := False;
  FVScroll.OnChange := DoScroll;

  FFormPanel := nil; { WIP: no usar panel hijo, bloquea mouse del disenador }
end;

procedure THojaDiseno.DoScroll(Sender: TObject);
begin
  if FHScroll <> nil then FScrollX := FHScroll.Position;
  if FVScroll <> nil then FScrollY := FVScroll.Position;
  Invalidate;
end;

function EsNoVisualComp(const Tipo: string): Boolean;
var t: string;
begin
  t := LowerCase(Tipo);
  Result := (t = 'mainmenu') or (t = 'popupmenu') or (t = 'timer') or (t = 'idletimer')
    or (t = 'actionlist') or (t = 'opendialog') or (t = 'savedialog') or (t = 'selectdirdialog')
    or (t = 'colordialog') or (t = 'fontdialog') or (t = 'finddialog') or (t = 'replacedialog')
    or (t = 'trayicon') or (t = 'applicationproperties') or (t = 'taskdialog')
    or (t = 'imagelist') or (t = 'dataset') or (t = 'datasource');
end;
procedure THojaDiseno.SetZoom(const Value: Double);
var
  V: Double;
begin
  V := Value;
  if V < 0.5 then V := 0.5;
  if V > 2.5 then V := 2.5;
  if FZoom <> V then
  begin
    FZoom := V;
    Invalidate;
  end;
end;

function THojaDiseno.GetComp(Index: Integer): TDesComp;
begin
  if (Index >= 0) and (Index < FCompCount) then Result := FComps[Index]
  else begin Result.Tipo := ''; Result.Nombre := ''; Result.Caption := ''; Result.R := Rect(0,0,0,0); end;
end;

procedure THojaDiseno.SetComp(Index: Integer; const V: TDesComp);
begin
  if (Index >= 0) and (Index < FCompCount) then FComps[Index] := V;
end;

procedure THojaDiseno.SetFormRect(const Value: TRect);
var
  oldW, oldH, newW, newH: Integer;
begin
  oldW := FFormRect.Right - FFormRect.Left;
  oldH := FFormRect.Bottom - FFormRect.Top;
  newW := Value.Right - Value.Left;
  newH := Value.Bottom - Value.Top;
  FFormRect := Value;
  if (oldW <> newW) or (oldH <> newH) then
    AjustarAnclajes(oldW, oldH, newW, newH);
  Invalidate;
end;

procedure THojaDiseno.AjustarAnclajes(oldW, oldH, newW, newH: Integer);
const
  MARGEN = 24;
  TITULO = 22;
var
  i, dW, dH, oldCH, newCH, desp: Integer;
  c: TDesComp;
  spanH, spanV: Boolean;
begin
  dW := newW - oldW;
  dH := newH - oldH;
  if (dW = 0) and (dH = 0) then Exit;
  oldCH := oldH - TITULO;
  newCH := newH - TITULO;
  if oldCH < 30 then oldCH := 30;
  if newCH < 30 then newCH := 30;
  for i := 0 to FCompCount - 1 do
  begin
    c := FComps[i];
    spanH := (c.R.Left <= MARGEN) and (c.R.Right >= oldW - MARGEN);
    spanV := (c.R.Top <= MARGEN) and (c.R.Bottom >= oldCH - MARGEN);
    if spanH then
    begin
      if c.R.Left <= MARGEN then
        Inc(c.R.Right, dW);
    end
    else if c.R.Right >= oldW - MARGEN then
    begin
      Inc(c.R.Left, dW);
      Inc(c.R.Right, dW);
    end;
    if c.R.Bottom >= oldCH - MARGEN then
    begin
      if spanV then
        Inc(c.R.Bottom, dH)
      else
      begin
        Inc(c.R.Top, dH);
        Inc(c.R.Bottom, dH);
      end;
    end;
    if c.R.Right > newW then
    begin
      desp := c.R.Right - newW;
      Dec(c.R.Left, desp);
      Dec(c.R.Right, desp);
    end;
    if c.R.Bottom > newCH then
    begin
      desp := c.R.Bottom - newCH;
      Dec(c.R.Top, desp);
      Dec(c.R.Bottom, desp);
    end;
    if c.R.Left < 0 then
    begin
      Inc(c.R.Right, -c.R.Left);
      c.R.Left := 0;
    end;
    if c.R.Top < 0 then
    begin
      Inc(c.R.Bottom, -c.R.Top);
      c.R.Top := 0;
    end;
    if c.R.Right - c.R.Left < 8 then c.R.Right := c.R.Left + 8;
    if c.R.Bottom - c.R.Top < 8 then c.R.Bottom := c.R.Top + 8;
    FComps[i] := c;
    if c.Control <> nil then
      c.Control.SetBounds(c.R.Left, c.R.Top, c.R.Right - c.R.Left,
        c.R.Bottom - c.R.Top);
  end;
end;

procedure THojaDiseno.AsegurarMarcas;
begin
  if Length(FSelMarks) <> FCompCount then
    SetLength(FSelMarks, FCompCount);
end;

procedure THojaDiseno.LimpiarMarcas;
var
  i: Integer;
begin
  AsegurarMarcas;
  for i := 0 to High(FSelMarks) do FSelMarks[i] := False;
  FSelCount := 0;
end;

function THojaDiseno.EstaMarcado(Index: Integer): Boolean;
begin
  Result := (Index >= 0) and (Index < Length(FSelMarks)) and FSelMarks[Index];
end;

procedure THojaDiseno.Marcar(Index: Integer; Activo: Boolean);
begin
  if (Index < 0) or (Index >= FCompCount) then Exit;
  AsegurarMarcas;
  if FSelMarks[Index] <> Activo then
  begin
    FSelMarks[Index] := Activo;
    if Activo then Inc(FSelCount) else Dec(FSelCount);
    if FSelCount < 0 then FSelCount := 0;
  end;
end;

procedure THojaDiseno.SetSelComp(Value: Integer);
begin
  FSelComp := Value;
  LimpiarMarcas;
  if (Value >= 0) and (Value < FCompCount) then
    Marcar(Value, True);
end;

procedure THojaDiseno.SeleccionarRect(const R: TRect; Agregar: Boolean);
var
  i: Integer;
  fr, cr: TRect;
  scale: Double;
begin
  if not Agregar then LimpiarMarcas;
  if FormRectPantalla(fr, scale) then
  begin
    for i := 0 to FCompCount - 1 do
    begin
      cr := RectComp(i, fr, scale);
      if (cr.Right > R.Left) and (cr.Left < R.Right) and
         (cr.Bottom > R.Top) and (cr.Top < R.Bottom) then
        Marcar(i, True);
    end;
  end;
  FSelComp := -1;
  for i := FCompCount - 1 downto 0 do
    if EstaMarcado(i) then
    begin
      FSelComp := i;
      Break;
    end;
  if Assigned(FOnSelChange) then FOnSelChange(Self);
  Invalidate;
end;

procedure THojaDiseno.SeleccionarTodos;
var
  i: Integer;
begin
  AsegurarMarcas;
  LimpiarMarcas;
  for i := 0 to FCompCount - 1 do Marcar(i, True);
  if FCompCount > 0 then FSelComp := FCompCount - 1;
  if Assigned(FOnSelChange) then FOnSelChange(Self);
  Invalidate;
end;

function THojaDiseno.SelCount: Integer;
begin
  Result := FSelCount;
end;

function THojaDiseno.SelIndex(N: Integer): Integer;
var
  i, k: Integer;
begin
  Result := -1;
  k := 0;
  for i := 0 to FCompCount - 1 do
    if EstaMarcado(i) then
    begin
      if k = N then Exit(i);
      Inc(k);
    end;
end;

function THojaDiseno.EstaSeleccionado(Index: Integer): Boolean;
begin
  Result := EstaMarcado(Index);
end;

function THojaDiseno.LadoNoVisualStr: string;
begin
  case FLadoNoVisual of
    1: Result := 'Arriba';
    2: Result := 'Izquierda';
    3: Result := 'Derecha';
  else
    Result := 'Abajo';
  end;
end;

procedure THojaDiseno.SetLadoNoVisualStr(const S: string);
var
  t: string;
begin
  t := LowerCase(Trim(S));
  if (t = 'arriba') or (t = 'top') then FLadoNoVisual := 1
  else if (t = 'izquierda') or (t = 'left') then FLadoNoVisual := 2
  else if (t = 'derecha') or (t = 'right') then FLadoNoVisual := 3
  else FLadoNoVisual := 0;
  Invalidate;
end;

function THojaDiseno.AgregarComponente(const Tipo, Nombre, Caption: string; const R: TRect): Integer;
begin
  SetLength(FComps, FCompCount + 1);
  FComps[FCompCount].Tipo := Tipo;
  FComps[FCompCount].Nombre := Nombre;
  FComps[FCompCount].Caption := Caption;
  FComps[FCompCount].Texto := Caption;
  FComps[FCompCount].Marcado := False;
  FComps[FCompCount].Items := '';
  FComps[FCompCount].R := R;
  FComps[FCompCount].Visible := True;
  FComps[FCompCount].Enabled := True;
  FComps[FCompCount].Hint := '';
  FComps[FCompCount].TabOrder := FCompCount;
  FComps[FCompCount].Locked := False;
  FComps[FCompCount].Color := clDefault;
  FComps[FCompCount].AutoSizeC := (Tipo = 'Label');
  FComps[FCompCount].WordWrapC := False;
  FComps[FCompCount].ReadOnlyC := False;
  FComps[FCompCount].TransparentC := (Tipo = 'Label');
  FComps[FCompCount].DefaultC := False;
  FComps[FCompCount].CancelC := False;
  FComps[FCompCount].Alignment := 'taLeftJustify';
  FComps[FCompCount].TextHint := '';
  FComps[FCompCount].MaxLength := 0;
  FComps[FCompCount].ModalResult := 0;
  FComps[FCompCount].ActionName := '';
  FComps[FCompCount].Control := nil;
  { crear control LCL real }
  if (Tipo = 'Button') then
  begin
    FComps[FCompCount].Control := TButton.Create(Self);
    TButton(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'Label') then
  begin
    FComps[FCompCount].Control := TLabel.Create(Self);
    TLabel(FComps[FCompCount].Control).Caption := Caption;
    TLabel(FComps[FCompCount].Control).AutoSize := False;
  end
  else if (Tipo = 'Edit') then
  begin
    FComps[FCompCount].Control := TEdit.Create(Self);
    TEdit(FComps[FCompCount].Control).Text := Caption;
  end
  else if (Tipo = 'Memo') then
  begin
    FComps[FCompCount].Control := TMemo.Create(Self);
    TMemo(FComps[FCompCount].Control).Lines.Text := Caption;
  end
  else if (Tipo = 'ToggleBox') then
  begin
    FComps[FCompCount].Control := TToggleBox.Create(Self);
    TToggleBox(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'CheckBox') then
  begin
    FComps[FCompCount].Control := TCheckBox.Create(Self);
    TCheckBox(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'RadioButton') then
  begin
    FComps[FCompCount].Control := TRadioButton.Create(Self);
    TRadioButton(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'ListBox') then
  begin
    FComps[FCompCount].Control := TListBox.Create(Self);
    TListBox(FComps[FCompCount].Control).Items.Text := Caption;
  end
  else if (Tipo = 'ComboBox') then
  begin
    FComps[FCompCount].Control := TComboBox.Create(Self);
    TComboBox(FComps[FCompCount].Control).Text := Caption;
  end
  else if (Tipo = 'ScrollBar') then
  begin
    FComps[FCompCount].Control := TScrollBar.Create(Self);
    TScrollBar(FComps[FCompCount].Control).Kind := sbVertical;
  end
  else if (Tipo = 'BitBtn') then
  begin
    FComps[FCompCount].Control := TBitBtn.Create(Self);
    TBitBtn(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'SpeedButton') then
  begin
    FComps[FCompCount].Control := TSpeedButton.Create(Self);
    TSpeedButton(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'StaticText') then
  begin
    FComps[FCompCount].Control := TStaticText.Create(Self);
    TStaticText(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'Image') then
  begin
    FComps[FCompCount].Control := TImage.Create(Self);
  end
  else if (Tipo = 'Shape') then
  begin
    FComps[FCompCount].Control := TShape.Create(Self);
  end
  else if (Tipo = 'Bevel') then
  begin
    FComps[FCompCount].Control := TBevel.Create(Self);
  end
  else if (Tipo = 'PaintBox') then
  begin
    FComps[FCompCount].Control := TPaintBox.Create(Self);
  end
  else if (Tipo = 'ProgressBar') then
  begin
    FComps[FCompCount].Control := TProgressBar.Create(Self);
  end
  else if (Tipo = 'TrackBar') then
  begin
    FComps[FCompCount].Control := TTrackBar.Create(Self);
  end
  else if (Tipo = 'SpinEdit') then
  begin
    FComps[FCompCount].Control := TSpinEdit.Create(Self);
  end
  else if (Tipo = 'LabeledEdit') then
  begin
    FComps[FCompCount].Control := TLabeledEdit.Create(Self);
    TLabeledEdit(FComps[FCompCount].Control).Text := Caption;
  end
  else if (Tipo = 'MaskEdit') then
  begin
    FComps[FCompCount].Control := TMaskEdit.Create(Self);
    TMaskEdit(FComps[FCompCount].Control).Text := Caption;
  end
  else if (Tipo = 'ScrollBox') then
  begin
    FComps[FCompCount].Control := TScrollBox.Create(Self);
  end
  else if (Tipo = 'Notebook') then
  begin
    FComps[FCompCount].Control := TNotebook.Create(Self);
  end
  else if (Tipo = 'Splitter') then
  begin
    FComps[FCompCount].Control := TSplitter.Create(Self);
  end
  else if (Tipo = 'StringGrid') then
  begin
    FComps[FCompCount].Control := TStringGrid.Create(Self);
  end
  else if (Tipo = 'CheckListBox') then
  begin
    FComps[FCompCount].Control := TCheckListBox.Create(Self);
  end
  else if (Tipo = 'ColorBox') then
  begin
    FComps[FCompCount].Control := TColorBox.Create(Self);
  end
  else if (Tipo = 'ColorListBox') then
  begin
    FComps[FCompCount].Control := TColorListBox.Create(Self);
  end
  else if (Tipo = 'PageControl') then
  begin
    FComps[FCompCount].Control := TPageControl.Create(Self);
  end
  else if (Tipo = 'TabControl') then
  begin
    FComps[FCompCount].Control := TTabControl.Create(Self);
  end
  else if (Tipo = 'TreeView') then
  begin
    FComps[FCompCount].Control := TTreeView.Create(Self);
  end
  else if (Tipo = 'ListView') then
  begin
    FComps[FCompCount].Control := TListView.Create(Self);
  end
  else if (Tipo = 'StatusBar') then
  begin
    FComps[FCompCount].Control := TStatusBar.Create(Self);
  end
  else if (Tipo = 'ToolBar') then
  begin
    FComps[FCompCount].Control := TToolBar.Create(Self);
  end
  else if (Tipo = 'UpDown') then
  begin
    FComps[FCompCount].Control := TUpDown.Create(Self);
  end
  else if (Tipo = 'HeaderControl') then
  begin
    FComps[FCompCount].Control := THeaderControl.Create(Self);
  end
  else if (Tipo = 'CoolBar') then
  begin
    FComps[FCompCount].Control := TCoolBar.Create(Self);
  end
  else if (Tipo = 'ControlBar') then
  begin
    FComps[FCompCount].Control := TControlBar.Create(Self);
  end
  else if (Tipo = 'TabSheet') then
  begin
    FComps[FCompCount].Control := TTabSheet.Create(Self);
    TTabSheet(FComps[FCompCount].Control).Caption := Caption;
  end
  else if (Tipo = 'ToolButton') then
  begin
    FComps[FCompCount].Control := TToolButton.Create(Self);
  end
  else if (Tipo = 'ImageList') then
  begin
    FComps[FCompCount].Control := nil; { no visual }
  end
  else if (Tipo = 'ValueListEditor') then
  begin
    FComps[FCompCount].Control := TValueListEditor.Create(Self);
  end
  else if (Tipo = 'DateTimePicker') then
  begin
    FComps[FCompCount].Control := TDateTimePicker.Create(Self);
  end
  else if (Tipo = 'MainMenu') then
  begin
    FComps[FCompCount].Control := nil; { no visual }
  end
  else if (Tipo = 'PopupMenu') then
  begin
    FComps[FCompCount].Control := nil; { no visual }
  end;
  if (FComps[FCompCount].Control <> nil) then
  begin
    { objeto LCL real (sin Parent): existe para propiedades/RTTI; visual lo dibuja el disenador }
    FComps[FCompCount].Control.SetBounds(R.Left, R.Top, R.Right - R.Left, R.Bottom - R.Top);
    { fuente por defecto de los componentes del disenador }
    FComps[FCompCount].Control.Font.Name := 'Tahoma';
    FComps[FCompCount].Control.Font.Size := 10;
    try
      FComps[FCompCount].Control.Name := Nombre;
    except
      FComps[FCompCount].Control.Name := '';
    end;
  end;
  Result := FCompCount;
  Inc(FCompCount);
  AsegurarMarcas;
  LimpiarMarcas;
  Marcar(Result, True);
  FSelComp := Result;
end;

procedure THojaDiseno.EliminarComponente(Index: Integer);
var
  i, viejo: Integer;
begin
  if (Index < 0) or (Index >= FCompCount) then Exit;
  if FComps[Index].Control <> nil then
  begin
    FComps[Index].Control.Free;
    FComps[Index].Control := nil;
  end;
  viejo := FCompCount;
  { desplazar tambien las marcas de seleccion }
  AsegurarMarcas;
  for i := Index to viejo - 2 do
    FSelMarks[i] := FSelMarks[i + 1];
  for i := Index to FCompCount - 2 do
    FComps[i] := FComps[i + 1];
  Dec(FCompCount);
  SetLength(FComps, FCompCount);
  SetLength(FSelMarks, FCompCount);
  FSelCount := 0;
  for i := 0 to High(FSelMarks) do
    if FSelMarks[i] then Inc(FSelCount);
  if FSelComp = Index then FSelComp := -1
  else if FSelComp > Index then Dec(FSelComp);
  if (FSelComp < 0) and (FSelCount > 0) then
    for i := FCompCount - 1 downto 0 do
      if FSelMarks[i] then
      begin
        FSelComp := i;
        Break;
      end;
  Invalidate;
  if Assigned(FOnSelChange) then FOnSelChange(Self);
end;

procedure THojaDiseno.EliminarSeleccionado;
begin
  if FSelComp >= 0 then EliminarComponente(FSelComp);
end;

procedure THojaDiseno.TraerAlFrente;
var
  c: TDesComp;
  i: Integer;
begin
  if (FSelComp < 0) or (FSelComp >= FCompCount - 1) then Exit;
  c := FComps[FSelComp];
  for i := FSelComp to FCompCount - 2 do FComps[i] := FComps[i + 1];
  FComps[FCompCount - 1] := c;
  FSelComp := FCompCount - 1;
  Invalidate;
end;

procedure THojaDiseno.EnviarAlFondo;
var
  c: TDesComp;
  i: Integer;
begin
  if (FSelComp <= 0) or (FSelComp >= FCompCount) then Exit;
  c := FComps[FSelComp];
  for i := FSelComp downto 1 do FComps[i] := FComps[i - 1];
  FComps[0] := c;
  FSelComp := 0;
  Invalidate;
end;

function THojaDiseno.DuplicarSeleccionado: Integer;
var
  c: TDesComp;
  nombre: string;
  nuevoCtrl: TControl;
begin
  Result := -1;
  if (FSelComp < 0) or (FSelComp >= FCompCount) then Exit;
  c := FComps[FSelComp];
  nombre := c.Tipo + IntToStr(FCompCount + 1);
  Result := AgregarComponente(c.Tipo, nombre, c.Caption, Rect(c.R.Left + 8, c.R.Top + 8, c.R.Right + 8, c.R.Bottom + 8));
  nuevoCtrl := FComps[Result].Control;
  FComps[Result] := c;
  FComps[Result].Nombre := nombre;
  FComps[Result].R := Rect(c.R.Left + 8, c.R.Top + 8, c.R.Right + 8, c.R.Bottom + 8);
  FComps[Result].Control := nuevoCtrl;
  SincronizarControl(Result);
  FSelComp := Result;
  Invalidate;
  if Assigned(FOnSelChange) then FOnSelChange(Self);
end;

procedure THojaDiseno.SincronizarControl(Index: Integer);
var c: TDesComp;
begin
  if (Index < 0) or (Index >= FCompCount) then Exit;
  c := FComps[Index];
  if c.Control = nil then Exit;
  c.Control.SetBounds(c.R.Left, c.R.Top, c.R.Right - c.R.Left, c.R.Bottom - c.R.Top);
  c.Control.Visible := c.Visible;
  if c.Control is TButton then TButton(c.Control).Caption := c.Caption
  else if c.Control is TLabel then
  begin
    TLabel(c.Control).Caption := c.Caption;
    TLabel(c.Control).AutoSize := False;
    TLabel(c.Control).Transparent := c.TransparentC;
    TLabel(c.Control).WordWrap := c.WordWrapC;
  end
  else if c.Control is TEdit then
  begin
    TEdit(c.Control).Text := c.Texto;
    TEdit(c.Control).ReadOnly := c.ReadOnlyC;
    TEdit(c.Control).TextHint := c.TextHint;
    TEdit(c.Control).MaxLength := c.MaxLength;
  end
  else if c.Control is TCheckBox then
  begin
    TCheckBox(c.Control).Caption := c.Caption;
    TCheckBox(c.Control).Checked := c.Marcado;
  end
  else if c.Control is TRadioButton then
  begin
    TRadioButton(c.Control).Caption := c.Caption;
    TRadioButton(c.Control).Checked := c.Marcado;
  end
  else if c.Control is TToggleBox then
  begin
    TToggleBox(c.Control).Caption := c.Caption;
    TToggleBox(c.Control).Checked := c.Marcado;
  end
  else if c.Control is TMemo then
    TMemo(c.Control).Lines.Text := c.Texto
  else if c.Control is TComboBox then
  begin
    TComboBox(c.Control).Text := c.Texto;
    TComboBox(c.Control).Items.Text := c.Items;
  end
  else if c.Control is TListBox then
    TListBox(c.Control).Items.Text := c.Items;
  c.Control.Enabled := False;
end;

procedure THojaDiseno.SincronizarTodos;
var i: Integer;
begin
  for i := 0 to FCompCount - 1 do SincronizarControl(i);
end;

function THojaDiseno.FormRectPantalla(out fr: TRect; out scale: Double): Boolean;
var
  r: TRect; availW, availH, ox, oy, fw, fh, sbW, sbH, contentW, contentH: Integer;
  needH, needV: Boolean;
begin
  Result := False;
  r := ClientRect;
  sbW := 0; sbH := 0;
  if (FVScroll <> nil) and FVScroll.Visible then sbW := FVScroll.Width;
  if (FHScroll <> nil) and FHScroll.Visible then sbH := FHScroll.Height;
  fw := FFormRect.Right - FFormRect.Left; fh := FFormRect.Bottom - FFormRect.Top;
  if fw < 40 then fw := 40; if fh < 30 then fh := 30;
  availW := r.Right-r.Left-20-sbW; availH := r.Bottom-r.Top-20-sbH;
  if (availW < 40) or (availH < 30) then Exit;
  scale := availW / fw; if fh * scale > availH then scale := availH / fh;
  if scale > 1.5 then scale := 1.5;
  scale := scale * FZoom;
  if scale <= 0 then scale := 1;

  contentW := Round(fw*scale) + 40; contentH := Round(fh*scale) + 40;
  needH := contentW > (r.Right-r.Left);
  needV := contentH > (r.Bottom-r.Top);
  if needV and not needH then needH := contentW > (r.Right-r.Left - FVScroll.Width);
  if needH and not needV then needV := contentH > (r.Bottom-r.Top - FHScroll.Height);
  sbW := 0; sbH := 0;
  if needV then sbW := FVScroll.Width;
  if needH then sbH := FHScroll.Height;

  if needH then
    ox := r.Left + 20 - FScrollX
  else if FCentrado then
    ox := r.Left + (r.Right-r.Left-sbW-Round(fw*scale)) div 2
  else
    ox := r.Left + 20;

  if needV then
    oy := r.Top + 20 - FScrollY
  else if FCentrado then
    oy := r.Top + (r.Bottom-r.Top-sbH-Round(fh*scale)) div 2
  else
    oy := r.Top + 20;

  fr := Rect(ox, oy, ox+Round(fw*scale), oy+Round(fh*scale));
  if FCentrado and (FResize <> 0) then
  begin
    if not needH then
      case FResize of
        1,7,8: ox := FAnchorX - Round(fw*scale);
        2,5: ox := FAnchorX;
        3,4,6: ox := FAnchorX;
      end;
    if not needV then
      case FResize of
        1,2,3: oy := FAnchorY - Round(fh*scale);
        4,5,6,7,8: oy := FAnchorY;
      end;
    fr := Rect(ox, oy, ox+Round(fw*scale), oy+Round(fh*scale));
  end;
  Result := True;
end;

function THojaDiseno.EsNoVisual(ci: Integer): Boolean;
begin
  Result := (ci >= 0) and (ci < FCompCount) and EsNoVisualComp(FComps[ci].Tipo);
end;

function THojaDiseno.RectComp(ci: Integer; const fr: TRect; scale: Double): TRect;
var
  nv, k: Integer;
begin
  if (ci < 0) or (ci >= FCompCount) then begin Result := Rect(0,0,0,0); Exit; end;
  if EsNoVisualComp(FComps[ci].Tipo) then
  begin
    nv := 0;
    for k := 0 to ci - 1 do
      if EsNoVisualComp(FComps[k].Tipo) then Inc(nv);
    case FLadoNoVisual of
      1: Result := Rect(fr.Left + 4 + nv * 54, fr.Top - 46,
                        fr.Left + 54 + nv * 54, fr.Top - 10);
      2: Result := Rect(fr.Left - 54 - nv * 54, fr.Top + 30 + nv * 54,
                        fr.Left - 4 - nv * 54, fr.Top + 66 + nv * 54);
      3: Result := Rect(fr.Right + 6 + nv * 54, fr.Top + 30 + nv * 54,
                        fr.Right + 56 + nv * 54, fr.Top + 66 + nv * 54);
    else
      Result := Rect(fr.Left + 4 + nv * 54, fr.Bottom + 6,
                     fr.Left + 4 + nv * 54 + 50, fr.Bottom + 42);
    end;
  end
  else
    Result := Rect(fr.Left + Round(FComps[ci].R.Left * scale),
                   fr.Top + 22 + Round(FComps[ci].R.Top * scale),
                   fr.Left + Round(FComps[ci].R.Right * scale),
                   fr.Top + 22 + Round(FComps[ci].R.Bottom * scale));
end;
procedure THojaDiseno.CalcularGuias(var nr: TRect; Ignorar: Integer);
const
  TOL = 4;
var
  i, fw, fh, best, bestDelta, bestC: Integer;
  orig: TRect;

  procedure ProbarX(xc: Integer);
  var
    d: Integer;
  begin
    d := xc - orig.Left;
    if Abs(d) < best then begin best := Abs(d); bestDelta := d; bestC := xc; end;
    d := xc - (orig.Left + orig.Right) div 2;
    if Abs(d) < best then begin best := Abs(d); bestDelta := d; bestC := xc; end;
    d := xc - orig.Right;
    if Abs(d) < best then begin best := Abs(d); bestDelta := d; bestC := xc; end;
  end;

  procedure ProbarY(yc: Integer);
  var
    d: Integer;
  begin
    d := yc - orig.Top;
    if Abs(d) < best then begin best := Abs(d); bestDelta := d; bestC := yc; end;
    d := yc - (orig.Top + orig.Bottom) div 2;
    if Abs(d) < best then begin best := Abs(d); bestDelta := d; bestC := yc; end;
    d := yc - orig.Bottom;
    if Abs(d) < best then begin best := Abs(d); bestDelta := d; bestC := yc; end;
  end;

  procedure AddV(xc, kind: Integer);
  var
    k: Integer;
  begin
    for k := 0 to FGuiaVCount - 1 do
      if FGuiaV[k] = xc then Exit;
    if FGuiaVCount <= High(FGuiaV) then
    begin
      FGuiaV[FGuiaVCount] := xc;
      FGuiaVKind[FGuiaVCount] := kind;
      Inc(FGuiaVCount);
    end;
  end;

  procedure AddH(yc, kind: Integer);
  var
    k: Integer;
  begin
    for k := 0 to FGuiaHCount - 1 do
      if FGuiaH[k] = yc then Exit;
    if FGuiaHCount <= High(FGuiaH) then
    begin
      FGuiaH[FGuiaHCount] := yc;
      FGuiaHKind[FGuiaHCount] := kind;
      Inc(FGuiaHCount);
    end;
  end;

  procedure MatchV(xc, kind: Integer);
  begin
    if (Abs(nr.Left - xc) <= 1) or
       (Abs((nr.Left + nr.Right) div 2 - xc) <= 1) or
       (Abs(nr.Right - xc) <= 1) then
      AddV(xc, kind);
  end;

  procedure MatchH(yc, kind: Integer);
  begin
    if (Abs(nr.Top - yc) <= 1) or
       (Abs((nr.Top + nr.Bottom) div 2 - yc) <= 1) or
       (Abs(nr.Bottom - yc) <= 1) then
      AddH(yc, kind);
  end;

begin
  fw := FFormRect.Right - FFormRect.Left;
  fh := FFormRect.Bottom - FFormRect.Top;
  FGuiaVCount := 0;
  FGuiaHCount := 0;

  orig := nr;
  best := TOL + 1; bestDelta := 0; bestC := 0;
  ProbarX(0); ProbarX(fw div 2); ProbarX(fw);
  for i := 0 to FCompCount - 1 do
    if (i <> Ignorar) and (not EsNoVisualComp(FComps[i].Tipo)) then
    begin
      ProbarX(FComps[i].R.Left);
      ProbarX((FComps[i].R.Left + FComps[i].R.Right) div 2);
      ProbarX(FComps[i].R.Right);
    end;
  if best <= TOL then
    Types.OffsetRect(nr, bestDelta, 0);

  orig := nr;
  best := TOL + 1; bestDelta := 0; bestC := 0;
  ProbarY(0); ProbarY((fh - 22) div 2); ProbarY(fh - 22);
  for i := 0 to FCompCount - 1 do
    if (i <> Ignorar) and (not EsNoVisualComp(FComps[i].Tipo)) then
    begin
      ProbarY(FComps[i].R.Top);
      ProbarY((FComps[i].R.Top + FComps[i].R.Bottom) div 2);
      ProbarY(FComps[i].R.Bottom);
    end;
  if best <= TOL then
    Types.OffsetRect(nr, 0, bestDelta);

  { recoger todas las guias que coinciden tras el ajuste }
  MatchV(0, 0);
  MatchV(fw div 2, 1);
  MatchV(fw, 0);
  MatchH(0, 0);
  MatchH((fh - 22) div 2, 1);
  MatchH(fh - 22, 0);
  for i := 0 to FCompCount - 1 do
    if (i <> Ignorar) and (not EsNoVisualComp(FComps[i].Tipo)) then
    begin
      MatchV(FComps[i].R.Left, 0);
      MatchV((FComps[i].R.Left + FComps[i].R.Right) div 2, 1);
      MatchV(FComps[i].R.Right, 0);
      MatchH(FComps[i].R.Top, 0);
      MatchH((FComps[i].R.Top + FComps[i].R.Bottom) div 2, 1);
      MatchH(FComps[i].R.Bottom, 0);
    end;
end;
function THojaDiseno.CompAt(const P: TPoint; const fr: TRect; scale: Double): Integer;
var
  i: Integer; cr: TRect;
begin
  Result := -1;
  for i := FCompCount - 1 downto 0 do
  begin
    cr := RectComp(i, fr, scale);
    if PtInRect(cr, P) then begin Result := i; Exit; end;
  end;
end;

procedure THojaDiseno.ActualizarScrollbars(const fr: TRect; scale: Double);
var
  r: TRect; fw, fh, contentW, contentH, viewW, viewH, maxX, maxY: Integer;
  needH, needV: Boolean;
begin
  if (FHScroll = nil) or (FVScroll = nil) then Exit;
  r := ClientRect;
  fw := FFormRect.Right - FFormRect.Left; fh := FFormRect.Bottom - FFormRect.Top;
  if fw < 40 then fw := 40; if fh < 30 then fh := 30;
  contentW := Round(fw*scale) + 40;
  contentH := Round(fh*scale) + 40;
  viewW := r.Right-r.Left; viewH := r.Bottom-r.Top;
  needH := contentW > viewW;
  needV := contentH > viewH;
  if needV and not needH then needH := contentW > (viewW - FVScroll.Width);
  if needH and not needV then needV := contentH > (viewH - FHScroll.Height);

  FHScroll.Visible := needH;
  FVScroll.Visible := needV;
  if needV then viewW := viewW - FVScroll.Width else viewW := r.Right-r.Left;
  if needH then viewH := viewH - FHScroll.Height else viewH := r.Bottom-r.Top;

  maxX := contentW - viewW; if maxX < 0 then maxX := 0;
  maxY := contentH - viewH; if maxY < 0 then maxY := 0;
  if FScrollX > maxX then FScrollX := maxX;
  if FScrollY > maxY then FScrollY := maxY;
  if FScrollX < 0 then FScrollX := 0;
  if FScrollY < 0 then FScrollY := 0;

  FHScroll.Max := contentW;
  if FHScroll.PageSize > contentW then FHScroll.Max := FHScroll.PageSize;
  FHScroll.PageSize := viewW;
  if FHScroll.PageSize < 1 then FHScroll.PageSize := 1;
  FHScroll.Position := FScrollX;
  FVScroll.Max := contentH;
  if FVScroll.PageSize > contentH then FVScroll.Max := FVScroll.PageSize;
  FVScroll.PageSize := viewH;
  if FVScroll.PageSize < 1 then FVScroll.PageSize := 1;
  FVScroll.Position := FScrollY;
end;

procedure THojaDiseno.Paint;
var
  r, fr, cr: TRect;
  availW, availH, ox, oy, fw, fh, ci, sbW, sbH, contentW, contentH, viewW, viewH: Integer;
  scale: Double;
  i, hx, hy, y, k: Integer;
  sl: TStringList;
  needH, needV: Boolean;
  procedure Handle(ax, ay: Integer);
  begin
    Canvas.Brush.Color := clWhite; Canvas.Pen.Color := TemaActual.Acento;
    Canvas.Rectangle(ax-3, ay-3, ax+4, ay+4);
  end;
  procedure DrawCompHandles(const rr: TRect);
  var k: Integer;
  begin
    for k := 0 to 7 do
    begin
      case k of
        0: begin hx:=rr.Left; hy:=rr.Top; end;
        1: begin hx:=(rr.Left+rr.Right)div 2; hy:=rr.Top; end;
        2: begin hx:=rr.Right; hy:=rr.Top; end;
        3: begin hx:=rr.Right; hy:=(rr.Top+rr.Bottom)div 2; end;
        4: begin hx:=rr.Right; hy:=rr.Bottom; end;
        5: begin hx:=(rr.Left+rr.Right)div 2; hy:=rr.Bottom; end;
        6: begin hx:=rr.Left; hy:=rr.Bottom; end;
      else begin hx:=rr.Left; hy:=(rr.Top+rr.Bottom)div 2; end;
      end;
      Handle(hx, hy);
    end;
  end;
  procedure DrawLock(const rr: TRect);
  var
    lx, ly: Integer;
  begin
    lx := rr.Right - 15;
    ly := rr.Top + 2;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := TColor($000080FF);
    Canvas.Pen.Color := clBlack;
    Canvas.Rectangle(lx, ly + 6, lx + 12, ly + 15);
    Canvas.Brush.Style := bsClear;
    Canvas.MoveTo(lx + 2, ly + 6);
    Canvas.LineTo(lx + 2, ly + 2);
    Canvas.LineTo(lx + 10, ly + 2);
    Canvas.LineTo(lx + 10, ly + 6);
    Canvas.Brush.Style := bsSolid;
  end;
begin
  r := ClientRect;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.PanelAlt;
  Canvas.FillRect(r);

  fw := FFormRect.Right - FFormRect.Left;
  fh := FFormRect.Bottom - FFormRect.Top;
  if (fw < 40) then fw := 40;
  if (fh < 30) then fh := 30;

  viewW := r.Right - r.Left;
  viewH := r.Bottom - r.Top;
  availW := viewW - 20; availH := viewH - 20;
  if (availW < 40) or (availH < 30) then Exit;
  scale := availW / fw;
  if fh * scale > availH then scale := availH / fh;
  if scale > 1.5 then scale := 1.5;
  scale := scale * FZoom;
  if scale <= 0 then scale := 1;

  contentW := Round(fw*scale) + 40;
  contentH := Round(fh*scale) + 40;
  needH := contentW > viewW;
  needV := contentH > viewH;
  if needV and not needH then needH := contentW > (viewW - FVScroll.Width);
  if needH and not needV then needV := contentH > (viewH - FHScroll.Height);
  FHScroll.Visible := needH;
  FVScroll.Visible := needV;
  sbW := 0; sbH := 0;
  if needV then sbW := FVScroll.Width;
  if needH then sbH := FHScroll.Height;
  ActualizarScrollbars(Rect(0,0,0,0), scale);

  if needH then
    ox := r.Left + 20 - FScrollX
  else if FCentrado then
    ox := r.Left + (viewW - sbW - Round(fw * scale)) div 2
  else
    ox := r.Left + 20;

  if needV then
    oy := r.Top + 20 - FScrollY
  else if FCentrado then
    oy := r.Top + (viewH - sbH - Round(fh * scale)) div 2
  else
    oy := r.Top + 20;
  fr := Rect(ox, oy, ox + Round(fw * scale), oy + Round(fh * scale));
  if FCentrado and (FResize <> 0) then
  begin
    if not needH then
      case FResize of
        1,7,8: ox := FAnchorX - Round(fw*scale);
        2,5: ox := FAnchorX;
        3,4,6: ox := FAnchorX;
      end;
    if not needV then
      case FResize of
        1,2,3: oy := FAnchorY - Round(fh*scale);
        4,5,6,7,8: oy := FAnchorY;
      end;
    fr := Rect(ox, oy, ox + Round(fw * scale), oy + Round(fh * scale));
  end;

  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.Pen.Color := TemaActual.Acento;
  Canvas.Rectangle(fr);
  Canvas.Brush.Color := TemaActual.Acento;
  Canvas.FillRect(Rect(fr.Left, fr.Top, fr.Right, fr.Top + 22));
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Color := clWhite;
  Canvas.TextOut(fr.Left + 8, fr.Top + 3, FTitulo);
  if FFormPanel <> nil then
  begin
    FFormPanel.SetBounds(fr.Left + 1, fr.Top + 22, (fr.Right - fr.Left) - 2, (fr.Bottom - fr.Top) - 23);
    FFormPanel.Color := clWhite;
  end;
  { Rejilla de diseÃ±o }
  Canvas.Pen.Color := TemaActual.Borde;
  hx := fr.Left + 8;
  while hx < fr.Right - 4 do
  begin
    hy := fr.Top + 26;
    while hy < fr.Bottom - 4 do
    begin
      Canvas.Pixels[hx, hy] := TemaActual.Borde;
      Inc(hy, 8);
    end;
    Inc(hx, 8);
  end;

  { Bandeja de no visuales }
  hx := 0;
  for ci := 0 to FCompCount - 1 do
    if EsNoVisualComp(FComps[ci].Tipo) then Inc(hx);
  if hx > 0 then
  begin
    Canvas.Brush.Color := TemaActual.PanelAlt;
    Canvas.Pen.Color := TemaActual.Borde;
    Canvas.Rectangle(Rect(fr.Left, fr.Bottom + 4, fr.Left + 8 + hx * 54, fr.Bottom + 44));
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color := TemaActual.TextoSuave;
    Canvas.TextOut(fr.Left + 4 + hx * 54 + 4, fr.Bottom + 18, '');
  end;

  { Componentes }
  for ci := 0 to FCompCount - 1 do
  begin
    cr := RectComp(ci, fr, scale);
    Canvas.Brush.Style := bsSolid;
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Color := TemaActual.Borde;
    if FComps[ci].Tipo = 'Bevel' then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Rectangle(cr);
    end
    else if FComps[ci].Tipo = 'Label' then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := TemaActual.Texto;
      TextoMultilinea(Canvas, cr, FComps[ci].Caption, False, False);
    end
    else if FComps[ci].Tipo = 'Edit' then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clBlack;
      Canvas.TextOut(cr.Left + 4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2), FComps[ci].Texto);
    end
    else if (FComps[ci].Tipo = 'CheckBox') or (FComps[ci].Tipo = 'RadioButton') then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := TemaActual.Texto;
      Canvas.Pen.Color := TemaActual.Borde;
      if FComps[ci].Tipo = 'CheckBox' then
        Canvas.Rectangle(Rect(cr.Left, cr.Top + 1, cr.Left + 13, cr.Top + 14))
      else
        Canvas.Ellipse(cr.Left, cr.Top + 1, cr.Left + 13, cr.Top + 14);
      if FComps[ci].Marcado then
      begin
        Canvas.Pen.Color := TemaActual.Acento;
        if FComps[ci].Tipo = 'CheckBox' then
        begin
          Canvas.MoveTo(cr.Left + 2, cr.Top + 7); Canvas.LineTo(cr.Left + 5, cr.Top + 11);
          Canvas.LineTo(cr.Left + 11, cr.Top + 3);
        end
        else
        begin
          Canvas.Brush.Style := bsSolid;
          Canvas.Brush.Color := TemaActual.Acento;
          Canvas.Ellipse(cr.Left + 3, cr.Top + 4, cr.Left + 10, cr.Top + 11);
          Canvas.Brush.Style := bsClear;
        end;
      end;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.TextOut(cr.Left + 18, cr.Top, FComps[ci].Caption);
    end
    else if FComps[ci].Tipo = 'ComboBox' then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Rectangle(cr);
      Canvas.Rectangle(Rect(cr.Right - 18, cr.Top, cr.Right, cr.Bottom));
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clBlack;
      Canvas.TextOut(cr.Left + 4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2), FComps[ci].Texto);
      Canvas.MoveTo(cr.Right - 13, cr.Top + (cr.Bottom-cr.Top) div 2 - 1);
      Canvas.LineTo(cr.Right - 9, cr.Top + (cr.Bottom-cr.Top) div 2 + 3);
      Canvas.LineTo(cr.Right - 5, cr.Top + (cr.Bottom-cr.Top) div 2 - 1);
    end
    else if FComps[ci].Tipo = 'ListBox' then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clBlack;
      sl := TStringList.Create;
      try
        sl.Text := FComps[ci].Items;
        y := cr.Top + 3;
        for k := 0 to sl.Count - 1 do
        begin
          Canvas.TextOut(cr.Left + 4, y, sl[k]);
          Inc(y, 16);
          if y > cr.Bottom - 2 then Break;
        end;
      finally
        sl.Free;
      end;
    end
    else if FComps[ci].Tipo = 'Memo' then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Rectangle(cr);
      Canvas.Pen.Color := $00D0D0D0;
      y := cr.Top + 18;
      while y < cr.Bottom - 2 do
      begin
        Canvas.MoveTo(cr.Left + 2, y);
        Canvas.LineTo(cr.Right - 17, y);
        Inc(y, 16);
      end;
      Canvas.Brush.Color := $00E8E8E8;
      Canvas.Rectangle(Rect(cr.Right - 15, cr.Top + 1, cr.Right - 1, cr.Bottom - 1));
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clBlack;
      Canvas.TextOut(cr.Left + 4, cr.Top + 2, Copy(FComps[ci].Texto, 1, 40));
    end
    else if FComps[ci].Tipo = 'ToggleBox' then
    begin
      Canvas.Brush.Color := $00E0E0E0;
      Canvas.Pen.Color := $00808080;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clBlack;
      if FComps[ci].Marcado then
        Canvas.TextOut(cr.Left + 4, cr.Top + ((cr.Bottom - cr.Top - Canvas.TextHeight('Ag')) div 2),
          '[X] ' + FComps[ci].Caption)
      else
        Canvas.TextOut(cr.Left + 4, cr.Top + ((cr.Bottom - cr.Top - Canvas.TextHeight('Ag')) div 2),
          '[ ] ' + FComps[ci].Caption);
    end
    else if FComps[ci].Tipo = 'ScrollBar' then
    begin
      Canvas.Brush.Color := $00E8E8E8;
      Canvas.Pen.Color := $00909090;
      Canvas.Rectangle(cr);
      Canvas.Brush.Color := $00C0C0C0;
      Canvas.Rectangle(Rect(cr.Left + 2, cr.Top + 18, cr.Right - 2,
        Max(cr.Top + 48, cr.Bottom div 2)));
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := $00606060;
      Canvas.MoveTo(cr.Left + 3, cr.Top + 6); Canvas.LineTo(cr.Right - 3, cr.Top + 6);
      Canvas.MoveTo((cr.Left + cr.Right) div 2 - 3, cr.Top + 10);
      Canvas.LineTo((cr.Left + cr.Right) div 2, cr.Top + 6);
      Canvas.LineTo((cr.Left + cr.Right) div 2 + 3, cr.Top + 10);
    end
    else if FComps[ci].Tipo = 'Calendar' then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Rectangle(cr);
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.Rectangle(Rect(cr.Left, cr.Top, cr.Right, cr.Top + 22));
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := TemaActual.Texto;
      Canvas.TextOut(cr.Left + 6, cr.Top + 3, 'Calendario');
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.MoveTo(cr.Left, cr.Top + 44); Canvas.LineTo(cr.Right, cr.Top + 44);
      Canvas.Font.Color := TemaActual.TextoSuave;
      Canvas.TextOut(cr.Left + 6, cr.Top + 26, 'Lu Ma Mi Ju Vi Sa Do');
    end
    else if EsNoVisualComp(FComps[ci].Tipo) then
    begin
      Canvas.Brush.Color := $00E8EEF5;
      Canvas.Pen.Color := $00909090;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := $00303030;
      Canvas.TextOut(cr.Left + 3, cr.Top + 2, Copy(FComps[ci].Tipo, 1, 4));
      Canvas.Font.Color := $00606060;
      Canvas.TextOut(cr.Left + 2, cr.Top + 14, Copy(FComps[ci].Nombre, 1, 5));
    end
    else if FComps[ci].Tipo = 'Button' then
    begin
      if FComps[ci].Color <> clDefault then
        Canvas.Brush.Color := FComps[ci].Color
      else
        Canvas.Brush.Color := $00E0E0E0;
      Canvas.Pen.Color := $00808080;
      Canvas.Rectangle(cr);
      Canvas.Pen.Color := clWhite;
      Canvas.MoveTo(cr.Left+1, cr.Bottom-2); Canvas.LineTo(cr.Left+1, cr.Top+1); Canvas.LineTo(cr.Right-2, cr.Top+1);
      Canvas.Pen.Color := $00404040;
      Canvas.MoveTo(cr.Right-1, cr.Top+1); Canvas.LineTo(cr.Right-1, cr.Bottom-1); Canvas.LineTo(cr.Left, cr.Bottom-1);
      Canvas.Brush.Style := bsClear;
      if FComps[ci].Color <> clDefault then
        Canvas.Font.Color := ColorContraste(FComps[ci].Color)
      else
        Canvas.Font.Color := clBlack;
      TextoMultilinea(Canvas, cr, FComps[ci].Caption, True, True);
    end
    else if (FComps[ci].Tipo = 'BitBtn') or (FComps[ci].Tipo = 'SpeedButton') or
            (FComps[ci].Tipo = 'ToolButton') then
    begin
      if FComps[ci].Tipo = 'SpeedButton' then
      begin
        Canvas.Brush.Color := TemaActual.PanelAlt;
        Canvas.Pen.Color := TemaActual.Borde;
      end
      else
      begin
        Canvas.Brush.Color := $00E0E0E0;
        Canvas.Pen.Color := $00808080;
      end;
      Canvas.Rectangle(cr);
      Canvas.Pen.Color := clWhite;
      Canvas.MoveTo(cr.Left+1, cr.Bottom-2); Canvas.LineTo(cr.Left+1, cr.Top+1); Canvas.LineTo(cr.Right-2, cr.Top+1);
      Canvas.Pen.Color := $00404040;
      Canvas.MoveTo(cr.Right-1, cr.Top+1); Canvas.LineTo(cr.Right-1, cr.Bottom-1); Canvas.LineTo(cr.Left, cr.Bottom-1);
      Canvas.Brush.Style := bsClear;
      if FComps[ci].Tipo = 'SpeedButton' then Canvas.Font.Color := TemaActual.Texto
      else Canvas.Font.Color := clBlack;
      Canvas.TextOut(cr.Left + 4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2),
        FComps[ci].Caption);
    end
    else if FComps[ci].Tipo = 'StaticText' then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      Canvas.Font.Color := TemaActual.Texto;
      Canvas.TextOut(cr.Left + 3, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2),
        FComps[ci].Caption);
    end
    else if (FComps[ci].Tipo = 'Image') or (FComps[ci].Tipo = 'Shape') or
            (FComps[ci].Tipo = 'PaintBox') then
    begin
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      Canvas.Pen.Color := $00909090;
      Canvas.MoveTo(cr.Left+1, cr.Top+1); Canvas.LineTo(cr.Right-1, cr.Bottom-1);
      Canvas.MoveTo(cr.Right-1, cr.Top+1); Canvas.LineTo(cr.Left+1, cr.Bottom-1);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := TemaActual.TextoSuave;
      Canvas.TextOut(cr.Left+4, cr.Top+3, Copy(FComps[ci].Tipo, 1, 6));
    end
    else if (FComps[ci].Tipo = 'ProgressBar') or (FComps[ci].Tipo = 'TrackBar') or
            (FComps[ci].Tipo = 'UpDown') then
    begin
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      if FComps[ci].Tipo = 'ProgressBar' then
      begin
        Canvas.Brush.Color := TemaActual.Acento;
        Canvas.FillRect(Rect(cr.Left+2, cr.Top+2,
          cr.Left + (cr.Right-cr.Left)*6 div 10, cr.Bottom-2));
      end
      else if FComps[ci].Tipo = 'TrackBar' then
      begin
        Canvas.Pen.Color := TemaActual.Borde;
        Canvas.MoveTo(cr.Left+6, (cr.Top+cr.Bottom) div 2);
        Canvas.LineTo(cr.Right-6, (cr.Top+cr.Bottom) div 2);
        Canvas.Brush.Color := TemaActual.Acento;
        hx := cr.Left + (cr.Right-cr.Left)*4 div 10;
        Canvas.Ellipse(hx-4, (cr.Top+cr.Bottom) div 2 - 4, hx+4, (cr.Top+cr.Bottom) div 2 + 4);
      end
      else
      begin
        Canvas.Brush.Color := $00E0E0E0;
        Canvas.Rectangle(Rect(cr.Right-16, cr.Top+1, cr.Right-1, cr.Bottom-1));
        Canvas.Pen.Color := $00404040;
        Canvas.MoveTo(cr.Right-12, cr.Top+6); Canvas.LineTo(cr.Right-8, cr.Top+3); Canvas.LineTo(cr.Right-4, cr.Top+6);
        Canvas.MoveTo(cr.Right-12, cr.Bottom-6); Canvas.LineTo(cr.Right-8, cr.Bottom-3); Canvas.LineTo(cr.Right-4, cr.Bottom-6);
      end;
    end
    else if (FComps[ci].Tipo = 'SpinEdit') or (FComps[ci].Tipo = 'LabeledEdit') or
            (FComps[ci].Tipo = 'MaskEdit') or (FComps[ci].Tipo = 'ColorBox') or
            (FComps[ci].Tipo = 'DateTimePicker') then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clBlack;
      if FComps[ci].Tipo = 'ColorBox' then
      begin
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := TemaActual.Acento;
        Canvas.Rectangle(Rect(cr.Left+2, cr.Top+2, cr.Left+14, cr.Bottom-2));
        Canvas.Brush.Style := bsClear;
        Canvas.TextOut(cr.Left+18, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2),
          FComps[ci].Texto);
      end
      else if FComps[ci].Tipo = 'LabeledEdit' then
      begin
        Canvas.Font.Size := 7;
        Canvas.TextOut(cr.Left+2, cr.Top-12, FComps[ci].Caption);
        Canvas.Font.Size := 9;
        Canvas.TextOut(cr.Left+4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2),
          FComps[ci].Texto);
      end
      else if FComps[ci].Tipo = 'MaskEdit' then
        Canvas.TextOut(cr.Left+4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2),
          '__/__/____')
      else if FComps[ci].Tipo = 'DateTimePicker' then
        Canvas.TextOut(cr.Left+4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2),
          '01/01/2026')
      else
        Canvas.TextOut(cr.Left+4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2), '0');
      if (FComps[ci].Tipo = 'SpinEdit') or (FComps[ci].Tipo = 'DateTimePicker') then
      begin
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := $00E0E0E0;
        Canvas.Rectangle(Rect(cr.Right-16, cr.Top+1, cr.Right-1, cr.Bottom-1));
        Canvas.Pen.Color := $00404040;
        Canvas.MoveTo(cr.Right-12, cr.Top+6); Canvas.LineTo(cr.Right-8, cr.Top+3); Canvas.LineTo(cr.Right-4, cr.Top+6);
        Canvas.MoveTo(cr.Right-12, cr.Bottom-6); Canvas.LineTo(cr.Right-8, cr.Bottom-3); Canvas.LineTo(cr.Right-4, cr.Bottom-6);
      end;
    end
    else if (FComps[ci].Tipo = 'ScrollBox') or (FComps[ci].Tipo = 'ControlBar') or
            (FComps[ci].Tipo = 'CoolBar') then
    begin
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      if FComps[ci].Tipo = 'ScrollBox' then
      begin
        Canvas.Brush.Color := $00E0E0E0;
        Canvas.Rectangle(Rect(cr.Right-14, cr.Top+1, cr.Right-1, cr.Bottom-15));
        Canvas.Rectangle(Rect(cr.Left+1, cr.Bottom-14, cr.Right-15, cr.Bottom-1));
      end
      else if FComps[ci].Tipo = 'CoolBar' then
      begin
        Canvas.Pen.Color := TemaActual.TextoSuave;
        Canvas.MoveTo(cr.Left+20, cr.Top+2); Canvas.LineTo(cr.Left+20, cr.Bottom-2);
        Canvas.MoveTo((cr.Left+cr.Right) div 2, cr.Top+2); Canvas.LineTo((cr.Left+cr.Right) div 2, cr.Bottom-2);
      end;
    end
    else if (FComps[ci].Tipo = 'Notebook') or (FComps[ci].Tipo = 'PageControl') or
            (FComps[ci].Tipo = 'TabControl') or (FComps[ci].Tipo = 'TabSheet') then
    begin
      Canvas.Brush.Color := TemaActual.Panel;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      if FComps[ci].Tipo <> 'TabSheet' then
      begin
        Canvas.Brush.Color := TemaActual.PanelAlt;
        Canvas.FillRect(Rect(cr.Left+1, cr.Top+1, cr.Right-1, cr.Top+20));
        Canvas.Brush.Style := bsClear;
        Canvas.Font.Color := TemaActual.Texto;
        Canvas.TextOut(cr.Left+6, cr.Top+3, 'Tab1');
        Canvas.TextOut(cr.Left+46, cr.Top+3, 'Tab2');
      end;
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := TemaActual.TextoSuave;
      Canvas.TextOut(cr.Left+6, cr.Top+24, FComps[ci].Caption);
    end
    else if (FComps[ci].Tipo = 'StringGrid') or (FComps[ci].Tipo = 'ListView') or
            (FComps[ci].Tipo = 'HeaderControl') or (FComps[ci].Tipo = 'ValueListEditor') then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.FillRect(Rect(cr.Left+1, cr.Top+1, cr.Right-1, cr.Top+18));
      Canvas.Pen.Color := TemaActual.Borde;
      y := cr.Top + 18;
      while y < cr.Bottom do
      begin
        Canvas.MoveTo(cr.Left, y);
        Canvas.LineTo(cr.Right, y);
        Inc(y, 18);
      end;
      Canvas.Pen.Color := $00D0D0D0;
      hx := cr.Left + 60;
      while hx < cr.Right do
      begin
        Canvas.MoveTo(hx, cr.Top);
        Canvas.LineTo(hx, cr.Bottom);
        Inc(hx, 60);
      end;
    end
    else if (FComps[ci].Tipo = 'CheckListBox') or (FComps[ci].Tipo = 'ColorListBox') or
            (FComps[ci].Tipo = 'TreeView') then
    begin
      Canvas.Brush.Color := clWhite;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clBlack;
      y := cr.Top + 4;
      for k := 0 to 2 do
      begin
        if FComps[ci].Tipo = 'CheckListBox' then
        begin
          Canvas.Brush.Style := bsSolid;
          Canvas.Brush.Color := clWhite;
          Canvas.Pen.Color := $00808080;
          Canvas.Rectangle(Rect(cr.Left+4, y+2, cr.Left+14, y+12));
          Canvas.Brush.Style := bsClear;
          Canvas.TextOut(cr.Left+18, y, 'Elemento ' + IntToStr(k+1));
        end
        else if FComps[ci].Tipo = 'ColorListBox' then
        begin
          Canvas.Brush.Style := bsSolid;
          Canvas.Brush.Color := TemaActual.Acento;
          Canvas.Rectangle(Rect(cr.Left+4, y+2, cr.Left+14, y+12));
          Canvas.Brush.Style := bsClear;
          Canvas.TextOut(cr.Left+18, y, 'Color ' + IntToStr(k+1));
        end
        else
          Canvas.TextOut(cr.Left+4 + k*10, y, '+ Nodo ' + IntToStr(k+1));
        Inc(y, 18);
      end;
    end
    else if (FComps[ci].Tipo = 'StatusBar') or (FComps[ci].Tipo = 'ToolBar') then
    begin
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := TemaActual.Texto;
      if FComps[ci].Tipo = 'StatusBar' then
      begin
        Canvas.TextOut(cr.Left+4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2), 'Listo');
        Canvas.Pen.Color := TemaActual.TextoSuave;
        Canvas.MoveTo(cr.Left + (cr.Right-cr.Left) div 2, cr.Top+1);
        Canvas.LineTo(cr.Left + (cr.Right-cr.Left) div 2, cr.Bottom-1);
      end
      else
      begin
        Canvas.Brush.Style := bsSolid;
        for k := 0 to 2 do
        begin
          Canvas.Brush.Color := $00D0D0D0;
          Canvas.Rectangle(Rect(cr.Left+4 + k*28, cr.Top+3, cr.Left+26 + k*28, cr.Bottom-3));
        end;
        Canvas.Brush.Style := bsClear;
      end;
    end
    else if FComps[ci].Tipo = 'Splitter' then
    begin
      Canvas.Brush.Color := TemaActual.PanelAlt;
      Canvas.Pen.Color := TemaActual.Borde;
      Canvas.Rectangle(cr);
      Canvas.Brush.Color := TemaActual.TextoSuave;
      y := cr.Top + 6;
      while y < cr.Bottom - 4 do
      begin
        Canvas.FillRect(Rect(cr.Left+2, y, cr.Right-2, y+1));
        Inc(y, 4);
      end;
    end
    else
    begin
      if FComps[ci].Tipo = 'Panel' then Canvas.Brush.Color := TemaActual.PanelAlt
      else Canvas.Brush.Color := TemaActual.Panel;
      Canvas.Rectangle(cr);
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := TemaActual.Texto;
      Canvas.TextOut(cr.Left + 4, cr.Top + ((cr.Bottom-cr.Top - Canvas.TextHeight('Ag')) div 2), FComps[ci].Caption);
    end;
    Canvas.Brush.Style := bsSolid;
    if FComps[ci].Locked then DrawLock(cr);
    if EstaMarcado(ci) then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := TemaActual.Acento;
      Canvas.Pen.Width := 2;
      Canvas.Rectangle(cr);
      Canvas.Pen.Width := 1;
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := TemaActual.Acento;
      Canvas.FillRect(Rect(cr.Left, cr.Top, cr.Left + 7, cr.Top + 7));
      Canvas.Pen.Color := TemaActual.Borde;
      if (ci = FSelComp) and (not EsNoVisualComp(FComps[ci].Tipo)) then
        DrawCompHandles(cr);
    end;
  end;

  { rectangulo de seleccion por arrastre }
  if FRubber then
  begin
    r.Left := FRubberStart.X; r.Right := FRubberEnd.X;
    if r.Left > r.Right then begin i := r.Left; r.Left := r.Right; r.Right := i; end;
    r.Top := FRubberStart.Y; r.Bottom := FRubberEnd.Y;
    if r.Top > r.Bottom then begin i := r.Top; r.Top := r.Bottom; r.Bottom := i; end;
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Style := psDot;
    Canvas.Pen.Color := TemaActual.Acento;
    Canvas.Rectangle(r);
    Canvas.Pen.Style := psSolid;
    Canvas.Brush.Style := bsSolid;
  end;

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Color := TemaActual.TextoSuave;
  Canvas.TextOut(fr.Left + 8, fr.Bottom - 18, IntToStr(fw) + ' x ' + IntToStr(fh));
  Canvas.Brush.Style := bsSolid;

  { guias de alineacion mientras se arrastra un componente }
  for i := 0 to FGuiaVCount - 1 do
  begin
    Canvas.Pen.Style := psSolid;
    if FGuiaVKind[i] = 1 then
      Canvas.Pen.Color := TColor($000080FF)
    else
      Canvas.Pen.Color := clGreen;
    hx := fr.Left + Round(FGuiaV[i] * scale);
    Canvas.MoveTo(hx, fr.Top);
    Canvas.LineTo(hx, fr.Bottom);
  end;
  for i := 0 to FGuiaHCount - 1 do
  begin
    Canvas.Pen.Style := psSolid;
    if FGuiaHKind[i] = 1 then
      Canvas.Pen.Color := TColor($000080FF)
    else
      Canvas.Pen.Color := clBlue;
    hy := fr.Top + 22 + Round(FGuiaH[i] * scale);
    Canvas.MoveTo(fr.Left, hy);
    Canvas.LineTo(fr.Right, hy);
  end;

  if FSelComp = -1 then
  begin
    for i := 0 to 7 do
    begin
      case i of
        0: begin hx := fr.Left; hy := fr.Top; end;
        1: begin hx := (fr.Left+fr.Right) div 2; hy := fr.Top; end;
        2: begin hx := fr.Right; hy := fr.Top; end;
        3: begin hx := fr.Right; hy := (fr.Top+fr.Bottom) div 2; end;
        4: begin hx := fr.Right; hy := fr.Bottom; end;
        5: begin hx := (fr.Left+fr.Right) div 2; hy := fr.Bottom; end;
        6: begin hx := fr.Left; hy := fr.Bottom; end;
      else begin hx := fr.Left; hy := (fr.Top+fr.Bottom) div 2; end;
      end;
      Handle(hx, hy);
    end;
  end;
end;

procedure THojaDiseno.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  r, fr, cr: TRect; availW, availH, i, hx, hy, ox, oy, fw, fh, ci, px, py, cw, ch: Integer; scale: Double;
  conMod: Boolean;
  function HitHandle(const rr: TRect; out hi: Integer): Boolean;
  var k: Integer;
  begin
    Result := False; hi := -1;
    for k := 0 to 7 do
    begin
      case k of
        0: begin hx:=rr.Left; hy:=rr.Top; end;
        1: begin hx:=(rr.Left+rr.Right)div 2; hy:=rr.Top; end;
        2: begin hx:=rr.Right; hy:=rr.Top; end;
        3: begin hx:=rr.Right; hy:=(rr.Top+rr.Bottom)div 2; end;
        4: begin hx:=rr.Right; hy:=rr.Bottom; end;
        5: begin hx:=(rr.Left+rr.Right)div 2; hy:=rr.Bottom; end;
        6: begin hx:=rr.Left; hy:=rr.Bottom; end;
      else begin hx:=rr.Left; hy:=(rr.Top+rr.Bottom)div 2; end;
      end;
      if (Abs(X-hx)<=5) and (Abs(Y-hy)<=5) then begin hi := k+1; Result := True; Exit; end;
    end;
  end;
begin
  inherited;
  if Button = mbMiddle then
  begin
    FPanning := True;
    FPanStart := Point(X, Y);
    FPanScroll := Point(FScrollX, FScrollY);
    Cursor := crSizeAll;
    Exit;
  end;
  if Button <> mbLeft then Exit;
  if not FormRectPantalla(fr, scale) then Exit;
  fw := FFormRect.Right - FFormRect.Left; fh := FFormRect.Bottom - FFormRect.Top;

  FResize := 0; FDrag := False; FCompResize := 0; FCompDrag := False;

  { Colocar componente nuevo }
  if FCompNuevo <> '' then
  begin
    if PtInRect(fr, Point(X,Y)) and (Y > fr.Top + 22) then
    begin
      px := Round((X - fr.Left) / scale);
      py := Round((Y - fr.Top - 22) / scale);
      begin
        cw := 80; ch := 24;
        if EsNoVisualComp(FCompNuevo) then begin cw := 28; ch := 28; px := 0; py := 0; end
        else if FCompNuevo = 'Label' then begin cw := 64; ch := 16; end
        else if FCompNuevo = 'Button' then begin cw := 75; ch := 25; end
        else if FCompNuevo = 'Edit' then begin cw := 121; ch := 21; end
        else if FCompNuevo = 'MainMenu' then begin cw := 28; ch := 28; end
        else if FCompNuevo = 'PopupMenu' then begin cw := 28; ch := 28; end
        else if FCompNuevo = 'CheckBox' then begin cw := 97; ch := 17; end
        else if FCompNuevo = 'RadioButton' then begin cw := 113; ch := 17; end
        else if FCompNuevo = 'ListBox' then begin cw := 121; ch := 97; end
        else if FCompNuevo = 'ComboBox' then begin cw := 121; ch := 23; end
        else if FCompNuevo = 'Panel' then begin cw := 185; ch := 41; end
        else if FCompNuevo = 'Bevel' then begin cw := 120; ch := 24; end
        else if FCompNuevo = 'Calendar' then begin cw := 180; ch := 160; end
        else if FCompNuevo = 'Image' then begin cw := 105; ch := 105; end;
        if px + cw > fw then px := fw - cw;
        if py + ch > fh - 22 then py := fh - 22 - ch;
        if px < 0 then px := 0; if py < 0 then py := 0;
        ci := AgregarComponente(FCompNuevo, FCompNuevo + IntToStr(FCompCount+1), FCompNuevo + IntToStr(FCompCount), Rect(px, py, px+cw, py+ch));
      end;
      FSelComp := ci;
      FCompNuevo := '';
      if Assigned(FOnSelChange) then FOnSelChange(Self);
      Invalidate;
    end;
    Exit;
  end;

  { Shift/Ctrl: seleccion multiple sin arrastrar }
  conMod := (ssShift in Shift) or (ssCtrl in Shift);
  if conMod then
  begin
    ci := CompAt(Point(X, Y), fr, scale);
    if ci >= 0 then
    begin
      Marcar(ci, not EstaMarcado(ci));
      if EstaMarcado(ci) then FSelComp := ci
      else if FSelCount = 0 then FSelComp := -1;
      if Assigned(FOnSelChange) then FOnSelChange(Self);
      Invalidate;
      Exit;
    end;
    { rectangulo de seleccion que se suma a la actual }
    FRubber := True;
    FRubberAdd := True;
    FRubberStart := Point(X, Y);
    FRubberEnd := Point(X, Y);
    Exit;
  end;

  { Handles de componente seleccionado }
  if (FSelComp >= 0) and (FSelComp < FCompCount) then
  begin
    cr := RectComp(FSelComp, fr, scale);
    if (not EsNoVisual(FSelComp)) and HitHandle(cr, i) then begin FCompResize := i; FCompDragOff := Point(X,Y); Exit; end;
    if PtInRect(cr, Point(X,Y)) then begin FCompDrag := (not FComps[FSelComp].Locked) and (not EsNoVisual(FSelComp)); FCompDragOff := Point(X,Y); Exit; end;
  end;

  { Hit test componentes }
  ci := CompAt(Point(X,Y), fr, scale);
  if ci >= 0 then
  begin
    if not EstaMarcado(ci) then
    begin
      LimpiarMarcas;
      Marcar(ci, True);
    end;
    FSelComp := ci;
    FCompDrag := (not FComps[ci].Locked) and (not EsNoVisual(ci));
    FCompDragOff := Point(X,Y);
    if Assigned(FOnSelChange) then FOnSelChange(Self);
    Invalidate;
    Exit;
  end;

  { Form / fondo: limpiar y preparar rectangulo de seleccion }
  if (FSelComp <> -1) or (FSelCount > 0) then
  begin
    FSelComp := -1;
    LimpiarMarcas;
    if Assigned(FOnSelChange) then FOnSelChange(Self);
    Invalidate;
  end;
  for i := 0 to 7 do
  begin
    case i of
      0: begin hx:=fr.Left; hy:=fr.Top; end;
      1: begin hx:=(fr.Left+fr.Right) div 2; hy:=fr.Top; end;
      2: begin hx:=fr.Right; hy:=fr.Top; end;
      3: begin hx:=fr.Right; hy:=(fr.Top+fr.Bottom) div 2; end;
      4: begin hx:=fr.Right; hy:=fr.Bottom; end;
      5: begin hx:=(fr.Left+fr.Right) div 2; hy:=fr.Bottom; end;
      6: begin hx:=fr.Left; hy:=fr.Bottom; end;
    else begin hx:=fr.Left; hy:=(fr.Top+fr.Bottom) div 2; end;
    end;
    if (Abs(X-hx)<=5) and (Abs(Y-hy)<=5) then
    begin
      FResize := i+1; FDragOff := Point(X,Y);
      case i of
        0: begin FAnchorX:=fr.Right; FAnchorY:=fr.Bottom; end;
        1: begin FAnchorX:=fr.Left;  FAnchorY:=fr.Bottom; end;
        2: begin FAnchorX:=fr.Left;  FAnchorY:=fr.Bottom; end;
        3: begin FAnchorX:=fr.Left;  FAnchorY:=fr.Top;    end;
        4: begin FAnchorX:=fr.Left;  FAnchorY:=fr.Top;    end;
        5: begin FAnchorX:=fr.Left;  FAnchorY:=fr.Top;    end;
        6: begin FAnchorX:=fr.Right; FAnchorY:=fr.Top;    end;
      else begin FAnchorX:=fr.Right; FAnchorY:=fr.Top;    end;
      end;
      Exit;
    end;
  end;
  if PtInRect(fr, Point(X,Y)) then
  begin
    if Y <= fr.Top + 22 then
    begin
      FDrag := True;
      FDragOff := Point(X,Y);
    end
    else
    begin
      FRubber := True;
      FRubberAdd := False;
      FRubberStart := Point(X,Y);
      FRubberEnd := Point(X,Y);
    end;
  end;
end;

procedure THojaDiseno.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  r, fr, nr, cr: TRect; availW, availH, dx, dy, ox, oy, fw, fh, i, hx, hy, ci: Integer; scale: Double;
  over: Boolean; cur: TCursor;
  oldW, oldH: Integer;
  function CursorHandle(const rr: TRect; out isOver: Boolean): TCursor;
  var j: Integer;
  begin
    Result := crDefault; isOver := False;
    for j := 0 to 7 do
    begin
      case j of
        0: begin hx:=rr.Left; hy:=rr.Top; end;
        1: begin hx:=(rr.Left+rr.Right)div 2; hy:=rr.Top; end;
        2: begin hx:=rr.Right; hy:=rr.Top; end;
        3: begin hx:=rr.Right; hy:=(rr.Top+rr.Bottom)div 2; end;
        4: begin hx:=rr.Right; hy:=rr.Bottom; end;
        5: begin hx:=(rr.Left+rr.Right)div 2; hy:=rr.Bottom; end;
        6: begin hx:=rr.Left; hy:=rr.Bottom; end;
      else begin hx:=rr.Left; hy:=(rr.Top+rr.Bottom)div 2; end;
      end;
      if (Abs(X-hx)<=5) and (Abs(Y-hy)<=5) then
      begin
        case j of 0,4: Result:=crSizeNWSE; 1,5: Result:=crSizeNS; 2,6: Result:=crSizeNESW; else Result:=crSizeWE; end;
        isOver := True; Exit;
      end;
    end;
    if PtInRect(rr, Point(X,Y)) then begin Result := crSizeAll; isOver := True; end;
  end;
begin
  inherited;
  if FPanning then
  begin
    if FHScroll <> nil then FHScroll.Position := FPanScroll.X - (X - FPanStart.X);
    if FVScroll <> nil then FVScroll.Position := FPanScroll.Y - (Y - FPanStart.Y);
    DoScroll(nil);
    Exit;
  end;
  if FRubber then
  begin
    FRubberEnd := Point(X, Y);
    Invalidate;
    Exit;
  end;
  if not FormRectPantalla(fr, scale) then begin Cursor := crDefault; Exit; end;
  fw := FFormRect.Right - FFormRect.Left; fh := FFormRect.Bottom - FFormRect.Top;

  { Hover cursor }
  if (not FDrag) and (FResize = 0) and (not FCompDrag) and (FCompResize = 0) then
  begin
    if FCompNuevo <> '' then begin Cursor := crCross; Exit; end;
    if (FSelComp >= 0) and (FSelComp < FCompCount) then
    begin
      cr := Rect(fr.Left + Round(FComps[FSelComp].R.Left*scale), fr.Top + 22 + Round(FComps[FSelComp].R.Top*scale),
                 fr.Left + Round(FComps[FSelComp].R.Right*scale), fr.Top + 22 + Round(FComps[FSelComp].R.Bottom*scale));
      cur := CursorHandle(cr, over);
      if over then begin Cursor := cur; Exit; end;
    end;
    ci := CompAt(Point(X,Y), fr, scale);
    if ci >= 0 then begin Cursor := crSizeAll; Exit; end;
    cur := CursorHandle(fr, over);
    Cursor := cur;
    Exit;
  end;

  { Drag comp }
  if FCompDrag and (FSelComp >= 0) and (FSelComp < FCompCount) then
  begin
    dx := Round((X - FCompDragOff.X) / scale); dy := Round((Y - FCompDragOff.Y) / scale);
    if (dx <> 0) or (dy <> 0) then
    begin
      nr := FComps[FSelComp].R; Types.OffsetRect(nr, dx, dy);
      if nr.Left < 0 then Types.OffsetRect(nr, -nr.Left, 0);
      if nr.Top < 0 then Types.OffsetRect(nr, 0, -nr.Top);
      if nr.Right > fw then Types.OffsetRect(nr, fw - nr.Right, 0);
      if nr.Bottom > fh - 22 then Types.OffsetRect(nr, 0, (fh - 22) - nr.Bottom);
      CalcularGuias(nr, FSelComp);
      FComps[FSelComp].R := nr; FCompDragOff := Point(X,Y);
      if FComps[FSelComp].Control <> nil then
        FComps[FSelComp].Control.SetBounds(nr.Left, nr.Top, nr.Right-nr.Left, nr.Bottom-nr.Top);
      Invalidate; if Assigned(FOnSelChange) then FOnSelChange(Self);
    end;
    Exit;
  end;
  { Resize comp }
  if (FCompResize <> 0) and (FSelComp >= 0) and (FSelComp < FCompCount) then
  begin
    dx := Round((X - FCompDragOff.X) / scale); dy := Round((Y - FCompDragOff.Y) / scale);
    if (dx = 0) and (dy = 0) then Exit;
    nr := FComps[FSelComp].R;
    case FCompResize of
      1: begin nr.Left:=nr.Left+dx; nr.Top:=nr.Top+dy; end;
      2: nr.Top:=nr.Top+dy;
      3: begin nr.Right:=nr.Right+dx; nr.Top:=nr.Top+dy; end;
      4: nr.Right:=nr.Right+dx;
      5: begin nr.Right:=nr.Right+dx; nr.Bottom:=nr.Bottom+dy; end;
      6: nr.Bottom:=nr.Bottom+dy;
      7: begin nr.Left:=nr.Left+dx; nr.Bottom:=nr.Bottom+dy; end;
      8: nr.Left:=nr.Left+dx;
    end;
    if nr.Right-nr.Left < 20 then if FCompResize in [1,7,8] then nr.Left:=nr.Right-20 else nr.Right:=nr.Left+20;
    if nr.Bottom-nr.Top < 16 then if FCompResize in [1,2,3] then nr.Top:=nr.Bottom-16 else nr.Bottom:=nr.Top+16;
    if nr.Left < 0 then nr.Left := 0;
    if nr.Top < 0 then nr.Top := 0;
    if nr.Right > fw then nr.Right := fw;
    if nr.Bottom > fh - 22 then nr.Bottom := fh - 22;
    if nr.Right-nr.Left < 20 then if FCompResize in [1,7,8] then nr.Left:=nr.Right-20 else nr.Right:=nr.Left+20;
    if nr.Bottom-nr.Top < 16 then if FCompResize in [1,2,3] then nr.Top:=nr.Bottom-16 else nr.Bottom:=nr.Top+16;
    CalcularGuias(nr, FSelComp);
    FComps[FSelComp].R := nr; FCompDragOff := Point(X,Y);
    if FComps[FSelComp].Control <> nil then
      FComps[FSelComp].Control.SetBounds(nr.Left, nr.Top, nr.Right-nr.Left, nr.Bottom-nr.Top);
    Invalidate; if Assigned(FOnSelChange) then FOnSelChange(Self);
    Exit;
  end;

  { Form drag/resize - as before }
  nr := FFormRect;
  if FDrag then
  begin
    dx := Round((X - FDragOff.X) / scale); dy := Round((Y - FDragOff.Y) / scale);
    if (dx <> 0) or (dy <> 0) then begin Types.OffsetRect(nr, dx, dy); FDragOff := Point(X, Y); end;
  end
  else if FResize <> 0 then
  begin
    dx := Round((X - FDragOff.X) / scale); dy := Round((Y - FDragOff.Y) / scale);
    if (dx = 0) and (dy = 0) then Exit;
    case FResize of
      1: begin nr.Left:=nr.Left+dx; nr.Top:=nr.Top+dy; end;
      2: nr.Top:=nr.Top+dy;
      3: begin nr.Right:=nr.Right+dx; nr.Top:=nr.Top+dy; end;
      4: nr.Right:=nr.Right+dx;
      5: begin nr.Right:=nr.Right+dx; nr.Bottom:=nr.Bottom+dy; end;
      6: nr.Bottom:=nr.Bottom+dy;
      7: begin nr.Left:=nr.Left+dx; nr.Bottom:=nr.Bottom+dy; end;
      8: nr.Left:=nr.Left+dx;
    end;
    FDragOff := Point(X, Y);
    if nr.Right-nr.Left < 40 then if FResize in [1,7,8] then nr.Left:=nr.Right-40 else nr.Right:=nr.Left+40;
    if nr.Bottom-nr.Top < 30 then if FResize in [1,2,3] then nr.Top:=nr.Bottom-30 else nr.Bottom:=nr.Top+30;
  end
  else Exit;

  if FDrag then
  begin
    if nr.Left < 0 then Types.OffsetRect(nr, -nr.Left, 0);
    if nr.Top < 0 then Types.OffsetRect(nr, 0, -nr.Top);
    if nr.Right > 1280 then Types.OffsetRect(nr, 1280 - nr.Right, 0);
    if nr.Bottom > 720 then Types.OffsetRect(nr, 0, 720 - nr.Bottom);
  end
  else
  begin
    if nr.Left < 0 then nr.Left := 0;
    if nr.Top < 0 then nr.Top := 0;
    if nr.Right > 1280 then nr.Right := 1280;
    if nr.Bottom > 720 then nr.Bottom := 720;
    if nr.Right-nr.Left < 40 then if FResize in [1,7,8] then nr.Left:=nr.Right-40 else nr.Right:=nr.Left+40;
    if nr.Bottom-nr.Top < 30 then if FResize in [1,2,3] then nr.Top:=nr.Bottom-30 else nr.Bottom:=nr.Top+30;
  end;
  oldW := FFormRect.Right - FFormRect.Left;
  oldH := FFormRect.Bottom - FFormRect.Top;
  if (not FDrag) and (FResize <> 0) then
    AjustarAnclajes(oldW, oldH, nr.Right - nr.Left, nr.Bottom - nr.Top);
  FFormRect := nr;
  Invalidate;
  if Assigned(FOnRectChange) then FOnRectChange(Self);
end;

procedure THojaDiseno.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  r: TRect;
  i: Integer;
begin
  inherited;
  if Button = mbMiddle then
  begin
    FPanning := False;
    Cursor := crDefault;
    Exit;
  end;
  if FRubber then
  begin
    FRubber := False;
    r.Left := FRubberStart.X;
    r.Right := FRubberEnd.X;
    if r.Left > r.Right then
    begin
      i := r.Left; r.Left := r.Right; r.Right := i;
    end;
    r.Top := FRubberStart.Y;
    r.Bottom := FRubberEnd.Y;
    if r.Top > r.Bottom then
    begin
      i := r.Top; r.Top := r.Bottom; r.Bottom := i;
    end;
    if (r.Right - r.Left >= 3) or (r.Bottom - r.Top >= 3) then
      SeleccionarRect(r, FRubberAdd)
    else if not FRubberAdd then
    begin
      LimpiarMarcas;
      FSelComp := -1;
      if Assigned(FOnSelChange) then FOnSelChange(Self);
      Invalidate;
    end;
    Repaint;
    Exit;
  end;
  FDrag := False; FResize := 0; FCompDrag := False; FCompResize := 0;
  FGuiaVCount := 0; FGuiaHCount := 0;
  Invalidate;
  Repaint;
end;

function THojaDiseno.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  delta: Integer;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if Result then Exit;
  delta := -WheelDelta div 120 * 40;
  if ssShift in Shift then
  begin
    if FHScroll <> nil then FHScroll.Position := FHScroll.Position + delta;
  end
  else
  begin
    if FVScroll <> nil then FVScroll.Position := FVScroll.Position + delta;
  end;
  DoScroll(nil);
  Result := True;
end;

end.
