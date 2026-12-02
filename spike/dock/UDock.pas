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

unit UDock;
{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, StdCtrls, ExtCtrls, UTema, UWidgets;

type
  TLado = (ldIzquierda, ldDerecha, ldAbajo);

const
  ANCHO_PLEGADO = 28;

type
  TGrip = class(TCustomControl)
  private
    FVertical: Boolean;
    FOnDown: TMouseEvent;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    property Vertical: Boolean read FVertical write FVertical;
    property OnDown: TMouseEvent read FOnDown write FOnDown;
  end;

  TZonaDock = class(TCustomControl)
  private
    FLado: TLado;
    FPlegada: Boolean;
    FBloqueada: Boolean;
    FTamano: Integer;
    FTitulo: string;
    FTextoBase: string;
    FPest: TPestanas;
    FContenido: TPanel;
    FLbl: TLabel;
    FOnHover: TNotifyEvent;
    FOnMover: TNotifyEvent;
    FOnPinChange: TNotifyEvent;
    procedure CambioPagina(Sender: TObject);
    function  AreaMover: TRect;
    function  AreaPin: TRect;
  protected
    procedure Paint; override;
    procedure MouseEnter; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Configurar(const ATitulo, ATexto: string; const APaginas: array of string);
    procedure Aplicar;
    procedure Refrescar;
    procedure AcoplarA(Destino: TWinControl);
    procedure Devolver;
    function  NombrePlegado: string;
    property Lado: TLado read FLado write FLado;
    property Plegada: Boolean read FPlegada write FPlegada;
    property Tamano: Integer read FTamano write FTamano;
    property Titulo: string read NombrePlegado;
    property Contenido: TPanel read FContenido;
    property Pestanas: TPestanas read FPest;
    property OnHover: TNotifyEvent read FOnHover write FOnHover;
    property OnMover: TNotifyEvent read FOnMover write FOnMover;
    property OnPinChange: TNotifyEvent read FOnPinChange write FOnPinChange;
    property Bloqueada: Boolean read FBloqueada write FBloqueada;
  end;

implementation

constructor TZonaDock.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  FLado := ldIzquierda;
  FTamano := 240;

  FPest := TPestanas.Create(Self);
  FPest.Parent := Self;
  FPest.OnCambio := CambioPagina;

  FContenido := TPanel.Create(Self);
  FContenido.Parent := Self;
  FContenido.BevelOuter := bvNone;
  FContenido.BevelInner := bvNone;
  FContenido.ParentBackground := False;

  FLbl := TLabel.Create(Self);
  FLbl.Parent := FContenido;
  FLbl.Align := alClient;
  FLbl.Layout := tlTop;
  FLbl.AutoSize := False;
  FLbl.WordWrap := True;
  FLbl.BorderSpacing.Left := 12;
  FLbl.BorderSpacing.Top := 10;
  FLbl.BorderSpacing.Right := 12;
end;

procedure TZonaDock.Configurar(const ATitulo, ATexto: string; const APaginas: array of string);
var
  i: Integer;
begin
  FTitulo := ATitulo;
  FTextoBase := ATexto;
  FPest.Paginas.Clear;
  for i := Low(APaginas) to High(APaginas) do
    FPest.Paginas.Add(APaginas[i]);
  FLbl.Caption := ATexto;
  Invalidate;
  FPest.Invalidate;
end;

procedure TZonaDock.CambioPagina(Sender: TObject);
begin
  if FPest.Paginas.Count = 0 then Exit;
  FLbl.Caption := FTextoBase + sLineBreak + sLineBreak +
                  'Pestana: ' + FPest.Paginas[FPest.Indice];
  if FPlegada then Invalidate;
end;

function TZonaDock.NombrePlegado: string;
begin
  if (FPest.Paginas.Count > 0) and (FPest.Indice >= 0) and (FPest.Indice < FPest.Paginas.Count) then
    Result := UpperCase(FPest.Paginas[FPest.Indice])
  else
    Result := UpperCase(FTitulo);
end;

function TZonaDock.AreaMover: TRect;
begin
  if FPlegada then
    Result := Rect(0,0,0,0)
  else
    Result := Rect(Width - 24, 0, Width, 30);
end;

function TZonaDock.AreaPin: TRect;
begin
  if FPlegada then
    Result := Rect(0,0,0,0)
  else
    Result := Rect(Width - 48, 0, Width - 24, 30);
end;

procedure TZonaDock.Paint;
var
  i, y, th, cx, cy: Integer;
  s: string;
  r: TRect;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.FillRect(ClientRect);
  if not FPlegada then
  begin
    { pin }
    r := AreaPin;
    if FBloqueada then
      Canvas.Brush.Color := TemaActual.Seleccion
    else
      Canvas.Brush.Color := TemaActual.PanelAlt;
    Canvas.FillRect(r);
    Canvas.Pen.Color := TemaActual.Borde;
    Canvas.MoveTo(r.Left, 4);
    Canvas.LineTo(r.Left, 26);
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Name := 'Segoe UI Emoji';
    Canvas.Font.Size := 9;
    Canvas.Font.Color := TemaActual.Texto;
    Canvas.TextOut(r.Left + 4, 5, '📌');
    Canvas.Font.Name := 'Segoe UI';
    Canvas.Font.Size := 9;
    Canvas.Brush.Style := bsSolid;

    { tres puntos para mover }
    r := AreaMover;
    Canvas.Brush.Color := TemaActual.PanelAlt;
    Canvas.FillRect(r);
    Canvas.Pen.Color := TemaActual.Borde;
    Canvas.MoveTo(r.Left, 4);
    Canvas.LineTo(r.Left, 26);
    Canvas.Brush.Color := TemaActual.TextoSuave;
    cx := r.Left + (r.Right - r.Left) div 2 - 1;
    for i := 0 to 2 do
    begin
      cy := 9 + i * 6;
      Canvas.FillRect(Rect(cx, cy, cx + 3, cy + 3));
    end;
    Exit;
  end;
  s := NombrePlegado;
  if s = '' then Exit;
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Color := TemaActual.TextoSuave;
  if FLado = ldAbajo then
  begin
    th := Canvas.TextHeight(s);
    Canvas.TextOut((Width - Canvas.TextWidth(s)) div 2, (Height - th) div 2, s);
  end
  else
  begin
    th := Canvas.TextHeight('Ag');
    y := (Height - Length(s) * th) div 2;
    for i := 1 to Length(s) do
    begin
      Canvas.TextOut((Width - Canvas.TextWidth(s[i])) div 2, y, s[i]);
      Inc(y, th);
    end;
  end;
end;

procedure TZonaDock.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and (not FPlegada) then
  begin
    if PtInRect(AreaPin, Point(X, Y)) then
    begin
      FBloqueada := not FBloqueada;
      if FBloqueada and FPlegada then FPlegada := False;
      Invalidate;
      if Assigned(FOnPinChange) then FOnPinChange(Self);
      Exit;
    end;
    if PtInRect(AreaMover, Point(X, Y)) then
      if Assigned(FOnMover) then FOnMover(Self);
  end;
end;

procedure TZonaDock.Aplicar;
begin
  if FPest.Parent = Self then
  begin
    FPest.Visible := not FPlegada;
    FPest.SetBounds(0, 0, Width - 48, 30);
  end;
  if FContenido.Parent = Self then
  begin
    FContenido.Visible := not FPlegada;
    FContenido.SetBounds(0, 30, Width, Height - 30);
  end;
  Invalidate;
end;

procedure TZonaDock.AcoplarA(Destino: TWinControl);
begin
  FPest.Parent := Destino;
  FContenido.Parent := Destino;
  FPest.Visible := True;
  FContenido.Visible := True;
  FPest.SetBounds(0, 0, Destino.ClientWidth - 48, 30);
  FContenido.SetBounds(0, 30, Destino.ClientWidth, Destino.ClientHeight - 30);
  FPest.BringToFront;
end;

procedure TZonaDock.Devolver;
begin
  FPest.Parent := Self;
  FContenido.Parent := Self;
  Aplicar;
end;

procedure TZonaDock.MouseEnter;
begin
  inherited MouseEnter;
  if Assigned(FOnHover) then FOnHover(Self);
end;

procedure TZonaDock.Refrescar;
begin
  FContenido.Color := TemaActual.Panel;
  FLbl.Font.Color := TemaActual.Texto;
  Invalidate;
  FPest.Invalidate;
  FContenido.Invalidate;
end;

constructor TGrip.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Cursor := crHSplit;
end;

procedure TGrip.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Assigned(FOnDown) then FOnDown(Self, Button, Shift, X, Y);
end;

procedure TGrip.Paint;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := TemaActual.Panel;
  Canvas.FillRect(ClientRect);
  Canvas.Pen.Color := TemaActual.Borde;
  if FVertical then
  begin
    Canvas.MoveTo(Width div 2, 0);
    Canvas.LineTo(Width div 2, Height);
  end
  else
  begin
    Canvas.MoveTo(0, Height div 2);
    Canvas.LineTo(Width, Height div 2);
  end;
end;

end.
