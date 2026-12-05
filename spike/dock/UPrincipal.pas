{ Desart Pascal IDE
  Copyright (C) 2026 DESART0115

  This program is free software: you can redistribute it and/or modify
  it under the termas of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see <https://www.gnu.org/licenses/>.
}

unit UPrincipal;
{$mode delphi}{$H+}{$CODEPAGE UTF8}

interface

uses
  Classes, SysUtils, Types, Contnrs, LCLType, Graphics, Controls, Forms, ExtCtrls, StdCtrls,
  Buttons, Menus, IniFiles, Spin, Dialogs, Process, SynEdit, SynGutterLineNumber, SynEditTypes, SynEditMarks, LCLProc,
  ValEdit, Grids, CheckLst, TypInfo,
  UTema, UWidgets, UDock, UEditor, UDocumento, UTraza, UInstrumentar, UDepurador;

type
  TModoResize = (rNinguno, rIzq, rIzqMid, rDer, rDerMid, rAbajo, rAbW1, rAbW2, rSepIzq1, rSepIzq2, rSepDer1, rSepDer2);

const
  { menu: archivo }
  mNuevo = 1;  mAbrir = 2;  mGuardar = 3;  mGuardarComo = 4;  mSalir = 5;
  mNuevoProyecto = 6;  mAbrirProyecto = 7;  mGuardarProyecto = 8;
  { menu: ver }
  mCodigo = 11;  mFormulario = 12;  mPlegar = 13;  mEnfoque = 14;
  { menu: proyecto }
  mCompilar = 21;  mEjecutar = 22;  mCompilarEjecutar = 23;  mOpciones = 24;
  { menu: ejecutar }
  mDetener = 31;  mPaso = 32;  mEntrar = 33;  mEvaluar = 34;
  { menu: herramientas }
  mConfig = 41;  mEditorTemas = 42;  mGenForm = 43;
  { menu: ayuda }
  mDocs = 51;  mAcerca = 52;
  { temas y modos: 100+ y 200+ }

type
  TFormPrincipal = class(TForm)
  private
    FBarra, FPaleta, FContexto: TPanel;
    FPaletaTabs: TPestanas;
    FCompBtns: array[0..11] of TSpeedButton;
    FTitulo, FCtxLbl: TLabel;
    FBtAyuda, FBtEjecutar, FBtCompilar, FBtDetener, FBtExportar: TSpeedButton;
    FDesTema, FDesModo, FDesSesion, FDesComp: TDesplegable;
    FBtGuardarSesion: TSpeedButton;

    FNotas: TMemo;
    FTodoPanel: TPanel;
    FTodoBar: TPanel;
    FTodoList: TCheckListBox;
    FTodoEdit: TEdit;
    FTodoBtnAdd: TButton;
    FTodoBtnDel: TButton;
    FConsola, FTrazas, FMensajes: TMemo;
    FMensajesBuf: string;
    FDiag: TListBox;
    FProc: TProcess;
    FSalidaUltima: string;
    FExeSalida, FDirProyecto: string;
    FFpcRuta, FGdbRuta: string;
    FProyectoArchivo: string;
    FTraceTextoEdit: TEdit;
    FTraceExprEdit: TEdit;
    FTraceVarList: TListBox;
    FTraceValorSpin: TSpinEdit;
    FTraceNivelCombo: TComboBox;
    FTraceChkFechaHora, FTraceChkProc, FTraceChkActiva: TCheckBox;
    FTraceDoc: TDocumento;
    FTraceLinea: Integer;
    FMenuEditor: TPopupMenu;
    FMenuLinea: Integer;
    FCompilado: Boolean;
    FModoBuild: Integer;
  FDepurar: Boolean;
    FDepurando: Boolean;
    FDepurador: TDepuradorGDB;
    FDebugFin: Boolean;
    FPasoAuto: Boolean;
    FPasoIntentos: Integer;
    FUltimoFueBreakpoint: Boolean;
    FSenalPendiente: Boolean;
    FUltimaUbicacion: string;
    FMapaLineas: TStringList;
    FLineaDebug: Integer;
    FArchivo: string;
    FModificado: Boolean;
    FPanelColoc: TPanel;
    FColocRect: TRect;
    FColocDrag: Boolean;
    FColocDragOff: TPoint;
    FColocResize: Integer;
    FColocCentrado: Boolean;
    FColocSpin: array[0..3] of TSpinEdit;
    FColocLbl: array[0..3] of TLabel;
    FChkColocCentrado: TCheckBox;
    FChkFormCentrado: TCheckBox;
    FLblZoom: TLabel;
    FLblSesionBar, FLblCompBar, FLblTemaBar, FLblModoBar: TLabel;
    FZoomSpin: TSpinEdit;

    FZonaIzq1Sup, FZonaIzq1Inf, FZonaIzq2Sup, FZonaIzq2Inf: TZonaDock;
    FZonaDer1Sup, FZonaDer1Inf, FZonaDer2Sup, FZonaDer2Inf: TZonaDock;
    FZonaAbajoIzq, FZonaAbajoCen, FZonaAbajoDer: TZonaDock;
    FGIzq, FGIzqMid, FGDEr, FGDerMid, FGAbajo, FGAbW1, FGAbW2: TGrip;
    FGSepIzq1, FGSepIzq2, FGSepDer1, FGSepDer2: TGrip;
    FAbW1, FAbW2: Integer;
    FSplitIzq1, FSplitIzq2, FSplitDer1, FSplitDer2: Integer;
    FFlyout, FMarco: TPanel;
    FFlyoutZona: TZonaDock;

    FCentro, FBarraTabs, FBarraDoc, FBarraSub, FArea, FBarraDer, FSepDoc: TPanel;
    FPestArchivos: TPestanas;
    FPestDoc: TPestanas;
    FDocumentos: TObjectList;
    FActivo: Integer;
    FCambiandoDoc: Boolean;
    FDesIrProc, FDesIrComp: TDesplegable;
    FLblHerr: TLabel;
    FChkLineas: TCheckBox;
    FLblIrLinea: TLabel;
    FSpinLinea: TSpinEdit;
    FPropLbl: array[0..5] of TLabel;
    FPropEdt: array[0..1] of TEdit;
    FPropLblTexto: TLabel;
    FPropEdtTexto: TEdit;
    FPropBtnItems: TBotonTema;
    FPropChkMarcado: TCheckBox;
    FInspector: TValueListEditor;
    FInspectorColapsados: TStringList;
    FEventosLista: TListBox;
    FActualizandoInspector: Boolean;
    FPropSpin: array[2..5] of TSpinEdit;
    FEditor: TSynEdit;
    FHoja: THojaDiseno;
    FBtnsDer: array[0..3] of TSpeedButton;
    FBtnsDoc: array[0..1] of TSpeedButton;
    FBtnsSub: array[0..1] of TSpeedButton;
    FEstado: TBarraEstado;

    FTimer: TTimer;
    FMenu: TMainMenu;
    FMenuMover: TPopupMenu;
    FZonaMover: TZonaDock;
    FMoveCombo: TDesplegable;
    FMenuTemas: array[0..4] of TMenuItem;
    FMenuModos: array[0..2] of TMenuItem;

    FEnfoque: Boolean;
    FTemaIdx, FModo, FDoc: Integer;
    FResize: TModoResize;
    FAbrirArchivos: TStringList;

    procedure Construir;
    procedure CrearMenu;
    function  MenuRaiz(const Texto: string): TMenuItem;
    function  MenuItem(Padre: TMenuItem; const Texto: string; Tag: Integer;
      const Atajo: string = ''; AutoCheck: Boolean = False): TMenuItem;
    procedure Separador(Padre: TMenuItem);
    procedure ActualizarChecksMenu;

    procedure Recalcular;
    procedure AplicarTema;
    procedure FijarTema(Index: Integer);
    procedure AplicarModo(M: Integer; Guardar: Boolean = True);
    procedure SetPlegada(Valor: Boolean);
    procedure MostrarDocumento(Index: Integer);
    procedure ActualizarNavegacion;
    function  DocumentoActual: TDocumento;
    function  DocumentoDeEditor(E: TSynEdit): TDocumento;
    function  NuevoDocumento(ConForm: Boolean; const Texto, Nombre: string;
      const ARect: TRect): Integer;
    procedure ActivarDocumento(Index: Integer);
    procedure CerrarDocumento(Index: Integer);
    function  AbrirRuta(const Ruta: string): Integer;
    procedure RestaurarArchivos;
    function  GuardarTodos: Boolean;
    procedure RefrescarPestanasArchivos;
    procedure RefrescarPestanasVista;
    procedure SincronizarFormulario;

    function  NuevoBoton(P: TWinControl; const S: string; Ancho: Integer = 90): TBotonTema;
    function  NuevoSpeed(P: TWinControl; const Simbolo, Pista, Fuente: string; Tam: Integer = 10): TSpeedButton;
    procedure DoMenu(Sender: TObject);
    procedure Accion(const Nombre: string);
    procedure DoTema(Sender: TObject);
    procedure DoModo(Sender: TObject);
    procedure DoSesionCambio(Sender: TObject);
    procedure DoGuardarSesion(Sender: TObject);
    procedure DoAbajoTab(Sender: TObject);
    procedure ActualizarAbajo;
    procedure ActualizarDer;
    procedure DoDerTab(Sender: TObject);
    procedure DoHojaRectChange(Sender: TObject);
    procedure DoHojaSelChange(Sender: TObject);
    procedure RefrescarInspectorLateral;
    procedure DoInspectorEdit(Sender: TObject);
    procedure DoInspectorValidate(Sender: TObject; ACol, ARow: Longint; const KeyName, KeyValue: string);
    procedure DoInspectorDblClick(Sender: TObject);
    procedure DoEventoDblClick(Sender: TObject);
    procedure DoInspectorButton(Sender: TObject; ACol, ARow: Integer);
    procedure DoPropChange(Sender: TObject);
    procedure DoTodoAgregar(Sender: TObject);
    procedure DoTodoQuitar(Sender: TObject);
    procedure DoTodoKeyPress(Sender: TObject; var Key: char);
    procedure DoEditarItems(Sender: TObject);
    procedure DoCentradoChange(Sender: TObject);
    procedure DoZoomChange(Sender: TObject);
    procedure ColocPaint(Sender: TObject);
    procedure ColocMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ColocMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ColocMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure DoPaleta(Sender: TObject);
    procedure DoPaletaTab(Sender: TObject);
    procedure DoEjecutar(Sender: TObject);
    procedure DoCompilar(Sender: TObject);
    procedure DoCompilarModo(Sender: TObject);
    procedure DoDetener(Sender: TObject);
    procedure DoAyuda(Sender: TObject);
    procedure DoExportarTrazas(Sender: TObject);
    procedure DoDiagDblClick(Sender: TObject);
    procedure DoNuevo(Sender: TObject);
    procedure DoAbrir(Sender: TObject);
    procedure DoNuevoProyecto(Sender: TObject);
    procedure DoAbrirProyecto(Sender: TObject);
    procedure DoGuardarProyecto(Sender: TObject);
    procedure AbrirArchivoProyecto(const Ruta: string);
    procedure DoGuardar(Sender: TObject);
    procedure DoGuardarComo(Sender: TObject);
    procedure GuardarEn(const Ruta: string);
    procedure ActualizarUnidad;
    procedure EscribirConsola(const S: string);
    procedure LimpiarDiagnostico;
    procedure ParsearDiagnostico(const Salida: string);
    procedure LeerSalidaProceso;
    procedure LeerSalidaDepurador;
    procedure MostrarLocales(Linea: Integer);
    procedure IniciarPaso(const Cmd: string);
    procedure DoPasoDebug;
    procedure DoEntrarDebug;
    procedure DoEvaluarExpresion;
    procedure FinPasoAuto;
    function  RutaFPC: string;
    function  RutaGDB: string;
    function  TraducirError(const S: string): string;
    function  EjecutarProceso(const Exe: string; const Args: array of string;
      out Salida: string; out Codigo: Integer): Boolean;
    function  IniciarDepurador: Boolean;
    function  LineaDeBreak(const Salida: string): Integer;
    function  LineaDeParada(const S: string): Integer;
    function  InstrumentarFuente(const Src: string; Doc: TDocumento): string;
    function  CompilarProyecto: Boolean;
    procedure DoCambioDoc(Sender: TObject);
    procedure DoCambioArchivo(Sender: TObject);
    procedure DoCerrarDoc(Sender: TObject);
    procedure DoGutterClick(Sender: TObject; X, Y, Line: integer; mark: TSynEditMark);
    procedure EditorSpecialLine(Sender: TObject; Line: integer; var Special: boolean; var FG, BG: TColor);
    procedure DoTraceAddVar(Sender: TObject);
    procedure DoTraceAddAllVars(Sender: TObject);
    function  MostrarSistemaTrazas(ALinea: Integer): Boolean;
    procedure RefrescarMarcasDocumento(d: TDocumento);
    procedure DoEditorPopup(Sender: TObject);
    procedure DoAlternarBreakpoint(Sender: TObject);
    procedure DoEditarSistemaTrazas(Sender: TObject);
    procedure DoAgregarTraza(Sender: TObject);
    procedure DoQuitarTrazasMenu(Sender: TObject);
    procedure DetectarVariables(E: TSynEdit; Linea: Integer; Lista: TStringList);
    procedure AgregarMensaje(const S: string);
    procedure ProcesarSalidaTexto(const S: string);
    function  LineaDeRaton(E: TSynEdit): Integer;
    procedure DoIrProc(Sender: TObject);
    procedure DoIrComp(Sender: TObject);
    procedure DoLineasClick(Sender: TObject);
    procedure DoIrLinea(Sender: TObject);
    procedure DoSpinEnter(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditorStatus(Sender: TObject; Changes: TSynStatusChanges);
    procedure EditorChange(Sender: TObject);
    procedure IrA(const Nombre: string);
    procedure AcercaDe;
    procedure MostrarOpcionesProyecto;
    procedure MostrarConfigEntorno;
    procedure GenerarCodigoFormulario;
    procedure DoModalOk(Sender: TObject);

    procedure MostrarFlyout(Z: TZonaDock);
    procedure OcultarFlyout;
    procedure UbicarFlyout(Z: TZonaDock);
    procedure TimerTick(Sender: TObject);
    function  RatonEn(C: TControl): Boolean;
    function  ZonaBajoRaton: TZonaDock;
    procedure DoMoverClick(Sender: TObject);
    procedure DoMoverOpcion(Sender: TObject);
    procedure DoPinChange(Sender: TObject);
    procedure PonerGlyph(B: TSpeedButton; const Simbolo, Pista: string; AColor: TColor);
    procedure DoGripDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);

    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose2(Sender: TObject; var Action: TCloseAction);
    procedure AplicarArranque;

    function  DirDatos: string;
    function  RutaConfigGlobal: string;
    procedure CargarConfigGlobal;
    function  RutaSistemaDoc(const ADoc: TDocumento): string;
    procedure CargarLayout;
    procedure GuardarLayout;
    procedure CargarProyecto;
    procedure GuardarProyecto;
    procedure CargarListaSesiones;
    procedure GuardarSesionComo;
    procedure CargarSesionNombre(const Nombre: string);
    procedure Log(const S: string);
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
    destructor Destroy; override;
  end;

var
  FormPrincipal: TFormPrincipal;

implementation

{$I version.inc}

function EstadoBoton(VK: Integer): SmallInt; external 'user32' name 'GetKeyState';
procedure Dormir(ms: LongWord); stdcall; external 'kernel32' name 'Sleep';
function TraerAlFrente(h: THandle): Boolean; external 'user32' name 'SetForegroundWindow';
function EsVentanaVisible(h: THandle): Boolean; external 'user32' name 'IsWindowVisible';
function RectVentana(h: THandle; var r: TRect): Boolean; external 'user32' name 'GetWindowRect';

constructor TFormPrincipal.CreateNew(AOwner: TComponent; Num: Integer);
begin
  inherited CreateNew(AOwner, Num);
  OnCreate := FormCreate;
  OnResize := FormResize;
  OnKeyDown := FormKeyDown;
  OnClose := FormClose2;
end;

destructor TFormPrincipal.Destroy;
begin
  if FDepurador <> nil then FreeAndNil(FDepurador);
  if FMapaLineas <> nil then FreeAndNil(FMapaLineas);
  if FDocumentos <> nil then
    FreeAndNil(FDocumentos);
  inherited Destroy;
end;

procedure TFormPrincipal.Log(const S: string);
var
  f: TextFile;
  ruta: string;
begin
  ruta := GetTempDir(False) + 'desart_spike.log';
  AssignFile(f, ruta);
  if FileExists(ruta) then Append(f) else Rewrite(f);
  try
    WriteLn(f, S);
  finally
    CloseFile(f);
  end;
end;

{ ------------------------------------------------------------------ arranque }

procedure TFormPrincipal.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  for i := 1 to ParamCount do
    if LowerCase(ParamStr(i)) = '/reset' then
      DeleteFile(IncludeTrailingPathDelimiter(DirDatos) + 'layout.ini');
  CargarTemas;
  FTemaIdx := 0;
  FModo := 0;
  FDoc := 0;
  Caption := 'Desart ' + DESART_VERSION;
  SetBounds(100, 60, 1240, 800);
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  DoubleBuffered := True;
  KeyPreview := True;
  Constraints.MinWidth := 760;
  Constraints.MinHeight := 520;
  FMapaLineas := TStringList.Create;
  FLineaDebug := 0;

  Construir;
  CrearMenu;
  FResize := rNinguno;

  CargarLayout;
  CargarListaSesiones;
  AplicarArranque;
  for i := 0 to FAbrirArchivos.Count - 1 do
    AbrirRuta(FAbrirArchivos[i]);
  Log('DBG docs=' + FDocumentos.Count.ToString + ' activo=' + FActivo.ToString);

  TemaActual := Temas[FTemaIdx];
  AplicarTema;
  AplicarModo(FModo, False);
  MostrarDocumento(0);
  EditorStatus(FEditor, []);
  ActualizarChecksMenu;
  Log(Format('DBG doc=%d ctx.vis=%d ctx.h=%d pal.h=%d est.y=%d est.h=%d sub.y=%d area.y=%d',
    [FDoc, Ord(FContexto.Visible), FContexto.Height, FPaleta.Height,
     FEstado.Top, FEstado.Height, FBarraSub.Top, FArea.Top]));
end;

procedure TFormPrincipal.AplicarArranque;
var
  i: Integer;
  s: string;
begin
  CargarConfigGlobal;
  i := 1;
  while i <= ParamCount do
  begin
    s := LowerCase(ParamStr(i));
    if s = '/abrir' then
    begin
      if (i + 1 <= ParamCount) and (ParamStr(i + 1) <> '') then
      begin
        FAbrirArchivos.Add(ParamStr(i + 1));
        i := i + 2;
      end
      else
        i := i + 1;
    end
    else
    begin
      if s = '/plegado' then FModo := 1
      else if s = '/enfoque' then FModo := 2
      else if s = '/tema1' then FTemaIdx := 1
      else if s = '/tema2' then FTemaIdx := 2
      else if s = '/tema3' then FTemaIdx := 3
      else if s = '/tema4' then FTemaIdx := 4
      else if s = '/activo' then TraerAlFrente(Handle)
      else if s = '/reset' then
        DeleteFile(IncludeTrailingPathDelimiter(DirDatos) + 'layout.ini');
      i := i + 1;
    end;
  end;
end;

procedure TFormPrincipal.DoExportarTrazas(Sender: TObject);
var
  sl: TStringList;
  ruta: string;
begin
  if FTrazas = nil then Exit;
  sl := TStringList.Create;
  try
    sl.Text := FTrazas.Lines.Text;
    ruta := IncludeTrailingPathDelimiter(DirDatos) + 'Trazas_Export_' +
      FormatDateTime('yyyyMMdd_HHmm', Now) + '.txt';
    sl.SaveToFile(ruta);
    if FEstado <> nil then FEstado.Poner(4, 'Detalles: trazas exportadas a ' + ruta);
  finally
    sl.Free;
  end;
end;

{ --------------------------------------------------------------------- cromo }

function TFormPrincipal.NuevoBoton(P: TWinControl; const S: string;
  Ancho: Integer): TBotonTema;
begin
  Result := TBotonTema.Create(Self);
  Result.Parent := P;
  Result.Caption := S;
  Result.SetBounds(0, 0, Ancho, 26);
end;

function TFormPrincipal.NuevoSpeed(P: TWinControl; const Simbolo, Pista, Fuente: string; Tam: Integer): TSpeedButton;
begin
  Result := TSpeedButton.Create(Self);
  Result.Parent := P;
  Result.Caption := Simbolo;
  Result.Hint := Pista;
  Result.ShowHint := True;
  Result.Flat := True;
  Result.Font.Name := Fuente;
  Result.Font.Size := Tam;
  Result.Spacing := 0;
  Result.Margin := 0;
end;

procedure TFormPrincipal.Construir;
var
  i: Integer;
  w: Integer;
  mi: TMenuItem;
begin
  { barra superior: programa + ejecutar/compilar + tema/modo }
  FBarra := TPanel.Create(Self);
  FBarra.Parent := Self;
  FBarra.BevelOuter := bvNone;
  FBarra.ParentBackground := False;

  FTitulo := TLabel.Create(Self);
  FTitulo.Parent := FBarra;
  FTitulo.Caption := 'DESART';
  FTitulo.Font.Style := [fsBold];
  FTitulo.Font.Size := 11;
  FTitulo.SetBounds(14, 9, 90, 20);

  FBtAyuda := NuevoSpeed(FBarra, '?', 'Ayuda (F1)', 'Segoe UI', 10);
  FBtAyuda.Left := 9999;
  FBtAyuda.OnClick := DoAyuda;
  FBtEjecutar := NuevoSpeed(FBarra, '>', 'Ejecutar (F9)', 'Segoe UI', 10);
  FBtCompilar := NuevoSpeed(FBarra, 'C', 'Compilar (Ctrl+F9)', 'Segoe UI', 10);
  FBtDetener  := NuevoSpeed(FBarra, 'X', 'Detener', 'Segoe UI', 10);
  FBtEjecutar.OnClick := DoEjecutar;
  FBtCompilar.OnClick := DoCompilar;
  FBtDetener.OnClick  := DoDetener;
  FBtExportar := NuevoSpeed(FBarra, 'Exportar trazas', 'Exportar trazas', 'Segoe UI', 9);
  FBtExportar.SetBounds(214, 5, 96, 26);
  FBtExportar.OnClick := DoExportarTrazas;

  FDesTema := TDesplegable.Create(Self);
  FDesTema.Parent := FBarra;
  FDesTema.Caption := 'Tema';
  FDesTema.ConMuestra := True;
  FDesTema.OnCambio := DoTema;
  FDesTema.Hint := 'Tema visual de la interfaz';
  FDesTema.ShowHint := True;
  for i := 0 to 4 do
    FDesTema.Items.Add(Temas[i].Nombre);
  FDesTema.ItemIndex := FTemaIdx;
  FLblTemaBar := TLabel.Create(Self); FLblTemaBar.Parent := FBarra; FLblTemaBar.Caption := 'Estilo'; FLblTemaBar.AutoSize := False; FLblTemaBar.Transparent := True;

  FDesModo := TDesplegable.Create(Self);
  FDesModo.Parent := FBarra;
  FDesModo.Caption := 'Modo';
  FDesModo.OnCambio := DoModo;
  FDesModo.Hint := 'Modo de trabajo: Normal, Plegado o Enfoque';
  FDesModo.ShowHint := True;
  FDesModo.Items.Add('Normal');
  FDesModo.Items.Add('Plegado');
  FDesModo.Items.Add('Enfoque');
  FDesModo.ItemIndex := FModo;
  FLblModoBar := TLabel.Create(Self); FLblModoBar.Parent := FBarra; FLblModoBar.Caption := 'Modo de trabajo'; FLblModoBar.AutoSize := False; FLblModoBar.Transparent := True;

  FDesSesion := TDesplegable.Create(Self);
  FDesSesion.Parent := FBarra;
  FDesSesion.Caption := 'Sesion';
  FDesSesion.OnCambio := DoSesionCambio;
  FDesSesion.Hint := 'Sesion de trabajo guardada';
  FDesSesion.ShowHint := True;
  FLblSesionBar := TLabel.Create(Self); FLblSesionBar.Parent := FBarra; FLblSesionBar.Caption := 'Sesion'; FLblSesionBar.AutoSize := False; FLblSesionBar.Transparent := True;
  FBtGuardarSesion := NuevoSpeed(FBarra, 'S', 'Guardar sesion', 'Segoe UI', 10);
  FBtGuardarSesion.OnClick := DoGuardarSesion;

  FDesComp := TDesplegable.Create(Self);
  FDesComp.Parent := FBarra;
  FDesComp.Caption := 'Compilar';
  FDesComp.OnCambio := DoCompilarModo;
  FDesComp.Hint := 'Debug: -Mdelphi -gl -vw' + LineEnding + '  Info de depuracion, sin optimizacion, avisos.' + LineEnding + 'Release: -Mdelphi -CX -XX -Xs' + LineEnding + '  Smartlink, strip, sin simbolos de depuracion.';
  FDesComp.ShowHint := True;
  FDesComp.Items.Add('Debug');
  FDesComp.Items.Add('Release');
  FDesComp.ItemIndex := FModoBuild;
  FDesComp.Visible := Width >= 1060;
  FDesComp.SetBounds(0, 0, 92, 26);
  FLblCompBar := TLabel.Create(Self); FLblCompBar.Parent := FBarra; FLblCompBar.Caption := 'Constructor'; FLblCompBar.AutoSize := False; FLblCompBar.Transparent := True;

  { barra de componentes }
  FPaleta := TPanel.Create(Self);
  FPaleta.Parent := Self;
  FPaleta.BevelOuter := bvNone;
  FPaleta.ParentBackground := False;

  FPaletaTabs := TPestanas.Create(Self);
  FPaletaTabs.Parent := FPaleta;
  FPaletaTabs.Paginas.Add('Standard');
  FPaletaTabs.Paginas.Add('Additional');
  FPaletaTabs.Paginas.Add('Common Controls');
  FPaletaTabs.Paginas.Add('Dialogs');
  FPaletaTabs.Paginas.Add('Menus');
  FPaletaTabs.Paginas.Add('System');
  FPaletaTabs.OnCambio := DoPaletaTab;

  FCompBtns[0] := TSpeedButton.Create(Self); FCompBtns[0].Parent := FPaleta; FCompBtns[0].OnClick := DoPaleta;
  FCompBtns[1] := TSpeedButton.Create(Self); FCompBtns[1].Parent := FPaleta; FCompBtns[1].OnClick := DoPaleta;
  FCompBtns[2] := TSpeedButton.Create(Self); FCompBtns[2].Parent := FPaleta; FCompBtns[2].OnClick := DoPaleta;
  FCompBtns[3] := TSpeedButton.Create(Self); FCompBtns[3].Parent := FPaleta; FCompBtns[3].OnClick := DoPaleta;
  FCompBtns[4] := TSpeedButton.Create(Self); FCompBtns[4].Parent := FPaleta; FCompBtns[4].OnClick := DoPaleta;
  FCompBtns[5] := TSpeedButton.Create(Self); FCompBtns[5].Parent := FPaleta; FCompBtns[5].OnClick := DoPaleta;
  FCompBtns[6] := TSpeedButton.Create(Self); FCompBtns[6].Parent := FPaleta; FCompBtns[6].OnClick := DoPaleta;
  FCompBtns[7] := TSpeedButton.Create(Self); FCompBtns[7].Parent := FPaleta; FCompBtns[7].OnClick := DoPaleta;
  FCompBtns[8] := TSpeedButton.Create(Self); FCompBtns[8].Parent := FPaleta; FCompBtns[8].OnClick := DoPaleta;
  FCompBtns[9] := TSpeedButton.Create(Self); FCompBtns[9].Parent := FPaleta; FCompBtns[9].OnClick := DoPaleta;
  FCompBtns[10] := TSpeedButton.Create(Self); FCompBtns[10].Parent := FPaleta; FCompBtns[10].OnClick := DoPaleta;
  FCompBtns[11] := TSpeedButton.Create(Self); FCompBtns[11].Parent := FPaleta; FCompBtns[11].OnClick := DoPaleta;
  DoPaletaTab(nil);

  { fila contextual (segunda del panel superior) }
  FContexto := TPanel.Create(Self);
  FContexto.Parent := Self;
  FContexto.BevelOuter := bvNone;
  FContexto.ParentBackground := False;
  FContexto.Visible := False;

  FCtxLbl := TLabel.Create(Self);
  FCtxLbl.Parent := FContexto;
  FCtxLbl.Caption := 'Selecciona un componente en el formulario para editar aqui sus propiedades basicas';
  FCtxLbl.AutoSize := False;
  FCtxLbl.SetBounds(10, 7, 700, 18);

  { centro }
  FCentro := TPanel.Create(Self);
  FCentro.Parent := Self;
  FCentro.BevelOuter := bvNone;
  FCentro.ParentBackground := False;
  FContexto.Parent := FCentro;

  FBarraTabs := TPanel.Create(Self);
  FBarraTabs.Parent := FCentro;
  FBarraTabs.BevelOuter := bvNone;
  FBarraTabs.ParentBackground := False;

  FPestArchivos := TPestanas.Create(Self);
  FPestArchivos.Parent := FBarraTabs;
  FPestArchivos.OnCambio := DoCambioArchivo;

  FBarraDoc := TPanel.Create(Self);
  FBarraDoc.Parent := FCentro;
  FBarraDoc.BevelOuter := bvNone;
  FBarraDoc.ParentBackground := False;

  FPestDoc := TPestanas.Create(Self);
  FPestDoc.Parent := FBarraDoc;
  FPestDoc.Paginas.Add('Codigo');
  FPestDoc.Paginas.Add('Formulario');
  FPestDoc.OnCambio := DoCambioDoc;

  FLblHerr := TLabel.Create(Self);
  FLblHerr.Parent := FBarraDoc;
  FLblHerr.Caption := 'Herramientas bisicas';
  FLblHerr.AutoSize := False;

  FLblZoom := TLabel.Create(Self); FLblZoom.Parent := FBarraDoc; FLblZoom.Caption := 'Zoom'; FLblZoom.AutoSize := False; FLblZoom.Visible := False;
  FZoomSpin := TSpinEdit.Create(Self); FZoomSpin.Parent := FBarraDoc; FZoomSpin.MinValue := 50; FZoomSpin.MaxValue := 200; FZoomSpin.Value := 100; FZoomSpin.OnChange := DoZoomChange; FZoomSpin.OnKeyDown := DoSpinEnter; FZoomSpin.Visible := False;

  FChkLineas := TCheckBox.Create(Self);
  FChkLineas.Parent := FBarraDoc;
  FChkLineas.Caption := 'Ver lineas';
  FChkLineas.Checked := True;
  FChkLineas.OnClick := DoLineasClick;

  FLblIrLinea := TLabel.Create(Self);
  FLblIrLinea.Parent := FBarraDoc;
  FLblIrLinea.Caption := 'Ir a linea';
  FLblIrLinea.AutoSize := False;

  FSpinLinea := TSpinEdit.Create(Self);
  FSpinLinea.Parent := FBarraDoc;
  FSpinLinea.MinValue := 1;
  FSpinLinea.MaxValue := 999999;
  FSpinLinea.Value := 1;
  FSpinLinea.OnKeyDown := DoSpinEnter;

  FBtnsDoc[0] := NuevoSpeed(FBarraDoc, '+', 'Nuevo archivo', 'Segoe UI Symbol', 10);
  FBtnsDoc[1] := NuevoSpeed(FBarraDoc, '', 'Cerrar archivo', 'Segoe UI Symbol', 10);
  FBtnsDoc[0].OnClick := DoNuevo;
  FBtnsDoc[1].OnClick := DoCerrarDoc;

  FBarraSub := TPanel.Create(Self);
  FBarraSub.Parent := FCentro;
  FBarraSub.BevelOuter := bvNone;
  FBarraSub.ParentBackground := False;

  FSepDoc := TPanel.Create(Self);
  FSepDoc.Parent := FCentro;
  FSepDoc.BevelOuter := bvNone;
  FSepDoc.ParentBackground := False;

  FDesIrProc := TDesplegable.Create(Self);
  FDesIrProc.Parent := FBarraSub;
  FDesIrProc.Caption := 'Ir a procedimiento';
  FDesIrProc.OnCambio := DoIrProc;

  FDesIrComp := TDesplegable.Create(Self);
  FDesIrComp.Parent := FBarraSub;
  FDesIrComp.Caption := 'Ir a componente';
  FDesIrComp.OnCambio := DoIrComp;

  FBtnsSub[0] := NuevoSpeed(FBarraSub, '<', 'Anterior', 'Segoe UI Symbol', 9);
  FBtnsSub[1] := NuevoSpeed(FBarraSub, '>', 'Siguiente', 'Segoe UI Symbol', 9);

  FPropLbl[0] := TLabel.Create(Self); FPropLbl[0].Parent := FBarraSub; FPropLbl[0].Caption := 'Nombre';
  FPropLbl[1] := TLabel.Create(Self); FPropLbl[1].Parent := FBarraSub; FPropLbl[1].Caption := 'Caption';
  FPropLbl[2] := TLabel.Create(Self); FPropLbl[2].Parent := FBarraSub; FPropLbl[2].Caption := 'Izq';
  FPropLbl[3] := TLabel.Create(Self); FPropLbl[3].Parent := FBarraSub; FPropLbl[3].Caption := 'Arr';
  FPropLbl[4] := TLabel.Create(Self); FPropLbl[4].Parent := FBarraSub; FPropLbl[4].Caption := 'Ancho';
  FPropLbl[5] := TLabel.Create(Self); FPropLbl[5].Parent := FBarraSub; FPropLbl[5].Caption := 'Alto';
  FPropEdt[0] := TEdit.Create(Self); FPropEdt[0].Parent := FBarraSub; FPropEdt[0].Text := 'Formulario1'; FPropEdt[0].OnChange := DoPropChange;
  FPropEdt[1] := TEdit.Create(Self); FPropEdt[1].Parent := FBarraSub; FPropEdt[1].Text := 'Formulario1'; FPropEdt[1].OnChange := DoPropChange;
  FPropSpin[2] := TSpinEdit.Create(Self); FPropSpin[2].Parent := FBarraSub; FPropSpin[2].MinValue := -9999; FPropSpin[2].MaxValue := 9999; FPropSpin[2].Value := 0; FPropSpin[2].OnKeyDown := DoSpinEnter; FPropSpin[2].OnChange := DoPropChange;
  FPropSpin[3] := TSpinEdit.Create(Self); FPropSpin[3].Parent := FBarraSub; FPropSpin[3].MinValue := -9999; FPropSpin[3].MaxValue := 9999; FPropSpin[3].Value := 0; FPropSpin[3].OnKeyDown := DoSpinEnter; FPropSpin[3].OnChange := DoPropChange;
  FPropSpin[4] := TSpinEdit.Create(Self); FPropSpin[4].Parent := FBarraSub; FPropSpin[4].MinValue := 0; FPropSpin[4].MaxValue := 9999; FPropSpin[4].Value := 400; FPropSpin[4].OnKeyDown := DoSpinEnter; FPropSpin[4].OnChange := DoPropChange;
  FPropSpin[5] := TSpinEdit.Create(Self); FPropSpin[5].Parent := FBarraSub; FPropSpin[5].MinValue := 0; FPropSpin[5].MaxValue := 9999; FPropSpin[5].Value := 300; FPropSpin[5].OnKeyDown := DoSpinEnter; FPropSpin[5].OnChange := DoPropChange;
  FPropLblTexto := TLabel.Create(Self); FPropLblTexto.Parent := FBarraSub; FPropLblTexto.Caption := 'Texto';
  FPropEdtTexto := TEdit.Create(Self); FPropEdtTexto.Parent := FBarraSub; FPropEdtTexto.Text := ''; FPropEdtTexto.OnChange := DoPropChange;
  FPropBtnItems := TBotonTema.Create(Self); FPropBtnItems.Parent := FBarraSub; FPropBtnItems.Caption := '...'; FPropBtnItems.OnClick := DoEditarItems; FPropBtnItems.Hint := 'Editar items'; FPropBtnItems.ShowHint := True;
  FPropChkMarcado := TCheckBox.Create(Self); FPropChkMarcado.Parent := FBarraSub; FPropChkMarcado.Caption := 'Marcado'; FPropChkMarcado.OnClick := DoPropChange;
  FChkFormCentrado := TCheckBox.Create(Self); FChkFormCentrado.Parent := FBarraDoc; FChkFormCentrado.Caption := 'Centrado'; FChkFormCentrado.Checked := True; FChkFormCentrado.OnClick := DoCentradoChange;

  FArea := TPanel.Create(Self);
  FArea.Parent := FCentro;
  FArea.BevelOuter := bvNone;
  FArea.ParentBackground := False;

  FBarraDer := TPanel.Create(Self);
  FBarraDer.Parent := FArea;
  FBarraDer.BevelOuter := bvNone;
  FBarraDer.ParentBackground := False;

  FBtnsDer[0] := NuevoSpeed(FBarraDer, 'U', 'Accion 1', 'Segoe UI Symbol', 10);
  FBtnsDer[1] := NuevoSpeed(FBarraDer, 'U', 'Accion 2', 'Segoe UI Symbol', 10);
  FBtnsDer[2] := NuevoSpeed(FBarraDer, '', 'Accion 3', 'Segoe UI Symbol', 10);
  FBtnsDer[3] := NuevoSpeed(FBarraDer, 'u', 'Accion 4', 'Segoe UI Symbol', 10);

  FEditor := nil;
  FHoja := nil;
  FArchivo := '';
  FModificado := False;

  FEstado := TBarraEstado.Create(Self);
  FEstado.Parent := FCentro;
  FEstado.Agregar(90, 'Linea 1');
  FEstado.Agregar(90, 'Columna 1');
  FEstado.Agregar(120, '1 de 1 lineas');
  FEstado.Agregar(0, 'Unidad: -');
  FEstado.Agregar(140, 'Detalles: -');
  FEstado.Agregar(90, FormatDateTime('dd/mm/yyyy', Now));
  FEstado.Agregar(70, FormatDateTime('hh:nn:ss', Now));

  { zonas de acople: 2 paneles por lado (cada uno 2 secciones) + 3 abajo }
  FZonaIzq1Sup := TZonaDock.Create(Self);
  FZonaIzq1Sup.Parent := Self; FZonaIzq1Sup.Lado := ldIzquierda; FZonaIzq1Sup.Tamano := 220;
  FZonaIzq1Sup.Configurar('PANEL I', 'Panel izquierdo 1', ['Proyecto', 'Explorador']);

  FZonaIzq1Inf := TZonaDock.Create(Self);
  FZonaIzq1Inf.Parent := Self; FZonaIzq1Inf.Lado := ldIzquierda; FZonaIzq1Inf.Tamano := 220;
  FZonaIzq1Inf.Configurar('PANEL I INF', 'Seccion inferior', []);

  FZonaIzq2Sup := TZonaDock.Create(Self);
  FZonaIzq2Sup.Parent := Self; FZonaIzq2Sup.Lado := ldIzquierda; FZonaIzq2Sup.Tamano := 220;
  FZonaIzq2Sup.Configurar('PANEL I2', 'Panel izquierdo 2', []);

  FZonaIzq2Inf := TZonaDock.Create(Self);
  FZonaIzq2Inf.Parent := Self; FZonaIzq2Inf.Lado := ldIzquierda; FZonaIzq2Inf.Tamano := 220;
  FZonaIzq2Inf.Configurar('PANEL I2 INF', 'Seccion inferior', []);

  FZonaDer2Sup := TZonaDock.Create(Self);
  FZonaDer2Sup.Parent := Self; FZonaDer2Sup.Lado := ldDerecha; FZonaDer2Sup.Tamano := 220;
  FZonaDer2Sup.Configurar('PANEL D2', 'Panel derecho 2', []);

  FZonaDer2Inf := TZonaDock.Create(Self);
  FZonaDer2Inf.Parent := Self; FZonaDer2Inf.Lado := ldDerecha; FZonaDer2Inf.Tamano := 220;
  FZonaDer2Inf.Configurar('PANEL D2 INF', 'Seccion inferior', []);

  FZonaDer1Sup := TZonaDock.Create(Self);
  FZonaDer1Sup.Parent := Self; FZonaDer1Sup.Lado := ldDerecha; FZonaDer1Sup.Tamano := 220;
  FZonaDer1Sup.Configurar('PANEL D', 'Panel derecho 1', ['Propiedades', 'Eventos']);

  FZonaDer1Inf := TZonaDock.Create(Self);
  FZonaDer1Inf.Parent := Self; FZonaDer1Inf.Lado := ldDerecha; FZonaDer1Inf.Tamano := 220;
  FZonaDer1Inf.Configurar('PANEL D INF', 'Seccion inferior', []);

  FZonaAbajoIzq := TZonaDock.Create(Self);
  FZonaAbajoIzq.Parent := Self; FZonaAbajoIzq.Lado := ldAbajo; FZonaAbajoIzq.Tamano := 170;
  FZonaAbajoIzq.Configurar('INFERIOR', 'Panel inferior', ['Notas', 'Todo', 'Colocacion del Form']);

  FZonaAbajoCen := TZonaDock.Create(Self);
  FZonaAbajoCen.Parent := Self; FZonaAbajoCen.Lado := ldAbajo; FZonaAbajoCen.Tamano := 170;
  FZonaAbajoCen.Configurar('CONSOLA', 'Consola / mensajes', ['Consola', 'Trazas', 'Mensajes']);

  FZonaAbajoDer := TZonaDock.Create(Self);
  FZonaAbajoDer.Parent := Self; FZonaAbajoDer.Lado := ldAbajo; FZonaAbajoDer.Tamano := 170;
  FZonaAbajoDer.Configurar('DIAGNSTICO', 'Diagnostico / errores', ['Diagnostico']);

  FZonaIzq1Sup.OnMover := DoMoverClick; FZonaIzq1Inf.OnMover := DoMoverClick;
  FZonaIzq2Sup.OnMover := DoMoverClick; FZonaIzq2Inf.OnMover := DoMoverClick;
  FZonaDer1Sup.OnMover := DoMoverClick; FZonaDer1Inf.OnMover := DoMoverClick;
  FZonaDer2Sup.OnMover := DoMoverClick; FZonaDer2Inf.OnMover := DoMoverClick;
  FZonaAbajoIzq.OnMover := DoMoverClick; FZonaAbajoCen.OnMover := DoMoverClick; FZonaAbajoDer.OnMover := DoMoverClick;

  FZonaIzq1Sup.OnPinChange := DoPinChange; FZonaIzq1Inf.OnPinChange := DoPinChange;
  FZonaIzq2Sup.OnPinChange := DoPinChange; FZonaIzq2Inf.OnPinChange := DoPinChange;
  FZonaDer1Sup.OnPinChange := DoPinChange; FZonaDer1Inf.OnPinChange := DoPinChange;
  FZonaDer2Sup.OnPinChange := DoPinChange; FZonaDer2Inf.OnPinChange := DoPinChange;
  FZonaAbajoIzq.OnPinChange := DoPinChange; FZonaAbajoCen.OnPinChange := DoPinChange; FZonaAbajoDer.OnPinChange := DoPinChange;

  FInspector := TValueListEditor.Create(Self);
  FInspector.Parent := FZonaDer1Sup.Contenido;
  FInspector.Align := alClient;
  FInspector.BorderStyle := bsNone;
  FInspector.Flat := True;
  FInspector.FixedCols := 0;
  FInspector.ColCount := 2;
  FInspector.RowCount := 2;
  FInspector.Options := FInspector.Options + [goEditing, goColSizing, goThumbTracking, goDblClickAutoSize];
  FInspector.DefaultColWidth := 120;
  FInspector.TitleCaptions.Text := 'Propiedad' + LineEnding + 'Valor';
  FInspector.Strings.Clear;
  FInspector.OnValidate := DoInspectorValidate;
  FInspector.OnEditingDone := DoInspectorEdit;
  FInspector.OnButtonClick := DoInspectorButton;
  FInspector.OnDblClick := DoInspectorDblClick;
  FInspector.AutoEdit := True;
  FInspectorColapsados := TStringList.Create;

  FEventosLista := TListBox.Create(Self);
  FEventosLista.Parent := FZonaDer1Sup.Contenido;
  FEventosLista.Align := alClient;
  FEventosLista.BorderStyle := bsNone;
  FEventosLista.Items.Text := '(sin eventos)' + LineEnding + 'OnClick' + LineEnding + 'OnChange' + LineEnding + 'OnCreate';
  FEventosLista.Visible := False;
  FEventosLista.OnDblClick := DoEventoDblClick;

  FNotas := TMemo.Create(Self);
  FNotas.Parent := FZonaAbajoIzq.Contenido;
  FNotas.Align := alClient;
  FNotas.BorderStyle := bsNone;
  FNotas.ScrollBars := ssVertical;
  FNotas.Lines.Text := 'Notas del proyecto...';

  FTodoPanel := TPanel.Create(Self);
  FTodoPanel.Parent := FZonaAbajoIzq.Contenido;
  FTodoPanel.Align := alClient;
  FTodoPanel.BevelOuter := bvNone;
  FTodoPanel.Visible := False;

  FTodoBar := TPanel.Create(Self);
  FTodoBar.Parent := FTodoPanel;
  FTodoBar.Align := alTop;
  FTodoBar.Height := 30;
  FTodoBar.BevelOuter := bvNone;

  FTodoEdit := TEdit.Create(Self);
  FTodoEdit.Parent := FTodoBar;
  FTodoEdit.Align := alClient;
  FTodoEdit.TextHint := 'Nueva tarea... (Enter para agregar)';
  FTodoEdit.OnKeyPress := DoTodoKeyPress;

  FTodoBtnAdd := TButton.Create(Self);
  FTodoBtnAdd.Parent := FTodoBar;
  FTodoBtnAdd.Align := alRight;
  FTodoBtnAdd.Width := 70;
  FTodoBtnAdd.Caption := 'Agregar';
  FTodoBtnAdd.OnClick := DoTodoAgregar;

  FTodoBtnDel := TButton.Create(Self);
  FTodoBtnDel.Parent := FTodoBar;
  FTodoBtnDel.Align := alRight;
  FTodoBtnDel.Width := 70;
  FTodoBtnDel.Caption := 'Quitar';
  FTodoBtnDel.OnClick := DoTodoQuitar;

  FTodoList := TCheckListBox.Create(Self);
  FTodoList.Parent := FTodoPanel;
  FTodoList.Align := alClient;
  FTodoList.BorderStyle := bsNone;
  FTodoList.Items.Add('Primera tarea');
  FTodoList.Checked[0] := False;

  FPanelColoc := TPanel.Create(Self);
  FPanelColoc.Parent := FZonaAbajoIzq.Contenido;
  FPanelColoc.Align := alClient;
  FPanelColoc.BevelOuter := bvNone;
  FPanelColoc.ParentBackground := False;
  FPanelColoc.OnPaint := ColocPaint;
  FPanelColoc.OnMouseDown := ColocMouseDown;
  FPanelColoc.OnMouseMove := ColocMouseMove;
  FPanelColoc.OnMouseUp := ColocMouseUp;
  FPanelColoc.Visible := False;
  FColocRect := Rect(120, 80, 620, 430);
  FColocDrag := False;
  FColocResize := 0;

  FColocLbl[0] := TLabel.Create(Self); FColocLbl[0].Parent := FPanelColoc; FColocLbl[0].Caption := 'X'; FColocLbl[0].SetBounds(8, 6, 12, 18);
  FColocSpin[0] := TSpinEdit.Create(Self); FColocSpin[0].Parent := FPanelColoc; FColocSpin[0].SetBounds(22, 3, 60, 22); FColocSpin[0].MinValue := 0; FColocSpin[0].MaxValue := 2000; FColocSpin[0].Value := FColocRect.Left; FColocSpin[0].OnKeyDown := DoSpinEnter;
  FColocLbl[1] := TLabel.Create(Self); FColocLbl[1].Parent := FPanelColoc; FColocLbl[1].Caption := 'Y'; FColocLbl[1].SetBounds(90, 6, 12, 18);
  FColocSpin[1] := TSpinEdit.Create(Self); FColocSpin[1].Parent := FPanelColoc; FColocSpin[1].SetBounds(104, 3, 60, 22); FColocSpin[1].MinValue := 0; FColocSpin[1].MaxValue := 2000; FColocSpin[1].Value := FColocRect.Top; FColocSpin[1].OnKeyDown := DoSpinEnter;
  FColocLbl[2] := TLabel.Create(Self); FColocLbl[2].Parent := FPanelColoc; FColocLbl[2].Caption := 'Ancho'; FColocLbl[2].SetBounds(172, 6, 40, 18);
  FColocSpin[2] := TSpinEdit.Create(Self); FColocSpin[2].Parent := FPanelColoc; FColocSpin[2].SetBounds(214, 3, 60, 22); FColocSpin[2].MinValue := 20; FColocSpin[2].MaxValue := 2000; FColocSpin[2].Value := FColocRect.Right - FColocRect.Left; FColocSpin[2].OnKeyDown := DoSpinEnter;
  FColocLbl[3] := TLabel.Create(Self); FColocLbl[3].Parent := FPanelColoc; FColocLbl[3].Caption := 'Alto'; FColocLbl[3].SetBounds(282, 6, 28, 18);
  FColocSpin[3] := TSpinEdit.Create(Self); FColocSpin[3].Parent := FPanelColoc; FColocSpin[3].SetBounds(312, 3, 60, 22); FColocSpin[3].MinValue := 20; FColocSpin[3].MaxValue := 2000; FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top; FColocSpin[3].OnKeyDown := DoSpinEnter;
  FChkColocCentrado := TCheckBox.Create(Self); FChkColocCentrado.Parent := FPanelColoc; FChkColocCentrado.Caption := 'Centrar escritorio'; FChkColocCentrado.SetBounds(382, 5, 130, 18); FChkColocCentrado.Checked := False; FChkColocCentrado.OnClick := DoCentradoChange;
  FColocCentrado := False;

  FConsola := TMemo.Create(Self);
  FConsola.Parent := FZonaAbajoCen.Contenido;
  FConsola.Align := alClient;
  FConsola.BorderStyle := bsNone;
  FConsola.ReadOnly := True;
  FConsola.ScrollBars := ssBoth;
  FConsola.WordWrap := False;
  FConsola.Font.Name := 'Consolas';
  FConsola.Font.Size := 9;
  FConsola.Lines.Text := 'Consola lista. Pulsa Compilar (Ctrl+F9) o Ejecutar (F9).';

  FTrazas := TMemo.Create(Self);
  FTrazas.Parent := FZonaAbajoCen.Contenido;
  FTrazas.Align := alClient;
  FTrazas.BorderStyle := bsNone;
  FTrazas.ReadOnly := True;
  FTrazas.ScrollBars := ssBoth;
  FTrazas.WordWrap := False;
  FTrazas.Font.Name := 'Consolas';
  FTrazas.Font.Size := 9;
  FTrazas.Lines.Text := 'Aqui apareceran las trazas generadas al ejecutar.';
  FTrazas.Visible := False;

  FMensajes := TMemo.Create(Self);
  FMensajes.Parent := FZonaAbajoCen.Contenido;
  FMensajes.Align := alClient;
  FMensajes.BorderStyle := bsNone;
  FMensajes.ReadOnly := True;
  FMensajes.ScrollBars := ssBoth;
  FMensajes.WordWrap := False;
  FMensajes.Font.Name := 'Consolas';
  FMensajes.Font.Size := 9;
  FMensajes.Lines.Text := 'Aqui apareceran los mensajes de compilacion y ejecucion.';
  FMensajes.Visible := False;

  FDiag := TListBox.Create(Self);
  FDiag.Parent := FZonaAbajoDer.Contenido;
  FDiag.Align := alClient;
  FDiag.BorderStyle := bsNone;
  FDiag.Font.Name := 'Consolas';
  FDiag.Font.Size := 9;
  FDiag.OnDblClick := DoDiagDblClick;

  FDirProyecto := GetEnvironmentVariable('TEMP');
  if FDirProyecto = '' then FDirProyecto := ExtractFileDir(ParamStr(0));
  FDirProyecto := IncludeTrailingPathDelimiter(FDirProyecto) + 'DesartProyecto';
  FExeSalida := IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.exe';
  FCompilado := False;

  for i := 0 to FZonaAbajoIzq.Contenido.ControlCount - 1 do
    if FZonaAbajoIzq.Contenido.Controls[i] is TLabel then
      TLabel(FZonaAbajoIzq.Contenido.Controls[i]).Visible := False;
  FZonaAbajoIzq.Pestanas.OnCambio := DoAbajoTab;
  FZonaAbajoCen.Pestanas.OnCambio := DoAbajoTab;
  FZonaAbajoDer.Pestanas.OnCambio := DoAbajoTab;
  FZonaDer1Sup.Pestanas.OnCambio := DoDerTab;
  FZonaDer1Inf.Pestanas.OnCambio := DoDerTab;
  FZonaDer2Sup.Pestanas.OnCambio := DoDerTab;
  FZonaDer2Inf.Pestanas.OnCambio := DoDerTab;
  ActualizarAbajo;
  ActualizarDer;

  FMenuMover := TPopupMenu.Create(Self);

  FMenuEditor := TPopupMenu.Create(Self);
  FMenuEditor.OnPopup := DoEditorPopup;
  mi := TMenuItem.Create(FMenuEditor);
  mi.Caption := 'Crear/editar sistema de trazas...';
  mi.OnClick := DoEditarSistemaTrazas;
  FMenuEditor.Items.Add(mi);
  mi := TMenuItem.Create(FMenuEditor);
  mi.Caption := 'Agregar traza';
  mi.OnClick := DoAgregarTraza;
  FMenuEditor.Items.Add(mi);
  mi := TMenuItem.Create(FMenuEditor);
  mi.Caption := 'Quitar traza de esta linea';
  mi.OnClick := DoQuitarTrazasMenu;
  FMenuEditor.Items.Add(mi);
  mi := TMenuItem.Create(FMenuEditor);
  mi.Caption := '-';
  FMenuEditor.Items.Add(mi);
  mi := TMenuItem.Create(FMenuEditor);
  mi.Caption := 'Alternar punto de ruptura';
  mi.OnClick := DoAlternarBreakpoint;
  FMenuEditor.Items.Add(mi);

  FGIzq := TGrip.Create(Self);
  FGIzq.Parent := Self; FGIzq.Vertical := True; FGIzq.Cursor := crHSplit; FGIzq.OnDown := DoGripDown;
  FGIzqMid := TGrip.Create(Self);
  FGIzqMid.Parent := Self; FGIzqMid.Vertical := True; FGIzqMid.Cursor := crHSplit; FGIzqMid.OnDown := DoGripDown;
  FGDEr := TGrip.Create(Self);
  FGDEr.Parent := Self; FGDEr.Vertical := True; FGDEr.Cursor := crHSplit; FGDEr.OnDown := DoGripDown;
  FGDerMid := TGrip.Create(Self);
  FGDerMid.Parent := Self; FGDerMid.Vertical := True; FGDerMid.Cursor := crHSplit; FGDerMid.OnDown := DoGripDown;
  FGAbajo := TGrip.Create(Self);
  FGAbajo.Parent := Self; FGAbajo.Vertical := False; FGAbajo.Cursor := crVSplit; FGAbajo.OnDown := DoGripDown;
  FGAbW1 := TGrip.Create(Self);
  FGAbW1.Parent := Self; FGAbW1.Vertical := True; FGAbW1.Cursor := crHSplit; FGAbW1.OnDown := DoGripDown;
  FGAbW2 := TGrip.Create(Self);
  FGAbW2.Parent := Self; FGAbW2.Vertical := True; FGAbW2.Cursor := crHSplit; FGAbW2.OnDown := DoGripDown;
  FGSepIzq1 := TGrip.Create(Self); FGSepIzq1.Parent := Self; FGSepIzq1.Vertical := False; FGSepIzq1.Cursor := crVSplit; FGSepIzq1.OnDown := DoGripDown;
  FGSepIzq2 := TGrip.Create(Self); FGSepIzq2.Parent := Self; FGSepIzq2.Vertical := False; FGSepIzq2.Cursor := crVSplit; FGSepIzq2.OnDown := DoGripDown;
  FGSepDer1 := TGrip.Create(Self); FGSepDer1.Parent := Self; FGSepDer1.Vertical := False; FGSepDer1.Cursor := crVSplit; FGSepDer1.OnDown := DoGripDown;
  FGSepDer2 := TGrip.Create(Self); FGSepDer2.Parent := Self; FGSepDer2.Vertical := False; FGSepDer2.Cursor := crVSplit; FGSepDer2.OnDown := DoGripDown;
  FAbW1 := 0; FAbW2 := 0;
  FSplitIzq1 := 0; FSplitIzq2 := 0; FSplitDer1 := 0; FSplitDer2 := 0;

  FFlyout := TPanel.Create(Self);
  FFlyout.Parent := Self;
  FFlyout.BevelOuter := bvNone;
  FFlyout.ParentBackground := False;
  FFlyout.Visible := False;

  FMarco := TPanel.Create(Self);
  FMarco.Parent := FFlyout;
  FMarco.BevelOuter := bvNone;
  FMarco.BevelInner := bvNone;
  FMarco.ParentBackground := False;

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 120;
  FTimer.OnTimer := TimerTick;

  FDocumentos := TObjectList.Create(True);
  FAbrirArchivos := TStringList.Create;
  FActivo := -1;
  FCambiandoDoc := False;
  NuevoDocumento(True, TextoDemo, 'Sin titulo', FColocRect);

  ActualizarNavegacion;
end;

{ --------------------------------------------------------------------- menu }

function TFormPrincipal.MenuRaiz(const Texto: string): TMenuItem;
begin
  Result := TMenuItem.Create(Self);
  Result.Caption := Texto;
  FMenu.Items.Add(Result);
end;

function TFormPrincipal.MenuItem(Padre: TMenuItem; const Texto: string;
  Tag: Integer; const Atajo: string; AutoCheck: Boolean): TMenuItem;
var
  sc: TShortCut;
begin
  Result := TMenuItem.Create(Self);
  Result.Caption := Texto;
  Result.Tag := Tag;
  Result.AutoCheck := AutoCheck;
  if Atajo <> '' then
  begin
    sc := TextToShortCut(Atajo);
    if sc <> 0 then Result.ShortCut := sc;
  end;
  if Tag > 0 then Result.OnClick := DoMenu;
  Padre.Add(Result);
end;

procedure TFormPrincipal.Separador(Padre: TMenuItem);
var
  it: TMenuItem;
begin
  it := TMenuItem.Create(Self);
  it.Caption := '-';
  Padre.Add(it);
end;

procedure TFormPrincipal.CrearMenu;
var
  m, sm: TMenuItem;
  i: Integer;
begin
  FMenu := TMainMenu.Create(Self);
  Menu := FMenu;

  m := MenuRaiz('&Archivo');
  MenuItem(m, '&Nuevo archivo...', mNuevo, 'Ctrl+N');
  MenuItem(m, '&Abrir archivo...', mAbrir, 'Ctrl+O');
  Separador(m);
  MenuItem(m, 'Nuevo &proyecto...', mNuevoProyecto);
  MenuItem(m, 'A&brir proyecto...', mAbrirProyecto);
  MenuItem(m, 'Guardar pro&yecto', mGuardarProyecto);
  Separador(m);
  MenuItem(m, '&Guardar', mGuardar, 'Ctrl+S');
  MenuItem(m, 'Guardar &como...', mGuardarComo);
  Separador(m);
  MenuItem(m, '&Salir', mSalir, 'Alt+F4');

  m := MenuRaiz('&Editar');
  MenuItem(m, '&Deshacer', 61, 'Ctrl+Z');
  MenuItem(m, '&Rehacer', 62, 'Ctrl+Y');
  Separador(m);
  MenuItem(m, '&Cortar', 63, 'Ctrl+X');
  MenuItem(m, '&Copiar', 64, 'Ctrl+C');
  MenuItem(m, '&Pegar', 65, 'Ctrl+V');
  Separador(m);
  MenuItem(m, 'Seleccionar &todo', 66, 'Ctrl+E');
  Separador(m);
  MenuItem(m, 'Duplicar componente', 67, 'Ctrl+D');
  MenuItem(m, 'Eliminar componente', 68);

  m := MenuRaiz('&Ver');
  MenuItem(m, '&Codigo', mCodigo, 'Ctrl+F12');
  MenuItem(m, '&Formulario', mFormulario, 'Shift+F12');
  Separador(m);
  MenuItem(m, '&Plegar paneles', mPlegar);
  MenuItem(m, '&Enfoque', mEnfoque, 'F11');
  Separador(m);
  sm := MenuItem(m, '&Tema', 0);
  for i := 0 to 4 do
    FMenuTemas[i] := MenuItem(sm, Temas[i].Nombre, 100 + i, '', False);
  sm := MenuItem(m, '&Modo', 0);
  FMenuModos[0] := MenuItem(sm, 'Normal', 200, '', False);
  FMenuModos[1] := MenuItem(sm, 'Plegado', 201, '', False);
  FMenuModos[2] := MenuItem(sm, 'Enfoque', 202, '', False);

  m := MenuRaiz('&Proyecto');
  MenuItem(m, '&Compilar', mCompilar, 'Ctrl+F9');
  MenuItem(m, 'Compilar y e&jecutar', mCompilarEjecutar);
  Separador(m);
  MenuItem(m, '&Opciones...', mOpciones);

  m := MenuRaiz('E&jecutar');
  MenuItem(m, '&Ejecutar', mEjecutar, 'F9');
  MenuItem(m, '&Detener', mDetener, 'Ctrl+F2');
  Separador(m);
  MenuItem(m, '&Entrar (paso a paso)', mEntrar, 'F7');
  MenuItem(m, '&Saltar', mPaso, 'F8');
  Separador(m);
  MenuItem(m, 'E&valuar expresion...', mEvaluar, 'Ctrl+F4');

  m := MenuRaiz('&Herramientas');
  MenuItem(m, '&Configuracion...', mConfig);
  MenuItem(m, '&Editor de temas...', mEditorTemas);
  Separador(m);
  MenuItem(m, 'Generar codigo de &formulario...', mGenForm);

  m := MenuRaiz('A&yuda');
  MenuItem(m, '&Documentacion', mDocs, 'F1');
  MenuItem(m, '&Acerca de Desart', mAcerca);
end;

procedure TFormPrincipal.ActualizarChecksMenu;
var
  i: Integer;
begin
  for i := 0 to 4 do
    if Assigned(FMenuTemas[i]) then
      FMenuTemas[i].Checked := i = FTemaIdx;
  for i := 0 to 2 do
    if Assigned(FMenuModos[i]) then
      FMenuModos[i].Checked := i = FModo;
end;

procedure TFormPrincipal.DoMenu(Sender: TObject);
var
  it: TMenuItem;
  t: Integer;
begin
  if not (Sender is TMenuItem) then Exit;
  it := TMenuItem(Sender);
  t := it.Tag;

  if (t >= 100) and (t <= 104) then
  begin
    FijarTema(t - 100);
    Exit;
  end;
  if (t >= 200) and (t <= 202) then
  begin
    AplicarModo(t - 200);
    Exit;
  end;

  case t of
    mSalir: Close;
    mCodigo: MostrarDocumento(0);
    mFormulario: MostrarDocumento(1);
    mPlegar: if FModo = 1 then AplicarModo(0) else AplicarModo(1);
    mEnfoque: if FModo = 2 then AplicarModo(0) else AplicarModo(2);
    mCompilar: DoCompilar(nil);
    mEjecutar, mCompilarEjecutar: DoEjecutar(nil);
    mDetener: DoDetener(nil);
    mAcerca: AcercaDe;
    mNuevo: DoNuevo(nil);
    mAbrir: DoAbrir(nil);
    mNuevoProyecto: DoNuevoProyecto(nil);
    mAbrirProyecto: DoAbrirProyecto(nil);
    mGuardarProyecto: DoGuardarProyecto(nil);
    mGuardar: DoGuardar(nil);
    mGuardarComo: DoGuardarComo(nil);
    mOpciones: MostrarOpcionesProyecto;
    mEntrar: if FDepurador <> nil then DoEntrarDebug else Accion('Entrar con el depurador');
    mPaso: if FDepurador <> nil then DoPasoDebug else Accion('Saltar con el depurador');
    mEvaluar: DoEvaluarExpresion;
    mConfig: MostrarConfigEntorno;
    mEditorTemas: Accion('Editor de temas');
    mGenForm: GenerarCodigoFormulario;
    mDocs: Accion('Documentacion');
    67: if (FDoc = 1) and (FHoja <> nil) then begin FHoja.DuplicarSeleccionado; DoHojaSelChange(nil); end;
    68: if (FDoc = 1) and (FHoja <> nil) then begin FHoja.EliminarSeleccionado; DoHojaSelChange(nil); end;
  else
    if (t >= 61) and (t <= 66) then
      Accion(it.Caption);
  end;
end;

procedure TFormPrincipal.Accion(const Nombre: string);
begin
  FEstado.Poner(4, 'Detalles: ' + Nombre);
end;

{ -------------------------------------------------------------------- temas }

procedure TFormPrincipal.AplicarTema;
var
  i: Integer;
begin
  TemaActual := Temas[FTemaIdx];

  Color := TemaActual.Fondo;
  Font.Color := TemaActual.Texto;

  FBarra.Color := TemaActual.Panel;
  FPaleta.Color := TemaActual.Panel;
  FContexto.Color := TemaActual.PanelAlt;
  FCentro.Color := TemaActual.Fondo;
  FBarraTabs.Color := TemaActual.Panel;
  FBarraDoc.Color := TemaActual.Panel;
  FSepDoc.Color := TemaActual.Acento;
  FBarraSub.Color := TemaActual.PanelAlt;
  FArea.Color := TemaActual.Fondo;
  FBarraDer.Color := TemaActual.Panel;
  FMarco.Color := TemaActual.Panel;
  FFlyout.Color := TemaActual.Borde;

  FTitulo.Font.Color := TemaActual.Texto;
  FCtxLbl.Font.Color := TemaActual.TextoSuave;
  FLblHerr.Font.Color := TemaActual.TextoSuave;
  FLblZoom.Font.Color := TemaActual.TextoSuave;
  if FLblSesionBar <> nil then FLblSesionBar.Font.Color := TemaActual.TextoSuave;
  if FLblCompBar <> nil then FLblCompBar.Font.Color := TemaActual.TextoSuave;
  if FLblTemaBar <> nil then FLblTemaBar.Font.Color := TemaActual.TextoSuave;
  if FLblModoBar <> nil then FLblModoBar.Font.Color := TemaActual.TextoSuave;
  FChkLineas.Font.Color := TemaActual.Texto;
  FLblIrLinea.Font.Color := TemaActual.TextoSuave;
  FSpinLinea.Font.Color := TemaActual.Texto;
  FSpinLinea.Color := TemaActual.Panel;
  if FZoomSpin <> nil then
  begin
    FZoomSpin.Color := TemaActual.Panel;
    FZoomSpin.Font.Color := TemaActual.Texto;
  end;
  for i := 0 to 5 do
    FPropLbl[i].Font.Color := TemaActual.TextoSuave;
  for i := 0 to 1 do
  begin
    FPropEdt[i].Color := TemaActual.Panel;
    FPropEdt[i].Font.Color := TemaActual.Texto;
  end;
  for i := 2 to 5 do
  begin
    FPropSpin[i].Color := TemaActual.Panel;
    FPropSpin[i].Font.Color := TemaActual.Texto;
  end;
  if FColocSpin[0] <> nil then
    for i := 0 to 3 do
    begin
      FColocSpin[i].Color := TemaActual.Panel;
      FColocSpin[i].Font.Color := TemaActual.Texto;
      FColocLbl[i].Font.Color := TemaActual.TextoSuave;
    end;

  if FConsola <> nil then
  begin
    FConsola.Color := TemaActual.Editor;
    FConsola.Font.Color := TemaActual.Sintaxis.Texto;
  end;
  if FTrazas <> nil then
  begin
    FTrazas.Color := TemaActual.Editor;
    FTrazas.Font.Color := TemaActual.Sintaxis.Texto;
  end;
  if FMensajes <> nil then
  begin
    FMensajes.Color := TemaActual.Editor;
    FMensajes.Font.Color := TemaActual.Sintaxis.Texto;
  end;
  if FDiag <> nil then
  begin
    FDiag.Color := TemaActual.Panel;
    FDiag.Font.Color := TemaActual.Texto;
  end;

  FDesTema.ItemIndex := FTemaIdx;
  FDesTema.Muestra := TemaActual.Acento;

  if FDocumentos <> nil then
  begin
    for i := 0 to FDocumentos.Count - 1 do
    begin
      AplicarTemaEditor(TDocumento(FDocumentos[i]).Editor);
      if TDocumento(FDocumentos[i]).Hoja <> nil then
        TDocumento(FDocumentos[i]).Hoja.Invalidate;
    end;
  end
  else if FEditor <> nil then
    AplicarTemaEditor(FEditor);

  FZonaIzq1Sup.Refrescar; FZonaIzq1Inf.Refrescar; FZonaIzq2Sup.Refrescar; FZonaIzq2Inf.Refrescar;
  FZonaDer1Sup.Refrescar; FZonaDer1Inf.Refrescar; FZonaDer2Sup.Refrescar; FZonaDer2Inf.Refrescar;
  FZonaAbajoIzq.Refrescar; FZonaAbajoCen.Refrescar; FZonaAbajoDer.Refrescar;

  FBarra.Invalidate;
  FPaleta.Invalidate;
  FContexto.Invalidate;
  FCentro.Invalidate;
  FBarraTabs.Invalidate;
  if FPestArchivos <> nil then FPestArchivos.Invalidate;
  FBarraDoc.Invalidate;
  if FPestDoc <> nil then FPestDoc.Invalidate;
  FSepDoc.Invalidate;
  FBarraSub.Invalidate;
  FArea.Invalidate;
  FBarraDer.Invalidate;
  FFlyout.Invalidate;
  FEstado.Invalidate;
  if FNotas <> nil then begin FNotas.Color := TemaActual.Panel; FNotas.Font.Color := TemaActual.Texto; end;
  if FTodoPanel <> nil then begin FTodoPanel.Color := TemaActual.Panel; end;
  if FTodoList <> nil then begin FTodoList.Color := TemaActual.Panel; FTodoList.Font.Color := TemaActual.Texto; end;
  if FTodoEdit <> nil then begin FTodoEdit.Color := TemaActual.PanelAlt; FTodoEdit.Font.Color := TemaActual.Texto; end;
  if FInspector <> nil then begin FInspector.Color := TemaActual.Panel; FInspector.Font.Color := TemaActual.Texto; FInspector.FixedColor := TemaActual.PanelAlt; end;
  if FEventosLista <> nil then begin FEventosLista.Color := TemaActual.Panel; FEventosLista.Font.Color := TemaActual.Texto; end;
  if FPanelColoc <> nil then begin FPanelColoc.Color := TemaActual.Fondo; FPanelColoc.Invalidate; end;
  FPestDoc.Invalidate;
  FDesTema.Invalidate;
  FDesModo.Invalidate;
  FDesSesion.Invalidate;
  FDesIrProc.Invalidate;
  FDesIrComp.Invalidate;

  FBtEjecutar.Font.Color := TemaActual.Texto; FBtEjecutar.Invalidate;
  FBtCompilar.Font.Color := TemaActual.Texto; FBtCompilar.Invalidate;
  FBtDetener.Font.Color := TemaActual.Texto;  FBtDetener.Invalidate;
  if FBtExportar <> nil then begin FBtExportar.Font.Color := TemaActual.Texto; FBtExportar.Invalidate; end;
  FBtGuardarSesion.Font.Color := TemaActual.Texto; FBtGuardarSesion.Invalidate;
  if FBtAyuda <> nil then begin FBtAyuda.Font.Color := TemaActual.Texto; FBtAyuda.Invalidate; end;
  if FBtExportar <> nil then begin FBtExportar.Font.Color := TemaActual.Texto; FBtExportar.Invalidate; end;
  for i := 0 to 11 do
  begin
    FCompBtns[i].Flat := True;
    FCompBtns[i].Font.Color := TemaActual.Texto;
    FCompBtns[i].Invalidate;
  end;
  FPaletaTabs.Invalidate;
  for i := 0 to 3 do
  begin
    FBtnsDer[i].Font.Color := TemaActual.Texto;
    FBtnsDer[i].Invalidate;
  end;
  for i := 0 to 1 do
  begin
    FBtnsDoc[i].Font.Color := TemaActual.Texto; FBtnsDoc[i].Invalidate;
    FBtnsSub[i].Font.Color := TemaActual.Texto; FBtnsSub[i].Invalidate;
  end;

  Invalidate;
end;

procedure TFormPrincipal.FijarTema(Index: Integer);
begin
  if (Index < 0) or (Index > 4) then Exit;
  FTemaIdx := Index;
  AplicarTema;
  ActualizarChecksMenu;
  GuardarLayout;
end;

procedure TFormPrincipal.DoTema(Sender: TObject);
begin
  FijarTema(FDesTema.ItemIndex);
end;

procedure TFormPrincipal.AplicarModo(M: Integer; Guardar: Boolean);
begin
  if (M < 0) or (M > 2) then M := 0;
  FModo := M;
  case M of
    0:
      begin
        FEnfoque := False;
        SetPlegada(False);
      end;
    1:
      begin
        FEnfoque := False;
        SetPlegada(True);
      end;
    2:
      begin
        FEnfoque := True;
        SetPlegada(False);
      end;
  end;
  FDesModo.ItemIndex := M;
  ActualizarChecksMenu;
  Recalcular;
  if Guardar then GuardarLayout;
end;

procedure TFormPrincipal.DoModo(Sender: TObject);
begin
  AplicarModo(FDesModo.ItemIndex);
end;

procedure TFormPrincipal.SetPlegada(Valor: Boolean);
  procedure SetZ(Z: TZonaDock);
  begin
    if Valor then begin if not Z.Bloqueada then Z.Plegada := True; end
    else Z.Plegada := False;
  end;
begin
  SetZ(FZonaIzq1Sup); SetZ(FZonaIzq1Inf); SetZ(FZonaIzq2Sup); SetZ(FZonaIzq2Inf);
  SetZ(FZonaDer1Sup); SetZ(FZonaDer1Inf); SetZ(FZonaDer2Sup); SetZ(FZonaDer2Inf);
  SetZ(FZonaAbajoIzq); SetZ(FZonaAbajoCen); SetZ(FZonaAbajoDer);
  if FZonaIzq1Sup.Plegada or FZonaIzq1Inf.Plegada or FZonaIzq2Sup.Plegada or FZonaIzq2Inf.Plegada
     or FZonaDer1Sup.Plegada or FZonaDer1Inf.Plegada or FZonaDer2Sup.Plegada or FZonaDer2Inf.Plegada
     or FZonaAbajoIzq.Plegada or FZonaAbajoCen.Plegada or FZonaAbajoDer.Plegada then
    OcultarFlyout;
end;

{ ------------------------------------------------------------------- layout }

procedure TFormPrincipal.Recalcular;
const
  AH = 36;
  PAL = 58;
  ALTO_CTX = 30;
  EST = 26;
  AH_TABS = 30;
  AH_DOC = 30;
  AH_SEP = 2;
  AH_TOP = 92;
  GROSOR_GRIP = 5;
var
  w, h, ai1, ai2, ad1, ad2, ab, px, gi, gim, gd, gdm, gb, zAlto, alto, ctx, n, i: Integer;
  li1S, li1I, li2S, li2I, ld1S, ld1I, ld2S, ld2I, bI, bC, bD: Integer;
  hayIzq2, hayDer2, hayAb: Boolean;
  doc: TDocumento;
begin
  w := ClientWidth;
  h := ClientHeight;

  FBarra.SetBounds(0, 0, w, AH);

  FTitulo.SetBounds(14, 9, 90, 20);
  FBtEjecutar.SetBounds(106, 5, 30, 26);
  FBtCompilar.SetBounds(142, 5, 30, 26);
  FBtDetener.SetBounds(178, 5, 30, 26);
  FBtExportar.SetBounds(214, 5, 96, 26);
  FBtExportar.Visible := True;

  FBtGuardarSesion.SetBounds(320, 5, 30, 26);
  if FLblSesionBar <> nil then FLblSesionBar.SetBounds(354, 9, 44, 18);
  FDesSesion.SetBounds(400, 5, 118, 26);
  if FBtAyuda <> nil then begin FBtAyuda.SetBounds(w - 38, 5, 30, 26); FBtAyuda.Visible := True; FBtAyuda.BringToFront; end;
  if FLblModoBar <> nil then FLblModoBar.SetBounds(w - 234, 9, 102, 18);
  FDesModo.SetBounds(w - 128, 5, 84, 26);
  if FLblTemaBar <> nil then FLblTemaBar.SetBounds(w - 374, 9, 38, 18);
  FDesTema.SetBounds(w - 330, 5, 92, 26);
  if FLblCompBar <> nil then FLblCompBar.SetBounds(w - 546, 9, 72, 18);
  FDesComp.SetBounds(w - 470, 5, 92, 26);
  FDesTema.Visible := w >= 1020;
  FDesModo.Visible := w >= 900;
  FDesSesion.Visible := w >= 720;
  FDesComp.Visible := w >= 1120;
  FBtGuardarSesion.Visible := w >= 680;
  if FLblTemaBar <> nil then FLblTemaBar.Visible := FDesTema.Visible;
  if FLblModoBar <> nil then FLblModoBar.Visible := FDesModo.Visible;
  if FLblSesionBar <> nil then FLblSesionBar.Visible := FDesSesion.Visible;
  if FLblCompBar <> nil then FLblCompBar.Visible := FDesComp.Visible;

  FPaleta.SetBounds(0, AH, w, PAL);
  FPaletaTabs.SetBounds(0, 0, w, 28);
  px := 2;
  for i := 0 to 11 do
  begin
    FCompBtns[i].SetBounds(px, 30, 28, 28);
    Inc(px, 28);
  end;

  ctx := 0;
  if (FDoc = 1) and (FHoja <> nil) then
  begin
    FContexto.Visible := True;
    ctx := ALTO_CTX;
  end
  else
    FContexto.Visible := False;
  FContexto.SetBounds(0, FCentro.Height - EST - ctx, w, ctx);
  FCtxLbl.SetBounds(10, 6, w - 20, 18);
  alto := AH + PAL;

  hayAb := (FZonaAbajoIzq.Pestanas.Paginas.Count > 0) or (FZonaAbajoCen.Pestanas.Paginas.Count > 0) or (FZonaAbajoDer.Pestanas.Paginas.Count > 0);

  FZonaIzq1Sup.Visible := (not FEnfoque) and ((FZonaIzq1Sup.Pestanas.Paginas.Count > 0) or (FZonaIzq1Inf.Pestanas.Paginas.Count > 0));
  FZonaIzq1Inf.Visible := (not FEnfoque) and (FZonaIzq1Inf.Pestanas.Paginas.Count > 0);
  FZonaIzq2Sup.Visible := (not FEnfoque) and ((FZonaIzq2Sup.Pestanas.Paginas.Count > 0) or (FZonaIzq2Inf.Pestanas.Paginas.Count > 0));
  FZonaIzq2Inf.Visible := (not FEnfoque) and (FZonaIzq2Inf.Pestanas.Paginas.Count > 0);

  FZonaDer1Sup.Visible := (not FEnfoque) and ((FZonaDer1Sup.Pestanas.Paginas.Count > 0) or (FZonaDer1Inf.Pestanas.Paginas.Count > 0));
  FZonaDer1Inf.Visible := (not FEnfoque) and (FZonaDer1Inf.Pestanas.Paginas.Count > 0);
  FZonaDer2Sup.Visible := (not FEnfoque) and ((FZonaDer2Sup.Pestanas.Paginas.Count > 0) or (FZonaDer2Inf.Pestanas.Paginas.Count > 0));
  FZonaDer2Inf.Visible := (not FEnfoque) and (FZonaDer2Inf.Pestanas.Paginas.Count > 0);

  FZonaAbajoIzq.Visible := (not FEnfoque) and (FZonaAbajoIzq.Pestanas.Paginas.Count > 0);
  FZonaAbajoCen.Visible := (not FEnfoque) and (FZonaAbajoCen.Pestanas.Paginas.Count > 0);
  FZonaAbajoDer.Visible := (not FEnfoque) and (FZonaAbajoDer.Pestanas.Paginas.Count > 0);

  ai1 := FZonaIzq1Sup.Tamano; ai2 := FZonaIzq2Sup.Tamano;
  ad1 := FZonaDer1Sup.Tamano; ad2 := FZonaDer2Sup.Tamano;
  ab  := FZonaAbajoIzq.Tamano;

  if FZonaIzq1Sup.Plegada and FZonaIzq1Inf.Plegada then ai1 := ANCHO_PLEGADO;
  if FZonaIzq2Sup.Plegada and FZonaIzq2Inf.Plegada then ai2 := ANCHO_PLEGADO;
  if FZonaDer1Sup.Plegada and FZonaDer1Inf.Plegada then ad1 := ANCHO_PLEGADO;
  if FZonaDer2Sup.Plegada and FZonaDer2Inf.Plegada then ad2 := ANCHO_PLEGADO;
  if FZonaAbajoIzq.Plegada and FZonaAbajoCen.Plegada and FZonaAbajoDer.Plegada then ab := ANCHO_PLEGADO;

  if not FZonaIzq1Sup.Visible then ai1 := 0;
  if not FZonaIzq2Sup.Visible then ai2 := 0;
  if not FZonaDer1Sup.Visible then ad1 := 0;
  if not FZonaDer2Sup.Visible then ad2 := 0;
  if FEnfoque then begin ai1 := 0; ai2 := 0; ad1 := 0; ad2 := 0; ab := 0; end;
  if not hayAb then ab := 0;

  gi := 0; gim := 0; gd := 0; gdm := 0; gb := 0;
  if (ai1 > ANCHO_PLEGADO) and (ai2 > 0) then gi := GROSOR_GRIP;
  if (ai2 > ANCHO_PLEGADO) then gim := GROSOR_GRIP
  else if (ai2 = 0) and (ai1 > ANCHO_PLEGADO) then gim := GROSOR_GRIP;
  if (ad1 > ANCHO_PLEGADO) and (ad2 > 0) then gd := GROSOR_GRIP;
  if (ad2 > ANCHO_PLEGADO) then gdm := GROSOR_GRIP
  else if (ad2 = 0) and (ad1 > ANCHO_PLEGADO) then gdm := GROSOR_GRIP;
  if ad1 = 0 then gd := 0;

  FGIzq.Visible := gi > 0; FGIzqMid.Visible := gim > 0;
  FGDEr.Visible := gd > 0; FGDerMid.Visible := gdm > 0;
  FGAbajo.Visible := gb > 0;

  zAlto := h - alto - ab - gb;
  if zAlto < 80 then zAlto := 80;

  if (not FEnfoque) and (w - ai1 - ai2 - ad1 - ad2 - gi - gim - gd - gdm < 200) then
  begin
    n := w - 200 - gi - gim - gd - gdm; if n < 0 then n := 0;
    if (ai1 + ai2 + ad1 + ad2) > 0 then
    begin
      ai1 := (ai1 * n) div (ai1 + ai2 + ad1 + ad2);
      ai2 := (ai2 * n) div (ai1 + ai2 + ad1 + ad2 + 1);
      ad1 := (ad1 * n) div (ai1 + ai2 + ad1 + ad2 + 1);
      ad2 := n - ai1 - ai2 - ad1;
      if ad2 < 0 then ad2 := 0;
    end;
  end;

  li1S := zAlto; li1I := 0;
  if FZonaIzq1Inf.Visible then
  begin
    li1S := FSplitIzq1; if (li1S < 40) or (li1S > zAlto - 45) then li1S := (zAlto - 5) div 2;
    li1I := zAlto - li1S - 5; if li1I < 40 then begin li1I := 40; li1S := zAlto - 45; end;
  end;
  li2S := zAlto; li2I := 0;
  if FZonaIzq2Inf.Visible then
  begin
    li2S := FSplitIzq2; if (li2S < 40) or (li2S > zAlto - 45) then li2S := (zAlto - 5) div 2;
    li2I := zAlto - li2S - 5; if li2I < 40 then begin li2I := 40; li2S := zAlto - 45; end;
  end;
  ld1S := zAlto; ld1I := 0;
  if FZonaDer1Inf.Visible then
  begin
    ld1S := FSplitDer1; if (ld1S < 40) or (ld1S > zAlto - 45) then ld1S := (zAlto - 5) div 2;
    ld1I := zAlto - ld1S - 5; if ld1I < 40 then begin ld1I := 40; ld1S := zAlto - 45; end;
  end;
  ld2S := zAlto; ld2I := 0;
  if FZonaDer2Inf.Visible then
  begin
    ld2S := FSplitDer2; if (ld2S < 40) or (ld2S > zAlto - 45) then ld2S := (zAlto - 5) div 2;
    ld2I := zAlto - ld2S - 5; if ld2I < 40 then begin ld2I := 40; ld2S := zAlto - 45; end;
  end;

  FZonaIzq1Sup.SetBounds(0, alto, ai1, li1S);
  FGSepIzq1.Visible := FZonaIzq1Inf.Visible and (ai1 > 0);
  FGSepIzq1.SetBounds(0, alto + li1S, ai1, 5);
  FZonaIzq1Inf.SetBounds(0, alto + li1S + (Ord(FGSepIzq1.Visible) * 5), ai1, li1I);
  FGIzq.SetBounds(ai1, alto, gi, zAlto);
  FZonaIzq2Sup.SetBounds(ai1 + gi, alto, ai2, li2S);
  FGSepIzq2.Visible := FZonaIzq2Inf.Visible and (ai2 > 0);
  FGSepIzq2.SetBounds(ai1 + gi, alto + li2S, ai2, 5);
  FZonaIzq2Inf.SetBounds(ai1 + gi, alto + li2S + (Ord(FGSepIzq2.Visible) * 5), ai2, li2I);
  FGIzqMid.SetBounds(ai1 + gi + ai2, alto, gim, zAlto);

  FGDerMid.SetBounds(w - ad1 - ad2 - gd - gdm, alto, gdm, zAlto);
  FZonaDer2Sup.SetBounds(w - ad1 - ad2 - gd, alto, ad2, ld2S);
  FGSepDer2.Visible := FZonaDer2Inf.Visible and (ad2 > 0);
  FGSepDer2.SetBounds(w - ad1 - ad2 - gd, alto + ld2S, ad2, 5);
  FZonaDer2Inf.SetBounds(w - ad1 - ad2 - gd, alto + ld2S + (Ord(FGSepDer2.Visible) * 5), ad2, ld2I);
  FGDEr.SetBounds(w - ad1 - gd, alto, gd, zAlto);
  FZonaDer1Sup.SetBounds(w - ad1, alto, ad1, ld1S);
  FGSepDer1.Visible := FZonaDer1Inf.Visible and (ad1 > 0);
  FGSepDer1.SetBounds(w - ad1, alto + ld1S, ad1, 5);
  FZonaDer1Inf.SetBounds(w - ad1, alto + ld1S + (Ord(FGSepDer1.Visible) * 5), ad1, ld1I);

  FGAbajo.SetBounds(0, alto + zAlto, w, gb);

  { abajo 3 secciones con anchos regulables }
  gi := 0; gd := 0;
  if FZonaAbajoIzq.Visible and (FZonaAbajoCen.Visible or FZonaAbajoDer.Visible) then gi := GROSOR_GRIP;
  if FZonaAbajoCen.Visible and FZonaAbajoDer.Visible then gd := GROSOR_GRIP;
  FGAbW1.Visible := (gi > 0) and (ab > 0);
  FGAbW2.Visible := (gd > 0) and (ab > 0);
  if not FGAbW1.Visible then gi := 0;
  if not FGAbW2.Visible then gd := 0;

  n := w - gi - gd; if n < 0 then n := 0;
  if FAbW1 <= 0 then FAbW1 := n div 3;
  if FAbW2 <= 0 then FAbW2 := n div 3;
  bI := 0; bC := 0; bD := 0;
  if FZonaAbajoIzq.Visible and FZonaAbajoCen.Visible and FZonaAbajoDer.Visible then
  begin
    bI := FAbW1; bC := FAbW2; bD := n - bI - bC;
    if bD < 60 then begin bD := 60; bC := n - bI - bD; end;
    if bC < 60 then begin bC := 60; bI := n - bC - bD; end;
  end
  else if FZonaAbajoIzq.Visible and FZonaAbajoCen.Visible then
  begin
    bI := FAbW1; bC := n - bI; bD := 0;
  end
  else if FZonaAbajoIzq.Visible and FZonaAbajoDer.Visible then
  begin
    bI := FAbW1; bC := 0; bD := n - bI;
  end
  else if FZonaAbajoCen.Visible and FZonaAbajoDer.Visible then
  begin
    bI := 0; bC := FAbW2; bD := n - bC;
  end
  else if FZonaAbajoIzq.Visible then bI := n
  else if FZonaAbajoCen.Visible then bC := n
  else if FZonaAbajoDer.Visible then bD := n;
  if bI < 0 then bI := 0; if bC < 0 then bC := 0; if bD < 0 then bD := 0;

  FZonaAbajoIzq.SetBounds(0, h - ab, bI, ab);
  FGAbW1.SetBounds(bI, h - ab, gi, ab);
  FZonaAbajoCen.SetBounds(bI + gi, h - ab, bC, ab);
  FGAbW2.SetBounds(bI + gi + bC, h - ab, gd, ab);
  FZonaAbajoDer.SetBounds(bI + gi + bC + gd, h - ab, w - bI - gi - bC - gd, ab);

  FCentro.SetBounds(ai1 + gi + ai2 + gim, alto, w - ai1 - ai2 - ad1 - ad2 - gi - gim - gd - gdm, zAlto);

  FBarraTabs.SetBounds(0, 0, FCentro.Width, AH_TABS);
  FPestArchivos.SetBounds(0, 0, FCentro.Width, AH_TABS);

  FBarraDoc.SetBounds(0, AH_TABS, FCentro.Width, AH_DOC);
  FPestDoc.SetBounds(0, 0, 180, AH_DOC);
  FLblHerr.SetBounds(190, 7, 240, 18);
  if FLblZoom <> nil then FLblZoom.SetBounds(190, 7, 36, 18);
  if FZoomSpin <> nil then FZoomSpin.SetBounds(230, 3, 70, 24);
  FChkLineas.SetBounds(436, 5, 90, 20);
  FLblIrLinea.SetBounds(534, 7, 52, 18);
  FSpinLinea.SetBounds(590, 3, 72, 24);
  FBtnsDoc[0].SetBounds(FCentro.Width - 8 - 30 - 30, 2, 26, AH_DOC - 4);
  FBtnsDoc[1].SetBounds(FCentro.Width - 8 - 30, 2, 26, AH_DOC - 4);

  FSepDoc.SetBounds(0, AH_TABS + AH_DOC, FCentro.Width, AH_SEP);
  FBarraSub.SetBounds(0, AH_TABS + AH_DOC + AH_SEP, FCentro.Width, AH_DOC);
  FDesIrProc.SetBounds(8, 2, 160, AH_DOC - 4);
  FDesIrComp.SetBounds(8 + 160 + 8, 2, 150, AH_DOC - 4);

  FPropLbl[0].SetBounds(8, 7, 46, 18);
  FPropEdt[0].SetBounds(56, 4, 110, 22);
  FPropLbl[1].SetBounds(172, 7, 46, 18);
  FPropEdt[1].SetBounds(220, 4, 120, 22);
  FPropLbl[2].SetBounds(348, 7, 22, 18);
  FPropSpin[2].SetBounds(372, 3, 52, 24);
  FPropLbl[3].SetBounds(430, 7, 22, 18);
  FPropSpin[3].SetBounds(454, 3, 52, 24);
  FPropLbl[4].SetBounds(512, 7, 38, 18);
  FPropSpin[4].SetBounds(552, 3, 52, 24);
  FPropLbl[5].SetBounds(610, 7, 28, 18);
  FPropSpin[5].SetBounds(640, 3, 52, 24);
  if FPropLblTexto <> nil then FPropLblTexto.SetBounds(700, 7, 34, 18);
  if FPropEdtTexto <> nil then FPropEdtTexto.SetBounds(736, 4, 110, 22);
  if FPropBtnItems <> nil then FPropBtnItems.SetBounds(848, 4, 26, 22);
  if FPropChkMarcado <> nil then FPropChkMarcado.SetBounds(880, 6, 70, 18);
  if FChkFormCentrado <> nil then FChkFormCentrado.SetBounds(310, 5, 80, 20);

  FBtnsSub[0].SetBounds(FCentro.Width - 8 - 26 - 26, 2, 26, AH_DOC - 4);
  FBtnsSub[1].SetBounds(FCentro.Width - 8 - 26, 2, 26, AH_DOC - 4);

  FEstado.SetBounds(0, FCentro.Height - EST, FCentro.Width, EST);
  FEstado.BringToFront;
  if FGIzq <> nil then FGIzq.BringToFront;
  if FGIzqMid <> nil then FGIzqMid.BringToFront;
  if FGDEr <> nil then FGDEr.BringToFront;
  if FGDerMid <> nil then FGDerMid.BringToFront;
  if FGAbajo <> nil then FGAbajo.BringToFront;
  if FGAbW1 <> nil then FGAbW1.BringToFront;
  if FGAbW2 <> nil then FGAbW2.BringToFront;
  if FGSepIzq1 <> nil then FGSepIzq1.BringToFront;
  if FGSepIzq2 <> nil then FGSepIzq2.BringToFront;
  if FGSepDer1 <> nil then FGSepDer1.BringToFront;
  if FGSepDer2 <> nil then FGSepDer2.BringToFront;
  FArea.SetBounds(0, AH_TOP, FCentro.Width, FCentro.Height - AH_TOP - ctx - EST);
  FBarraDer.SetBounds(FArea.Width - 30, 0, 30, FArea.Height);
  FBtnsDer[0].SetBounds(2, 4, 26, 24);
  FBtnsDer[1].SetBounds(2, 32, 26, 24);
  FBtnsDer[2].SetBounds(2, 60, 26, 24);
  FBtnsDer[3].SetBounds(2, 88, 26, 24);
  if FDocumentos <> nil then
    for i := 0 to FDocumentos.Count - 1 do
    begin
      doc := TDocumento(FDocumentos[i]);
      if doc.Editor <> nil then
        doc.Editor.SetBounds(0, 0, FArea.Width - 30, FArea.Height);
      if doc.Hoja <> nil then
        doc.Hoja.SetBounds(0, 0, FArea.Width - 30, FArea.Height);
    end;

  FZonaIzq1Sup.Aplicar; FZonaIzq1Inf.Aplicar; FZonaIzq2Sup.Aplicar; FZonaIzq2Inf.Aplicar;
  FZonaDer1Sup.Aplicar; FZonaDer1Inf.Aplicar; FZonaDer2Sup.Aplicar; FZonaDer2Inf.Aplicar;
  FZonaAbajoIzq.Aplicar; FZonaAbajoCen.Aplicar; FZonaAbajoDer.Aplicar;

  if FFlyout.Visible and Assigned(FFlyoutZona) then
    UbicarFlyout(FFlyoutZona);
end;

procedure TFormPrincipal.FormResize(Sender: TObject);
begin
  Recalcular;
end;

{ ------------------------------------------------------------------ centro }

procedure TFormPrincipal.DoCambioDoc(Sender: TObject);
begin
  if FCambiandoDoc then Exit;
  MostrarDocumento(FPestDoc.Indice);
end;

procedure TFormPrincipal.DoCambioArchivo(Sender: TObject);
begin
  if FCambiandoDoc then Exit;
  ActivarDocumento(FPestArchivos.Indice);
end;

procedure TFormPrincipal.DoCerrarDoc(Sender: TObject);
begin
  CerrarDocumento(FActivo);
end;

function TFormPrincipal.DocumentoActual: TDocumento;
begin
  if (FDocumentos <> nil) and (FActivo >= 0) and (FActivo < FDocumentos.Count) then
    Result := TDocumento(FDocumentos[FActivo])
  else
    Result := nil;
end;

function TFormPrincipal.DocumentoDeEditor(E: TSynEdit): TDocumento;
var
  i: Integer;
  d: TDocumento;
begin
  Result := nil;
  if (E = nil) or (FDocumentos = nil) then Exit;
  for i := 0 to FDocumentos.Count - 1 do
  begin
    d := TDocumento(FDocumentos[i]);
    if d.Editor = E then
    begin
      Result := d;
      Exit;
    end;
  end;
end;

procedure TFormPrincipal.RefrescarPestanasArchivos;
var
  i: Integer;
begin
  if FPestArchivos = nil then Exit;
  FCambiandoDoc := True;
  try
    FPestArchivos.Paginas.Clear;
    if FDocumentos <> nil then
      for i := 0 to FDocumentos.Count - 1 do
        FPestArchivos.Paginas.Add(TDocumento(FDocumentos[i]).NombreMostrar);
    if (FActivo >= 0) and (FActivo < FPestArchivos.Paginas.Count) then
      FPestArchivos.Indice := FActivo;
    FPestArchivos.Invalidate;
  finally
    FCambiandoDoc := False;
  end;
end;

procedure TFormPrincipal.RefrescarPestanasVista;
begin
  if FPestDoc = nil then Exit;
  FPestDoc.Paginas.Clear;
  FPestDoc.Paginas.Add('Codigo');
  if FHoja <> nil then FPestDoc.Paginas.Add('Formulario');
  if FPestDoc.Indice >= FPestDoc.Paginas.Count then FPestDoc.Indice := 0;
  FPestDoc.Invalidate;
end;

procedure TFormPrincipal.SincronizarFormulario;
begin
  if FHoja <> nil then
  begin
    FColocRect := FHoja.FormRect;
    if FChkFormCentrado <> nil then FChkFormCentrado.Checked := FHoja.Centrado;
    if FZoomSpin <> nil then FZoomSpin.Value := Round(FHoja.Zoom * 100);
    if FChkColocCentrado <> nil then FChkColocCentrado.Checked := FColocCentrado;
    DoHojaSelChange(nil);
  end
  else if FChkFormCentrado <> nil then
    FChkFormCentrado.Checked := False;

  if FColocSpin[0] <> nil then
  begin
    FColocSpin[0].Value := FColocRect.Left;
    FColocSpin[1].Value := FColocRect.Top;
    FColocSpin[2].Value := FColocRect.Right - FColocRect.Left;
    FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FPanelColoc <> nil then FPanelColoc.Invalidate;
end;

function TFormPrincipal.NuevoDocumento(ConForm: Boolean; const Texto, Nombre: string;
  const ARect: TRect): Integer;
var
  d: TDocumento;
begin
  d := TDocumento.Create(Self, Texto, Nombre, ConForm, ARect);
  d.SistemaRuta := RutaSistemaDoc(d);
  d.CargarSistema;
  d.Editor.Parent := FArea;
  d.Editor.Visible := False;
  d.Editor.OnStatusChange := EditorStatus;
  d.Editor.OnChange := EditorChange;
  d.Editor.OnGutterClick := DoGutterClick;
  d.Editor.OnSpecialLineColors := EditorSpecialLine;
  d.Editor.PopupMenu := FMenuEditor;
  if d.Hoja <> nil then
  begin
    d.Hoja.Parent := FArea;
    d.Hoja.Visible := False;
    d.Hoja.OnRectChange := DoHojaRectChange;
    d.Hoja.OnSelChange := DoHojaSelChange;
  end;
  FDocumentos.Add(d);
  Result := FDocumentos.Count - 1;
  RefrescarPestanasArchivos;
  ActivarDocumento(Result);
end;

procedure TFormPrincipal.ActivarDocumento(Index: Integer);
var
  d, prev: TDocumento;
  p: TSynGutterLineNumber;
begin
  if FCambiandoDoc then Exit;
  if (FDocumentos = nil) or (Index < 0) or (Index >= FDocumentos.Count) then Exit;

  prev := DocumentoActual;
  if (prev <> nil) and (prev <> TDocumento(FDocumentos[Index])) then
  begin
    prev.Vista := FDoc;
    prev.Editor.Visible := False;
    if prev.Hoja <> nil then prev.Hoja.Visible := False;
  end;

  FActivo := Index;
  d := TDocumento(FDocumentos[Index]);
  FEditor := d.Editor;
  FHoja := d.Hoja;
  FArchivo := d.Archivo;
  FModificado := d.Modificado;

  if d.Hoja <> nil then
  begin
    FColocRect := d.Hoja.FormRect;
    if d.Vista = 1 then FDoc := 1 else FDoc := 0;
  end
  else
    FDoc := 0;

  FLineaDebug := 0;
  FCambiandoDoc := True;
  try
    if (FPestArchivos <> nil) and (FPestArchivos.Indice <> Index) then
      FPestArchivos.Indice := Index;

    RefrescarPestanasVista;

    if FChkLineas <> nil then
    begin
      p := FEditor.Gutter.LineNumberPart;
      if p <> nil then p.Visible := FChkLineas.Checked;
      FEditor.InvalidateGutter;
    end;

    MostrarDocumento(FDoc);
    SincronizarFormulario;
    ActualizarUnidad;
    ActualizarNavegacion;
    RefrescarMarcasDocumento(d);
    if (FEstado <> nil) and (FEditor <> nil) then EditorStatus(FEditor, []);
  finally
    FCambiandoDoc := False;
  end;
  Recalcular;
end;

procedure TFormPrincipal.CerrarDocumento(Index: Integer);
var
  d: TDocumento;
  resp: Integer;
  eraActivo: Boolean;
begin
  if (FDocumentos = nil) or (Index < 0) or (Index >= FDocumentos.Count) then Exit;
  d := TDocumento(FDocumentos[Index]);

  if d.Modificado then
  begin
    resp := MessageDlg('Guardar los cambios de "' + d.Nombre + '"?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if resp = mrCancel then Exit;
    if resp = mrYes then
    begin
      ActivarDocumento(Index);
      DoGuardar(nil);
      if d.Modificado then Exit;
    end;
  end;

  eraActivo := FActivo = Index;
  if eraActivo then
  begin
    FEditor := nil;
    FHoja := nil;
  end;
  d.Editor.OnChange := nil;
  d.Editor.OnStatusChange := nil;
  d.Editor.OnGutterClick := nil;
  d.Editor.OnSpecialLineColors := nil;
  FDocumentos.Delete(Index);
  if eraActivo then
    FActivo := -1
  else if FActivo > Index then
    Dec(FActivo);

  if FDocumentos.Count = 0 then
  begin
    RefrescarPestanasArchivos;
    NuevoDocumento(True, TextoNuevo, 'Sin titulo', Rect(120, 80, 620, 430));
    Exit;
  end;

  if FActivo >= FDocumentos.Count then FActivo := FDocumentos.Count - 1;
  if FActivo < 0 then FActivo := 0;
  RefrescarPestanasArchivos;
  ActivarDocumento(FActivo);
end;

procedure TFormPrincipal.MostrarDocumento(Index: Integer);
var
  d: TDocumento;
begin
  if (Index < 0) or (Index > 1) then Exit;
  if (Index = 1) and (FHoja = nil) then Index := 0;
  FDoc := Index;
  if FEditor <> nil then FEditor.Visible := Index = 0;
  if FHoja <> nil then FHoja.Visible := Index = 1;
  FContexto.Visible := False;
  FCtxLbl.Visible := False;
  if Index = 1 then
  begin
    FContexto.Visible := True;
    FCtxLbl.Visible := FHoja.SelComp < 0;
  end;
  if (FPestDoc <> nil) and (FPestDoc.Indice <> Index) then
  begin
    FCambiandoDoc := True;
    try
      FPestDoc.Indice := Index;
    finally
      FCambiandoDoc := False;
    end;
  end;
  RefrescarInspectorLateral;

  if Index = 0 then
  begin
    FLblHerr.Caption := 'Herramientas bisicas de codigo';
    FLblHerr.Visible := True;
    if FLblZoom <> nil then FLblZoom.Visible := False;
    if FZoomSpin <> nil then FZoomSpin.Visible := False;
    if FChkFormCentrado <> nil then FChkFormCentrado.Visible := False;
    FBtnsDer[0].Caption := '='; FBtnsDer[0].Hint := 'Estructura'; FBtnsDer[0].Font.Name := 'Segoe UI';
    FBtnsDer[1].Caption := '?'; FBtnsDer[1].Hint := 'Buscar'; FBtnsDer[1].Font.Name := 'Segoe UI';
    FBtnsDer[2].Caption := 'R'; FBtnsDer[2].Hint := 'Recargar'; FBtnsDer[2].Font.Name := 'Segoe UI';
    FBtnsDer[3].Caption := '...'; FBtnsDer[3].Hint := 'Mas acciones'; FBtnsDer[3].Font.Name := 'Segoe UI';
  end
  else
  begin
    FLblHerr.Caption := 'Herramientas bisicas de formulario';
    FLblHerr.Visible := False;
    if FLblZoom <> nil then FLblZoom.Visible := True;
    if FZoomSpin <> nil then
    begin
      FZoomSpin.Visible := True;
      if FHoja <> nil then FZoomSpin.Value := Round(FHoja.Zoom * 100);
    end;
    if FChkFormCentrado <> nil then FChkFormCentrado.Visible := True;
    FBtnsDer[0].Caption := 'S'; FBtnsDer[0].Hint := 'Seleccionar'; FBtnsDer[0].Font.Name := 'Segoe UI';
    FBtnsDer[1].Caption := 'A'; FBtnsDer[1].Hint := 'Alinear'; FBtnsDer[1].Font.Name := 'Segoe UI';
    FBtnsDer[2].Caption := 'R'; FBtnsDer[2].Hint := 'Actualizar'; FBtnsDer[2].Font.Name := 'Segoe UI';
    FBtnsDer[3].Caption := '...'; FBtnsDer[3].Hint := 'Mas acciones'; FBtnsDer[3].Font.Name := 'Segoe UI';
  end;
  FBtnsDer[0].Invalidate; FBtnsDer[1].Invalidate;
  FBtnsDer[2].Invalidate; FBtnsDer[3].Invalidate;

  FDesIrProc.Visible := Index = 0;
  FDesIrComp.Visible := Index = 0;
  FChkLineas.Visible := Index = 0;
  FLblIrLinea.Visible := Index = 0;
  FSpinLinea.Visible := Index = 0;
  FPropLbl[0].Visible := Index = 1;
  FPropLbl[1].Visible := Index = 1;
  FPropLbl[2].Visible := Index = 1;
  FPropLbl[3].Visible := Index = 1;
  FPropLbl[4].Visible := Index = 1;
  FPropLbl[5].Visible := Index = 1;
  FPropEdt[0].Visible := Index = 1;
  FPropEdt[1].Visible := Index = 1;
  FPropSpin[2].Visible := Index = 1;
  FPropSpin[3].Visible := Index = 1;
  FPropSpin[4].Visible := Index = 1;
  FPropSpin[5].Visible := Index = 1;
  if FPropLblTexto <> nil then FPropLblTexto.Visible := Index = 1;
  if FPropEdtTexto <> nil then FPropEdtTexto.Visible := Index = 1;
  if FPropChkMarcado <> nil then FPropChkMarcado.Visible := Index = 1;
  if FPropBtnItems <> nil then FPropBtnItems.Visible := Index = 1;
  if FChkFormCentrado <> nil then FChkFormCentrado.Visible := Index = 1;

  d := DocumentoActual;
  if d <> nil then d.Vista := Index;

  if (Index = 0) and (FEditor <> nil) and FEditor.CanFocus and Showing then
    FEditor.SetFocus;
  Recalcular;
end;

procedure TFormPrincipal.DoIrProc(Sender: TObject);
begin
  if (FDesIrProc.ItemIndex >= 0) and (FDesIrProc.ItemIndex < FDesIrProc.Items.Count) then
    IrA(FDesIrProc.Items[FDesIrProc.ItemIndex]);
end;

procedure TFormPrincipal.DoIrComp(Sender: TObject);
var
  idx: Integer;
begin
  if FHoja = nil then Exit;
  idx := FDesIrComp.ItemIndex;
  if idx <= 0 then
  begin
    FHoja.SelComp := -1;
    MostrarDocumento(1);
    DoHojaSelChange(nil);
    FHoja.Invalidate;
    Exit;
  end;
  idx := idx - 1;
  if (idx >= 0) and (idx < FHoja.CompCount) then
  begin
    FHoja.SelComp := idx;
    MostrarDocumento(1);
    DoHojaSelChange(nil);
    FHoja.Invalidate;
  end;
end;

procedure TFormPrincipal.DoLineasClick(Sender: TObject);
var
  p: TSynGutterLineNumber;
begin
  if FEditor = nil then Exit;
  p := FEditor.Gutter.LineNumberPart;
  if Assigned(p) then
    p.Visible := FChkLineas.Checked;
  FEditor.InvalidateGutter;
end;

procedure TFormPrincipal.DoSpinEnter(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  cc: TDesComp;
begin
  if Key <> VK_RETURN then Exit;
  Key := 0;
  if Sender = FSpinLinea then
  begin
    DoIrLinea(Sender);
    Exit;
  end;
  if (Sender = FColocSpin[0]) or (Sender = FColocSpin[1]) or (Sender = FColocSpin[2]) or (Sender = FColocSpin[3]) then
  begin
    FColocRect.Left := FColocSpin[0].Value;
    FColocRect.Top := FColocSpin[1].Value;
    FColocRect.Right := FColocRect.Left + FColocSpin[2].Value;
    FColocRect.Bottom := FColocRect.Top + FColocSpin[3].Value;
    if FPropSpin[2] <> nil then
    begin
      FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
      FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
    end;
    if FHoja <> nil then begin FHoja.FormRect := FColocRect; FHoja.Invalidate; end;
    FPanelColoc.Invalidate;
    Exit;
  end;
  if (Sender = FPropSpin[2]) or (Sender = FPropSpin[3]) or (Sender = FPropSpin[4]) or (Sender = FPropSpin[5]) then
  begin
    if (FHoja <> nil) and (FHoja.SelComp >= 0) then
    begin
      cc := FHoja.Comps[FHoja.SelComp];
      cc.R := Rect(FPropSpin[2].Value, FPropSpin[3].Value,
        FPropSpin[2].Value + FPropSpin[4].Value, FPropSpin[3].Value + FPropSpin[5].Value);
      FHoja.Comps[FHoja.SelComp] := cc;
      FHoja.Invalidate;
    end
    else
    begin
      FColocRect.Left := FPropSpin[2].Value;
      FColocRect.Top := FPropSpin[3].Value;
      FColocRect.Right := FColocRect.Left + FPropSpin[4].Value;
      FColocRect.Bottom := FColocRect.Top + FPropSpin[5].Value;
      if FColocSpin[0] <> nil then
      begin
        FColocSpin[0].Value := FColocRect.Left; FColocSpin[1].Value := FColocRect.Top;
        FColocSpin[2].Value := FPropSpin[4].Value; FColocSpin[3].Value := FPropSpin[5].Value;
      end;
      if FHoja <> nil then begin FHoja.FormRect := FColocRect; FHoja.Invalidate; end;
      FPanelColoc.Invalidate;
    end;
    Exit;
  end;
  { Propiedades numricas: por ahora solo aceptan el valor al pulsar Enter }
  if (FEditor <> nil) and FEditor.CanFocus and Showing then
    FEditor.SetFocus;
end;

procedure TFormPrincipal.DoIrLinea(Sender: TObject);
var
  n: Integer;
begin
  if FEditor = nil then Exit;
  n := FSpinLinea.Value;
  if n < 1 then n := 1;
  if n > FEditor.Lines.Count then n := FEditor.Lines.Count;
  FEditor.CaretY := n;
  FEditor.CaretX := 1;
  if FEditor.CanFocus and Showing then
    FEditor.SetFocus;
end;

procedure TFormPrincipal.IrA(const Nombre: string);
var
  i: Integer;
  s: string;
begin
  if FEditor = nil then Exit;
  s := LowerCase(Nombre);
  for i := 0 to FEditor.Lines.Count - 1 do
    if Pos(s, LowerCase(FEditor.Lines[i])) > 0 then
    begin
      FEditor.CaretY := i + 1;
      FEditor.CaretX := 1;
      if FEditor.CanFocus and Showing then
        FEditor.SetFocus;
      Exit;
    end;
end;

function NombreRutina(const S: string): string;
var
  p: Integer;
begin
  p := Pos(' ', S);
  Result := Trim(Copy(S, p + 1, MaxInt));
  p := Pos('(', Result);
  if p > 0 then Result := Copy(Result, 1, p - 1);
  p := Pos(';', Result);
  if p > 0 then Result := Copy(Result, 1, p - 1);
  Result := Trim(Result);
end;

procedure TFormPrincipal.ActualizarNavegacion;
var
  i: Integer;
  s, l: string;
begin
  if (FEditor = nil) or (FDesIrProc = nil) then Exit;
  FDesIrProc.Items.Clear;
  for i := 0 to FEditor.Lines.Count - 1 do
  begin
    s := Trim(FEditor.Lines[i]);
    l := LowerCase(s);
    if (Pos('procedure ', l) = 1) or (Pos('function ', l) = 1) or
       (Pos('constructor ', l) = 1) then
      FDesIrProc.Items.Add(NombreRutina(s));
  end;
  FDesIrComp.Items.Clear;
  if FHoja <> nil then
  begin
    FDesIrComp.Items.Add(FHoja.Titulo + ' (formulario)');
    for i := 0 to FHoja.CompCount - 1 do
      FDesIrComp.Items.Add(FHoja.Comps[i].Nombre + ': ' + FHoja.Comps[i].Tipo);
  end;
end;

procedure TFormPrincipal.EditorStatus(Sender: TObject; Changes: TSynStatusChanges);
var
  i: Integer;
  s, l, nom: string;
begin
  if (FEditor = nil) or (FEstado = nil) then Exit;
  if (Sender is TSynEdit) and (TSynEdit(Sender) <> FEditor) then Exit;
  FEstado.Poner(0, Format('Linea %d', [FEditor.CaretY]));
  FEstado.Poner(1, Format('Columna %d', [FEditor.CaretX]));
  FEstado.Poner(2, Format('%d de %d lineas', [FEditor.CaretY, FEditor.Lines.Count]));
  if (FSpinLinea <> nil) and (FSpinLinea.MaxValue <> FEditor.Lines.Count) then
    FSpinLinea.MaxValue := FEditor.Lines.Count;

  s := '';
  for i := FEditor.CaretY - 1 downto 0 do
  begin
    l := LowerCase(Trim(FEditor.Lines[i]));
    if (Pos('procedure ', l) = 1) or (Pos('function ', l) = 1) or
       (Pos('constructor ', l) = 1) then
    begin
      s := NombreRutina(Trim(FEditor.Lines[i]));
      Break;
    end;
  end;
  if FArchivo = '' then nom := 'Sin titulo' else nom := ExtractFileName(FArchivo);
  if s = '' then
    FEstado.Poner(3, 'Unidad: ' + nom)
  else
    FEstado.Poner(3, 'Unidad: ' + nom + ' - ' + s);

  FEstado.Poner(5, FormatDateTime('dd/mm/yyyy', Now));
  FEstado.Poner(6, FormatDateTime('hh:nn:ss', Now));
end;

procedure TFormPrincipal.EditorChange(Sender: TObject);
var
  d: TDocumento;
begin
  if Sender is TSynEdit then d := DocumentoDeEditor(TSynEdit(Sender)) else d := nil;
  if d <> nil then
  begin
    d.Modificado := True;
    if d = DocumentoActual then
    begin
      FModificado := True;
      ActualizarUnidad;
    end;
  end;
  if FEstado <> nil then FEstado.Poner(4, 'Detalles: modificado');
end;

{ -------------------------------------------------------------------- menus }

procedure TFormPrincipal.DoPaleta(Sender: TObject);
var
  s, tipo: string;
begin
  s := '';
  if Sender is TSpeedButton then
  begin
    s := TSpeedButton(Sender).Hint;
    if s = '' then s := TSpeedButton(Sender).Caption;
  end
  else if Sender is TBotonTema then s := TBotonTema(Sender).Caption;
  if s = '' then Exit;
  tipo := '';
  { Standard }
  if s = 'Label' then tipo := 'Label'
  else if s = 'Edit' then tipo := 'Edit'
  else if s = 'Memo' then tipo := 'Memo'
  else if s = 'Button' then tipo := 'Button'
  else if s = 'CheckBox' then tipo := 'CheckBox'
  else if s = 'RadioButton' then tipo := 'RadioButton'
  else if s = 'ListBox' then tipo := 'ListBox'
  else if s = 'ComboBox' then tipo := 'ComboBox'
  else if s = 'ScrollBar' then tipo := 'ScrollBar'
  else if s = 'GroupBox' then tipo := 'GroupBox'
  else if s = 'RadioGroup' then tipo := 'RadioGroup'
  else if s = 'CheckGroup' then tipo := 'CheckGroup'
  else if s = 'Panel' then tipo := 'Panel'
  else if s = 'Frame' then tipo := 'Frame'
  { Additional }
  else if s = 'BitBtn' then tipo := 'Button'
  else if s = 'SpeedButton' then tipo := 'Button'
  else if s = 'StaticText' then tipo := 'Label'
  else if s = 'Image' then tipo := 'Image'
  else if s = 'Shape' then tipo := 'Shape'
  else if s = 'Bevel' then tipo := 'Bevel'
  else if s = 'PaintBox' then tipo := 'Image'
  else if s = 'Notebook' then tipo := 'Tabs'
  else if s = 'LabeledEdit' then tipo := 'Edit'
  else if s = 'Splitter' then tipo := 'Splitter'
  else if s = 'TrayIcon' then tipo := 'TrayIcon'
  else if s = 'TrackBar' then tipo := 'TrackBar'
  else if s = 'ProgressBar' then tipo := 'Progress'
  else if s = 'SpinEdit' then tipo := 'Spin'
  else if s = 'FloatSpinEdit' then tipo := 'Spin'
  { Common controls }
  else if s = 'PageControl' then tipo := 'Tabs'
  else if s = 'TabControl' then tipo := 'Tabs'
  else if s = 'TreeView' then tipo := 'TreeView'
  else if s = 'ListView' then tipo := 'ListView'
  else if s = 'StatusBar' then tipo := 'StatusBar'
  else if s = 'ToolBar' then tipo := 'ToolBar'
  else if s = 'CoolBar' then tipo := 'ToolBar'
  else if s = 'UpDown' then tipo := 'Spin'
  else if s = 'HeaderControl' then tipo := 'ListView'
  else if s = 'Calendar' then tipo := 'Calendar'
  { Dialogs / misc }
  else if s = 'OpenDialog' then tipo := 'OpenDialog'
  else if s = 'SaveDialog' then tipo := 'SaveDialog'
  else if s = 'SelectDirectoryDialog' then tipo := 'SelectDirDialog'
  else if s = 'ColorDialog' then tipo := 'ColorDialog'
  else if s = 'FontDialog' then tipo := 'FontDialog'
  else if s = 'FindDialog' then tipo := 'FindDialog'
  else if s = 'ReplaceDialog' then tipo := 'ReplaceDialog'
  else if s = 'OpenPictureDialog' then tipo := 'OpenDialog'
  else if s = 'SavePictureDialog' then tipo := 'SaveDialog'
  else if s = 'Timer' then tipo := 'Timer'
  else if s = 'IdleTimer' then tipo := 'Timer'
  else if s = 'ActionList' then tipo := 'ActionList'
  else if s = 'MainMenu' then tipo := 'MainMenu'
  else if s = 'PopupMenu' then tipo := 'PopupMenu'
  else if s = 'ValueListEditor' then tipo := 'ValueListEditor'
  else if s = 'StringGrid' then tipo := 'StringGrid'
  else if s = 'DrawGrid' then tipo := 'StringGrid'
  else if s = 'PairSplitter' then tipo := 'Panel'
  else if s = 'ColorBox' then tipo := 'ComboBox'
  else if s = 'ColorListBox' then tipo := 'ListBox'
  else if s = 'MaskEdit' then tipo := 'Edit'
  else if s = 'ToggleBox' then tipo := 'Button'
  else if s = 'ScrollBox' then tipo := 'Panel'
  else if s = 'ApplicationProperties' then tipo := 'ApplicationProperties'
  else if s = 'TaskDialog' then tipo := 'TaskDialog'
  else
    tipo := s; { componente LCL conocido: placeholder generico }

  if (tipo <> '') and (FHoja <> nil) then
  begin
    MostrarDocumento(1);
    FHoja.CompNuevo := tipo;
    FHoja.Cursor := crCross;
  end;
  Accion('colocar ' + s);
end;

procedure TFormPrincipal.PonerGlyph(B: TSpeedButton; const Simbolo, Pista: string; AColor: TColor);
var
  bmp: TBitmap;
  r: TRect;
  ts: TSize;
begin
  B.Caption := '';
  B.Hint := Pista;
  B.ShowHint := True;
  B.Flat := True;
  B.Spacing := 0;
  B.Margin := 0;
  B.Glyph.Transparent := True;
  B.Glyph.TransparentColor := clFuchsia;

  bmp := TBitmap.Create;
  try
    bmp.SetSize(24, 24);
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.Brush.Color := clFuchsia; { transparente }
    bmp.Canvas.FillRect(Rect(0,0,24,24));
    bmp.Canvas.Brush.Color := TemaActual.PanelAlt;
    bmp.Canvas.Pen.Color := TemaActual.Borde;
    bmp.Canvas.RoundRect(1, 1, 23, 23, 4, 4);
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Font.Name := 'Segoe UI';
    bmp.Canvas.Font.Size := 7;
    bmp.Canvas.Font.Style := [fsBold];
    bmp.Canvas.Font.Color := TemaActual.Texto;
    ts := bmp.Canvas.TextExtent(Simbolo);
    bmp.Canvas.TextOut((24 - ts.cx) div 2, (24 - ts.cy) div 2, Simbolo);
    B.Glyph.Assign(bmp);
  finally
    bmp.Free;
  end;
end;

procedure TFormPrincipal.DoPaletaTab(Sender: TObject);
var
  k: Integer;
  procedure S(i: Integer; const Simbolo, Pista: string; C: TColor);
  begin
    PonerGlyph(FCompBtns[i], Simbolo, Pista, C);
  end;
  procedure Limpiar(desde: Integer);
  var j: Integer;
  begin
    for j := desde to 11 do
    begin
      FCompBtns[j].Glyph.Clear;
      FCompBtns[j].Caption := '';
      FCompBtns[j].Hint := '';
      FCompBtns[j].ShowHint := False;
      FCompBtns[j].Enabled := False;
    end;
  end;
begin
  for k := 0 to 11 do begin FCompBtns[k].Enabled := True; FCompBtns[k].ShowHint := True; end;
  case FPaletaTabs.Indice of
    0: begin { Standard }
      S(0,'Mn','MainMenu',$D0D0D0);  S(1,'Pm','PopupMenu',$D0D0D0);
      S(2,'Bt','Button',$70B0FF);     S(3,'Lb','Label',$FFB070);
      S(4,'Ed','Edit',$80D080);        S(5,'Me','Memo',$B0A0D0);
      S(6,'Tg','ToggleBox',$A0C0FF);  S(7,'Ck','CheckBox',$A0D070);
      S(8,'Rb','RadioButton',$70C0D0); S(9,'Ls','ListBox',$D0A070);
      S(10,'Cb','ComboBox',$D0B070);   S(11,'Sb','ScrollBar',$C0C0C0);
    end;
    1: begin { Additional }
      S(0,'Bb','BitBtn',$70B0FF);      S(1,'Sp','SpeedButton',$90B0D0);
      S(2,'St','StaticText',$FFB070);  S(3,'Im','Image',$D080B0);
      S(4,'Sh','Shape',$E0C0A0);       S(5,'Bv','Bevel',$B0B0B0);
      S(6,'Pb','PaintBox',$D0D0A0);    S(7,'Nb','Notebook',$C0A070);
      S(8,'Le','LabeledEdit',$80D080); S(9,'Sl','Splitter',$B0B0B0);
      S(10,'Ty','TrayIcon',$C0D0FF);   S(11,'Pn','Panel',$C0C0C0);
    end;
    2: begin { Common Controls }
      S(0,'Pc','PageControl',$C0A070); S(1,'Pr','ProgressBar',$70C070);
      S(2,'Tk','TrackBar',$A0D0A0);    S(3,'Tv','TreeView',$80B080);
      S(4,'Lv','ListView',$B090B0);    S(5,'Sb','StatusBar',$D0D0D0);
      S(6,'Tb','ToolBar',$C0C8D0);     S(7,'Cb','CoolBar',$C0C8D0);
      S(8,'Ud','UpDown',$90C0C0);      S(9,'Hc','HeaderControl',$B0C0D0);
      S(10,'Tc','TabControl',$C0A070); S(11,'Cl','Calendar',$A0D0FF);
    end;
    3: begin { Dialogs }
      S(0,'Od','OpenDialog',$A0C0FF);  S(1,'Sd','SaveDialog',$A0FFA0);
      S(2,'Dd','SelectDirectoryDialog',$C0D0FF); S(3,'Cd','ColorDialog',$FFA0A0);
      S(4,'Fd','FontDialog',$FFD0A0);  S(5,'Fi','FindDialog',$D0D0A0);
      S(6,'Rd','ReplaceDialog',$D0D0A0); S(7,'Op','OpenPictureDialog',$A0C0FF);
      S(8,'Sp','SavePictureDialog',$A0FFA0); S(9,'Td','TaskDialog',$FFC0C0);
      Limpiar(10);
    end;
    4: begin { Menus / containers }
      S(0,'Gb','GroupBox',$A0C0A0);    S(1,'Rg','RadioGroup',$90C0B0);
      S(2,'Cg','CheckGroup',$A0D0A0);  S(3,'Sx','ScrollBox',$D0D0D0);
      S(4,'Fr','Frame',$D8D0C0);       S(5,'Al','ActionList',$D0D0D0);
      S(6,'Tm','Timer',$FFE0A0);       S(7,'It','IdleTimer',$FFE0A0);
      S(8,'Ap','ApplicationProperties',$E0E0E0); S(9,'Vl','ValueListEditor',$D0C0E0);
      Limpiar(10);
    end;
    5: begin { System / Data / Misc }
      S(0,'Sg','StringGrid',$A0A0D0);  S(1,'Dg','DrawGrid',$A0A0D0);
      S(2,'Ps','PairSplitter',$C0C0C0);S(3,'Cx','ColorBox',$FFA0A0);
      S(4,'Cl','ColorListBox',$FFA0A0);S(5,'Mk','MaskEdit',$80D080);
      S(6,'Se','SpinEdit',$90C0C0);    S(7,'Fs','FloatSpinEdit',$90C0C0);
      S(8,'Ts','ToggleBox',$A0C0FF);   S(9,'Ce','ComboBoxEx',$D0B070);
      Limpiar(10);
    end;
  else
    Limpiar(0);
  end;
end;
procedure TFormPrincipal.ActualizarUnidad;
var
  d: TDocumento;
  nombre: string;
begin
  d := DocumentoActual;
  if d = nil then Exit;
  nombre := d.NombreMostrar;
  if (FPestArchivos <> nil) and (FActivo >= 0) and (FActivo < FPestArchivos.Paginas.Count) then
    if FPestArchivos.Paginas[FActivo] <> nombre then
    begin
      FPestArchivos.Paginas[FActivo] := nombre;
      FPestArchivos.Invalidate;
    end;
  if FEstado <> nil then
    FEstado.Poner(3, 'Unidad: ' + nombre);
end;

procedure TFormPrincipal.GuardarEn(const Ruta: string);
var
  d: TDocumento;
begin
  d := DocumentoActual;
  if d = nil then Exit;
  AlinearComentarios(d.Editor);
  d.Editor.Lines.SaveToFile(Ruta);
  d.Archivo := Ruta;
  d.Nombre := ExtractFileName(Ruta);
  d.Modificado := False;
  d.SistemaRuta := RutaSistemaDoc(d);
  d.GuardarSistema;
  FArchivo := Ruta;
  FModificado := False;
  FDirProyecto := IncludeTrailingPathDelimiter(ExtractFileDir(Ruta));
  FExeSalida := IncludeTrailingPathDelimiter(FDirProyecto) + ChangeFileExt(ExtractFileName(Ruta), '.exe');
  RefrescarPestanasArchivos;
  ActualizarUnidad;
  if FEstado <> nil then
    FEstado.Poner(4, 'Detalles: guardado ' + ExtractFileName(Ruta));
end;

procedure TFormPrincipal.DoNuevo(Sender: TObject);
var
  f: TForm;
  lb: TListBox;
  lbl: TLabel;
  bOk, bCancel: TBotonTema;
  tipo, i, n, idx: Integer;
  d: TDocumento;
  nombreBase, nombre, codigo, dirTpl: string;
  conForm: Boolean;
  plantillas: TStringList;
  sr: TSearchRec;
  sl: TStringList;
begin
  plantillas := TStringList.Create;
  f := TForm.CreateNew(Self);
  sl := TStringList.Create;
  try
    f.Caption := 'Nuevo archivo';
    f.BorderStyle := bsDialog;
    f.SetBounds(0, 0, 460, 340);
    f.Position := poOwnerFormCenter;
    f.Color := TemaActual.Panel;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;
    f.Font.Color := TemaActual.Texto;

    lbl := TLabel.Create(f); lbl.Parent := f; lbl.Caption := 'Selecciona una plantilla:';
    lbl.SetBounds(18, 16, 400, 20); lbl.Font.Color := TemaActual.TextoSuave;

    lb := TListBox.Create(f); lb.Parent := f; lb.SetBounds(18, 40, 412, 210);
    lb.Color := TemaActual.PanelAlt; lb.Font.Color := TemaActual.Texto;
    lb.Items.Add('Programa de consola');
    lb.Items.Add('Programa con formulario');
    lb.Items.Add('Unidad');
    lb.Items.Add('Archivo vacio');

    dirTpl := IncludeTrailingPathDelimiter(DirDatos) + 'plantillas';
    ForceDirectories(dirTpl);
    if FindFirst(dirTpl + PathDelim + '*.pas', faAnyFile, sr) = 0 then
    begin
      repeat
        if (sr.Attr and faDirectory) = 0 then
        begin
          plantillas.Add(dirTpl + PathDelim + sr.Name);
          lb.Items.Add('Plantilla: ' + ChangeFileExt(sr.Name, ''));
        end;
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
    if FindFirst(dirTpl + PathDelim + '*.pp', faAnyFile, sr) = 0 then
    begin
      repeat
        if (sr.Attr and faDirectory) = 0 then
        begin
          plantillas.Add(dirTpl + PathDelim + sr.Name);
          lb.Items.Add('Plantilla: ' + ChangeFileExt(sr.Name, ''));
        end;
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
    if FindFirst(dirTpl + PathDelim + '*.lpr', faAnyFile, sr) = 0 then
    begin
      repeat
        if (sr.Attr and faDirectory) = 0 then
        begin
          plantillas.Add(dirTpl + PathDelim + sr.Name);
          lb.Items.Add('Plantilla: ' + ChangeFileExt(sr.Name, ''));
        end;
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;

    dirTpl := IncludeTrailingPathDelimiter(ExtractFileDir(ParamStr(0))) + 'plantillas';
    if DirectoryExists(dirTpl) then
    begin
      if FindFirst(dirTpl + PathDelim + '*.pas', faAnyFile, sr) = 0 then
      begin
        repeat
          if (sr.Attr and faDirectory) = 0 then
          begin
            plantillas.Add(dirTpl + PathDelim + sr.Name);
            lb.Items.Add('Plantilla: ' + ChangeFileExt(sr.Name, ''));
          end;
        until FindNext(sr) <> 0;
        FindClose(sr);
      end;
      if FindFirst(dirTpl + PathDelim + '*.pp', faAnyFile, sr) = 0 then
      begin
        repeat
          if (sr.Attr and faDirectory) = 0 then
          begin
            plantillas.Add(dirTpl + PathDelim + sr.Name);
            lb.Items.Add('Plantilla: ' + ChangeFileExt(sr.Name, ''));
          end;
        until FindNext(sr) <> 0;
        FindClose(sr);
      end;
    end;

    lb.ItemIndex := 0;

    bOk := TBotonTema.Create(f); bOk.Parent := f; bOk.Caption := 'Crear'; bOk.SetBounds(236, 266, 94, 30);
    bOk.OnClick := DoModalOk; bOk.Destacado := True; bOk.Tag := 1;
    bCancel := TBotonTema.Create(f); bCancel.Parent := f; bCancel.Caption := 'Cancelar'; bCancel.SetBounds(336, 266, 94, 30);
    bCancel.OnClick := DoModalOk; bCancel.Tag := 2;

    if f.ShowModal <> mrOk then Exit;
    tipo := lb.ItemIndex;

    conForm := tipo = 1;
    codigo := '';
    nombreBase := 'Sin titulo';
    if tipo = 0 then
    begin
      nombreBase := 'Programa';
      codigo := 'program Programa;' + LineEnding + '{$mode delphi}' + LineEnding + LineEnding + 'begin' + LineEnding + 'end.' + LineEnding;
    end
    else if tipo = 1 then
    begin
      nombreBase := 'Formulario';
      codigo := 'program Formulario;' + LineEnding + '{$mode delphi}' + LineEnding + LineEnding + 'begin' + LineEnding + 'end.' + LineEnding;
    end
    else if tipo = 2 then
    begin
      nombreBase := 'Unidad';
      codigo := 'unit Unidad;' + LineEnding + '{$mode delphi}' + LineEnding + LineEnding + 'interface' + LineEnding + LineEnding + 'implementation' + LineEnding + LineEnding + 'end.' + LineEnding;
    end
    else if tipo = 3 then
    begin
      nombreBase := 'Sin titulo';
      codigo := '';
    end
    else if (tipo - 4 >= 0) and (tipo - 4 < plantillas.Count) then
    begin
      nombreBase := ChangeFileExt(ExtractFileName(plantillas[tipo - 4]), '');
      try
        sl.LoadFromFile(plantillas[tipo - 4]);
        codigo := sl.Text;
      except
        on E: Exception do
        begin
          MessageDlg('No se pudo cargar la plantilla:'#13#10 + E.Message, mtError, [mbOK], 0);
          Exit;
        end;
      end;
      conForm := FileExists(ChangeFileExt(plantillas[tipo - 4], '.lfm'));
    end;
  finally
    sl.Free;
    f.Free;
    plantillas.Free;
  end;

  n := 1;
  for i := 0 to FDocumentos.Count - 1 do
  begin
    d := TDocumento(FDocumentos[i]);
    if (d.Archivo = '') and (Pos(nombreBase, d.Nombre) = 1) then Inc(n);
  end;
  nombre := nombreBase;
  if n > 1 then nombre := nombreBase + IntToStr(n);

  if tipo = 0 then
    codigo := StringReplace(codigo, 'program Programa;', 'program ' + nombre + ';', [])
  else if tipo = 1 then
    codigo := StringReplace(codigo, 'program Formulario;', 'program ' + nombre + ';', [])
  else if tipo = 2 then
    codigo := StringReplace(codigo, 'unit Unidad;', 'unit ' + nombre + ';', []);

  idx := NuevoDocumento(conForm, codigo, nombre, Rect(120, 80, 620, 430));
  if conForm and (idx >= 0) and (idx < FDocumentos.Count) then
  begin
    d := TDocumento(FDocumentos[idx]);
    if d.Hoja <> nil then d.Hoja.Titulo := nombre;
  end;
  if FEstado <> nil then FEstado.Poner(4, 'Detalles: archivo nuevo (' + nombreBase + ')');
end;

function TFormPrincipal.AbrirRuta(const Ruta: string): Integer;
var
  i, idx: Integer;
  doc: TDocumento;
  sl: TStringList;
  conForm: Boolean;
  texto: string;
begin
  Result := -1;
  if (Ruta = '') or not FileExists(Ruta) then Exit;

  { si ya esta abierto, solo lo activamos }
  for i := 0 to FDocumentos.Count - 1 do
  begin
    doc := TDocumento(FDocumentos[i]);
    if (doc.Archivo <> '') and SameFileName(doc.Archivo, Ruta) then
    begin
      ActivarDocumento(i);
      Result := i;
      Exit;
    end;
  end;

  sl := TStringList.Create;
  try
    try
      sl.LoadFromFile(Ruta);
      texto := sl.Text;
    except
      on E: Exception do
      begin
        MessageDlg('No se pudo abrir el archivo:'#13#10 + E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;
  finally
    sl.Free;
  end;

  conForm := FileExists(ChangeFileExt(Ruta, '.lfm')) or (Pos('class(TForm)', texto) > 0);
  idx := NuevoDocumento(conForm, texto, ExtractFileName(Ruta),
    Rect(120, 80, 620, 430));
  doc := TDocumento(FDocumentos[idx]);
  doc.Archivo := Ruta;
  doc.Nombre := ExtractFileName(Ruta);
  doc.Modificado := False;
  doc.SistemaRuta := RutaSistemaDoc(doc);
  doc.CargarSistema;
  if doc.Hoja <> nil then
    doc.Hoja.Titulo := ChangeFileExt(ExtractFileName(Ruta), '');
  ActivarDocumento(idx);
  Result := idx;
end;

procedure TFormPrincipal.DoAbrir(Sender: TObject);
var
  dlg: TOpenDialog;
  idx: Integer;
begin
  dlg := TOpenDialog.Create(nil);
  try
    dlg.Title := 'Abrir archivo';
    dlg.Filter := 'Pascal (*.pas;*.pp;*.lpr)|*.pas;*.pp;*.lpr|Proyecto Desart (*.desart)|*.desart|Todos los archivos (*.*)|*.*';
    if FDirProyecto <> '' then dlg.InitialDir := FDirProyecto;
    if not dlg.Execute then Exit;
    if LowerCase(ExtractFileExt(dlg.FileName)) = '.desart' then
    begin
      AbrirArchivoProyecto(dlg.FileName);
      Exit;
    end;
    idx := AbrirRuta(dlg.FileName);
    if idx >= 0 then
    begin
      FDirProyecto := IncludeTrailingPathDelimiter(ExtractFileDir(dlg.FileName));
      FExeSalida := IncludeTrailingPathDelimiter(FDirProyecto) + ChangeFileExt(ExtractFileName(dlg.FileName), '.exe');
      { si hay proyecto.desart en la carpeta, cargarlo }
      if (FProyectoArchivo = '') and FileExists(IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.desart') then
      begin
        FProyectoArchivo := IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.desart';
        CargarProyecto;
      end;
      if FEstado <> nil then
        FEstado.Poner(4, 'Detalles: abierto ' + ExtractFileName(dlg.FileName));
    end;
  finally
    dlg.Free;
  end;
end;

procedure TFormPrincipal.AbrirArchivoProyecto(const Ruta: string);
var
  ini: TIniFile;
  main: string;
  i, r: Integer;
  hayMod: Boolean;
begin
  if (Ruta = '') or (not FileExists(Ruta)) then Exit;
  { cerrar proyecto/documentos anteriores }
  if FDocumentos <> nil then
  begin
    hayMod := False;
    for i := 0 to FDocumentos.Count - 1 do
      if TDocumento(FDocumentos[i]).Modificado then begin hayMod := True; Break; end;
    if hayMod then
    begin
      r := MessageDlg('Hay archivos sin guardar. Guardar antes de abrir otro proyecto?',
        mtConfirmation, [mbYes, mbNo, mbCancel], 0);
      if r = mrCancel then Exit;
      if r = mrYes then GuardarTodos;
    end;
    FEditor := nil;
    FHoja := nil;
    FActivo := -1;     while FDocumentos.Count > 0 do       FDocumentos.Delete(FDocumentos.Count - 1);     RefrescarPestanasArchivos;
  end;
  FProyectoArchivo := '';
  FProyectoArchivo := Ruta;
  CargarProyecto;
  ini := TIniFile.Create(Ruta);
  try
    main := Trim(ini.ReadString('Proyecto', 'ArchivoPrincipal', ''));
  finally
    ini.Free;
  end;
  if (main <> '') and FileExists(main) then
    AbrirRuta(main)
  else if (main <> '') and FileExists(IncludeTrailingPathDelimiter(ExtractFileDir(Ruta)) + ExtractFileName(main)) then
    AbrirRuta(IncludeTrailingPathDelimiter(ExtractFileDir(Ruta)) + ExtractFileName(main));
  if FEstado <> nil then
  if (DocumentoActual <> nil) and (DocumentoActual.Hoja <> nil) then
    MostrarDocumento(1);
    FEstado.Poner(4, 'Detalles: proyecto abierto ' + ExtractFileName(Ruta));
end;

procedure TFormPrincipal.DoAbrirProyecto(Sender: TObject);
var
  dlg: TOpenDialog;
begin
  dlg := TOpenDialog.Create(nil);
  try
    dlg.Title := 'Abrir proyecto Desart';
    dlg.Filter := 'Proyecto Desart (*.desart)|*.desart|Todos los archivos (*.*)|*.*';
    if FDirProyecto <> '' then dlg.InitialDir := FDirProyecto;
    if not dlg.Execute then Exit;
    AbrirArchivoProyecto(dlg.FileName);
  finally
    dlg.Free;
  end;
end;

procedure TFormPrincipal.DoGuardarProyecto(Sender: TObject);
begin
  GuardarProyecto;
  if FEstado <> nil then
    FEstado.Poner(4, 'Detalles: proyecto guardado ' + ExtractFileName(FProyectoArchivo));
end;

procedure TFormPrincipal.DoNuevoProyecto(Sender: TObject);
var
  f: TForm;
  lblNombre, lblDir, lblTipo: TLabel;
  edtNombre, edtDir: TEdit;
  cbTipo: TComboBox;
  bOk, bCancel: TBotonTema;
  nombre, dirBase, dirProy, rutaProj, rutaMain, codigo: string;
  conForm: Boolean;
  i, r: Integer;
  hayMod: Boolean;
  sl: TStringList;
begin
  f := TForm.CreateNew(Self);
  try
    f.Caption := 'Nuevo proyecto';
    f.BorderStyle := bsDialog;
    f.SetBounds(0, 0, 520, 260);
    f.Position := poOwnerFormCenter;
    f.Color := TemaActual.Panel;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;
    f.Font.Color := TemaActual.Texto;

    lblNombre := TLabel.Create(f); lblNombre.Parent := f; lblNombre.Caption := 'Nombre del proyecto:';
    lblNombre.SetBounds(18, 18, 200, 20); lblNombre.Font.Color := TemaActual.TextoSuave;
    edtNombre := TEdit.Create(f); edtNombre.Parent := f; edtNombre.SetBounds(18, 40, 470, 24);
    edtNombre.Text := 'Proyecto1'; edtNombre.Color := TemaActual.PanelAlt; edtNombre.Font.Color := TemaActual.Texto;

    lblDir := TLabel.Create(f); lblDir.Parent := f; lblDir.Caption := 'Carpeta base:';
    lblDir.SetBounds(18, 74, 200, 20); lblDir.Font.Color := TemaActual.TextoSuave;
    edtDir := TEdit.Create(f); edtDir.Parent := f; edtDir.SetBounds(18, 96, 470, 24);
    edtDir.Text := FDirProyecto; edtDir.Color := TemaActual.PanelAlt; edtDir.Font.Color := TemaActual.Texto;

    lblTipo := TLabel.Create(f); lblTipo.Parent := f; lblTipo.Caption := 'Tipo:';
    lblTipo.SetBounds(18, 130, 200, 20); lblTipo.Font.Color := TemaActual.TextoSuave;
    cbTipo := TComboBox.Create(f); cbTipo.Parent := f; cbTipo.SetBounds(18, 152, 240, 24);
    cbTipo.Style := csDropDownList;
    cbTipo.Items.Add('Programa de consola');
    cbTipo.Items.Add('Programa con formulario');
    cbTipo.ItemIndex := 0;
    cbTipo.Color := TemaActual.PanelAlt; cbTipo.Font.Color := TemaActual.Texto;

    bOk := TBotonTema.Create(f); bOk.Parent := f; bOk.Caption := 'Crear'; bOk.SetBounds(308, 186, 90, 30); bOk.OnClick := DoModalOk; bOk.Destacado := True; bOk.Tag := 1;
    bCancel := TBotonTema.Create(f); bCancel.Parent := f; bCancel.Caption := 'Cancelar'; bCancel.SetBounds(408, 186, 90, 30); bCancel.OnClick := DoModalOk; bCancel.Tag := 2;

    if f.ShowModal <> mrOk then Exit;

    nombre := Trim(edtNombre.Text);
    if nombre = '' then nombre := 'Proyecto1';
    dirBase := Trim(edtDir.Text);
    if dirBase = '' then dirBase := FDirProyecto;
    dirProy := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(dirBase) + nombre);
    ForceDirectories(dirProy);

    { cerrar proyecto/documentos anteriores }
    if FDocumentos <> nil then
    begin
      hayMod := False;
      for i := 0 to FDocumentos.Count - 1 do
        if TDocumento(FDocumentos[i]).Modificado then begin hayMod := True; Break; end;
      if hayMod then
      begin
        r := MessageDlg('Hay archivos sin guardar. Guardar antes de crear el nuevo proyecto?',
          mtConfirmation, [mbYes, mbNo, mbCancel], 0);
        if r = mrCancel then Exit;
        if r = mrYes then GuardarTodos;
      end;
      FEditor := nil;
      FHoja := nil;
      FActivo := -1;       while FDocumentos.Count > 0 do         FDocumentos.Delete(FDocumentos.Count - 1);       RefrescarPestanasArchivos;
    end;
    FProyectoArchivo := '';

    rutaProj := dirProy + 'proyecto.desart';
    rutaMain := dirProy + LowerCase(nombre) + '.pas';
    conForm := cbTipo.ItemIndex = 1;

    sl := TStringList.Create;
    try
      if conForm then
      begin
        { programa principal (.lpr) }
        sl.Add('program ' + LowerCase(nombre) + ';');
        sl.Add('{ objfpc}{+}');
        sl.Add('');
        sl.Add('uses');
        sl.Add('  Interfaces, Forms, u' + LowerCase(nombre) + ';');
        sl.Add('');
        sl.Add('begin');
        sl.Add('  RequireDerivedFormResource := True;');
        sl.Add('  Application.Scaled := True;');
        sl.Add('  Application.Initialize;');
        sl.Add('  Application.CreateForm(TF' + nombre + ', F' + nombre + ');');
        sl.Add('  Application.Run;');
        sl.Add('end.');
        sl.SaveToFile(dirProy + LowerCase(nombre) + '.lpr');
        sl.Clear;
        { unidad del formulario (.pas) - estructura LCL }
        sl.Add('unit u' + LowerCase(nombre) + ';');
        sl.Add('{ objfpc}{+}');
        sl.Add('');
        sl.Add('interface');
        sl.Add('');
        sl.Add('uses');
        sl.Add('  Classes, SysUtils, Forms, Controls, Graphics, Dialogs;');
        sl.Add('');
        sl.Add('type');
        sl.Add('  TF' + nombre + ' = class(TForm)');
        sl.Add('  private');
        sl.Add('');
        sl.Add('  public');
        sl.Add('');
        sl.Add('  end;');
        sl.Add('');
        sl.Add('var');
        sl.Add('  F' + nombre + ': TF' + nombre + ';');
        sl.Add('');
        sl.Add('implementation');
        sl.Add('');
        sl.Add('{ *.lfm}');
        sl.Add('');
        sl.Add('end.');
        sl.SaveToFile(rutaMain);
      end
      else
      begin
        sl.Add('program ' + LowerCase(nombre) + ';');
        sl.Add('{ objfpc}{+}');
        sl.Add('');
        sl.Add('uses');
        sl.Add('  SysUtils;');
        sl.Add('');
        sl.Add('begin');
        sl.Add('  WriteLn(''Hola desde ' + nombre + ''');');
        sl.Add('end.');
        sl.SaveToFile(rutaMain);
      end;
    finally
      sl.Free;
    end;

    FProyectoArchivo := rutaProj;
    FDirProyecto := dirProy;
    FExeSalida := dirProy + LowerCase(nombre) + '.exe';
    if FNotas <> nil then FNotas.Lines.Text := 'Notas de ' + nombre + '...';
    if FTodoList <> nil then begin FTodoList.Clear; FTodoList.Items.Add('Primera tarea'); FTodoList.Checked[0] := False; end;
    GuardarProyecto;

    AbrirRuta(rutaMain);
    if conForm then
    begin
      if (DocumentoActual <> nil) and (DocumentoActual.Hoja <> nil) then
        DocumentoActual.Hoja.Titulo := 'F' + nombre;
      MostrarDocumento(1);
    end;
    if FEstado <> nil then FEstado.Poner(4, 'Detalles: proyecto creado ' + nombre);
  finally
    f.Free;
  end;
end;

procedure TFormPrincipal.RestaurarArchivos;
var
  ini: TIniFile;
  ruta, s: string;
  i, n, activo, idx: Integer;
  abiertos: TStringList;
begin
  if FDocumentos = nil then Exit;
  ruta := IncludeTrailingPathDelimiter(DirDatos) + 'layout.ini';
  if not FileExists(ruta) then Exit;
  ini := TIniFile.Create(ruta);
  abiertos := TStringList.Create;
  try
    n := ini.ReadInteger('Archivos', 'Count', 0);
    if n <= 0 then Exit;
    for i := 0 to n - 1 do
    begin
      s := ini.ReadString('Archivos', 'Archivo' + IntToStr(i), '');
      if (s <> '') and FileExists(s) then abiertos.Add(s);
    end;
    if abiertos.Count = 0 then Exit;

    activo := ini.ReadInteger('Archivos', 'Activo', 0);

    { descartamos el documento vacio inicial }
    FEditor := nil;
    FHoja := nil;
    FActivo := -1;
    while FDocumentos.Count > 0 do
      FDocumentos.Delete(0);
    RefrescarPestanasArchivos;

    idx := -1;
    for i := 0 to abiertos.Count - 1 do
      idx := AbrirRuta(abiertos[i]);

    if idx >= 0 then
    begin
      if (activo < 0) or (activo >= FDocumentos.Count) then activo := 0;
      ActivarDocumento(activo);
    end
    else
      NuevoDocumento(True, TextoNuevo, 'Sin titulo', Rect(120, 80, 620, 430));
  finally
    abiertos.Free;
    ini.Free;
  end;
end;

function TFormPrincipal.GuardarTodos: Boolean;
var
  i: Integer;
  d: TDocumento;
begin
  Result := True;
  if FDocumentos = nil then Exit;
  for i := 0 to FDocumentos.Count - 1 do
  begin
    d := TDocumento(FDocumentos[i]);
    if d.Modificado then
    begin
      ActivarDocumento(i);
      DoGuardar(nil);
      if d.Modificado then Exit(False);
    end;
  end;
end;

procedure TFormPrincipal.DoGuardarComo(Sender: TObject);
var
  dlg: TSaveDialog;
  d: TDocumento;
begin
  d := DocumentoActual;
  if d = nil then Exit;
  dlg := TSaveDialog.Create(nil);
  try
    dlg.Title := 'Guardar archivo Pascal';
    dlg.Filter := 'Pascal (*.pas)|*.pas|Unidad (*.pp)|*.pp|Programa (*.lpr)|*.lpr|Todos los archivos (*.*)|*.*';
    dlg.DefaultExt := 'pas';
    if d.Archivo <> '' then
    begin
      dlg.InitialDir := ExtractFileDir(d.Archivo);
      dlg.FileName := ExtractFileName(d.Archivo);
    end
    else
    begin
      dlg.InitialDir := FDirProyecto;
      dlg.FileName := d.Nombre + '.pas';
    end;
    if not dlg.Execute then Exit;
    try
      GuardarEn(dlg.FileName);
    except
      on E: Exception do
        MessageDlg('No se pudo guardar el archivo:'#13#10 + E.Message, mtError, [mbOK], 0);
    end;
  finally
    dlg.Free;
  end;
end;

procedure TFormPrincipal.DoGuardar(Sender: TObject);
var
  d: TDocumento;
begin
  d := DocumentoActual;
  if d = nil then Exit;
  if d.Archivo = '' then
    DoGuardarComo(nil)
  else
    try
      GuardarEn(d.Archivo);
    except
      on E: Exception do
        MessageDlg('No se pudo guardar el archivo:'#13#10 + E.Message, mtError, [mbOK], 0);
    end;
  if FProyectoArchivo <> '' then GuardarProyecto;
end;

function EsLineaTraza(const S: string): Boolean;
var
  u: string;
begin
  u := UpperCase(TrimLeft(S));
  Result := (Pos('[INFO]', u) = 1) or (Pos('[ADVERTENCIA]', u) = 1) or
            (Pos('[ERROR]', u) = 1) or (Pos('[CRITICO]', u) = 1);
end;

procedure TFormPrincipal.AgregarMensaje(const S: string);
var
  l: string;
begin
  l := S;
  if (l <> '') and (l[Length(l)] = #13) then SetLength(l, Length(l) - 1);
  if FMensajes <> nil then
  begin
    FMensajes.Lines.Add(l);
    FMensajes.SelStart := Length(FMensajes.Text);
    FMensajes.SelLength := 0;
  end;
  if (FTrazas <> nil) and EsLineaTraza(l) then
  begin
    FTrazas.Lines.Add(l);
    FTrazas.SelStart := Length(FTrazas.Text);
    FTrazas.SelLength := 0;
  end;
end;

function IdentValido(const S: string): Boolean;
var
  c: Char;
begin
  Result := S <> '';
  if not Result then Exit;
  if not (S[1] in ['a'..'z', 'A'..'Z', '_']) then
  begin
    Result := False;
    Exit;
  end;
  for c in S do
    if not (c in ['a'..'z', 'A'..'Z', '0'..'9', '_']) then
    begin
      Result := False;
      Exit;
    end;
end;

{ Extrae los nombres declarados en la rutina que contiene Linea (1-based).
  FPC 3.2.2 no expone los locales al scope de gdb (info locals -> "No locals"),
  pero si permite imprimirlos por nombre; por eso los leemos del fuente. }
function VariablesDeRutina(Fuente: TStrings; Linea: Integer): TStringList;
var
  i, inicio, cuerpo, p, q: Integer;
  lt, s, decl, hdr: string;
  tmp: TStringList;

  procedure AgregarDecl(const D: string);
  var k: Integer; nom: string;
  begin
    tmp.Delimiter := ',';
    tmp.StrictDelimiter := True;
    tmp.DelimitedText := D;
    for k := 0 to tmp.Count - 1 do
    begin
      nom := Trim(tmp[k]);
      if Pos('const ', LowerCase(nom)) = 1 then
        nom := Trim(Copy(nom, 7, MaxInt))
      else if Pos('var ', LowerCase(nom)) = 1 then
        nom := Trim(Copy(nom, 5, MaxInt))
      else if Pos('out ', LowerCase(nom)) = 1 then
        nom := Trim(Copy(nom, 5, MaxInt));
      if (nom = 'var') or (nom = 'const') or (nom = 'out') then Continue;
      if IdentValido(nom) and (Result.IndexOf(nom) < 0) then
        Result.Add(nom);
    end;
  end;

  procedure AgregarLineaVar(const L: string);
  var pp: Integer;
  begin
    pp := Pos(':', L);
    if pp > 0 then AgregarDecl(Copy(L, 1, pp - 1));
  end;

begin
  Result := TStringList.Create;
  Result.CaseSensitive := False;
  tmp := TStringList.Create;
  try
    inicio := 0;
    for i := Linea - 1 downto 1 do
    begin
      lt := LowerCase(Trim(Fuente[i - 1]));
      if ((Pos('procedure ', lt) = 1) or (Pos('function ', lt) = 1) or
          (Pos('constructor ', lt) = 1) or (Pos('destructor ', lt) = 1)) and
         (Pos(' forward', lt) = 0) then
      begin
        inicio := i;
        Break;
      end;
    end;
    if inicio > 0 then
    begin
      hdr := LowerCase(Trim(Fuente[inicio - 1]));
      if Pos('function ', hdr) = 1 then
        if Result.IndexOf('Result') < 0 then Result.Add('Result');
      if (Pos('.', hdr) > 0) or (Pos('constructor ', hdr) = 1) or (Pos('destructor ', hdr) = 1) then
        if Result.IndexOf('Self') < 0 then Result.Add('Self');
      cuerpo := 0;
      for i := inicio to Fuente.Count do
      begin
        lt := LowerCase(Trim(Fuente[i - 1]));
        if (lt = 'begin') or (Pos('begin ', lt) = 1) then
        begin
          cuerpo := i;
          Break;
        end;
      end;
      if cuerpo = 0 then cuerpo := Fuente.Count + 1;
      s := '';
      for i := inicio to cuerpo - 1 do
      begin
        s := s + ' ' + Fuente[i - 1];
        if Pos(')', s) > 0 then Break;
      end;
      p := Pos('(', s);
      if p > 0 then
      begin
        decl := Copy(s, p + 1, MaxInt);
        q := Pos(')', decl);
        if q > 0 then decl := Copy(decl, 1, q - 1);
        while decl <> '' do
        begin
          q := Pos(';', decl);
          if q = 0 then
          begin
            AgregarLineaVar(decl);
            Break;
          end;
          AgregarLineaVar(Copy(decl, 1, q - 1));
          decl := Copy(decl, q + 1, MaxInt);
        end;
      end;
      for i := inicio + 1 to cuerpo - 1 do
      begin
        lt := LowerCase(Trim(Fuente[i - 1]));
        if (lt = '') or (lt = 'var') or (lt = 'const') or (lt = 'type') or
           (lt = 'label') or (Pos('{', lt) = 1) or (Pos('//', lt) = 1) or
           (Pos('(*', lt) = 1) or (Pos('procedure ', lt) = 1) or
           (Pos('function ', lt) = 1) then Continue;
        if Pos(':', lt) > 0 then AgregarLineaVar(Trim(Fuente[i - 1]));
      end;
    end
    else
    begin
      cuerpo := 0;
      for i := 1 to Fuente.Count do
      begin
        lt := LowerCase(Trim(Fuente[i - 1]));
        if (lt = 'begin') or (Pos('begin ', lt) = 1) or
           (Pos('procedure ', lt) = 1) or (Pos('function ', lt) = 1) or
           (Pos('constructor ', lt) = 1) or (Pos('destructor ', lt) = 1) then
        begin
          cuerpo := i;
          Break;
        end;
      end;
      if cuerpo = 0 then cuerpo := Fuente.Count + 1;
      for i := 1 to cuerpo - 1 do
      begin
        lt := LowerCase(Trim(Fuente[i - 1]));
        if (lt = 'var') or (Pos('var ', lt) = 1) then Continue;
        if (lt = '') or (Pos('{', lt) = 1) or (Pos('//', lt) = 1) or
           (Pos('program ', lt) = 1) or (Pos('unit ', lt) = 1) or
           (Pos('uses ', lt) = 1) or (lt = 'uses') then Continue;
        if Pos(':', lt) > 0 then AgregarLineaVar(Trim(Fuente[i - 1]));
      end;
    end;
  finally
    tmp.Free;
  end;
end;

function FiltrarRuidoGDB(const S: string): string;
var
  resto, linea: string;
  p: Integer;
begin
  Result := '';
  resto := S;
  while resto <> '' do
  begin
    p := Pos(#10, resto);
    if p = 0 then
    begin
      linea := resto;
      resto := '';
      if (Pos('Internal error: pc', linea) = 0) and (Trim(linea) <> '[DESART-PASO]') then
        Result := Result + linea;
    end
    else
    begin
      linea := Copy(resto, 1, p - 1);
      resto := Copy(resto, p + 1, MaxInt);
      if (Pos('Internal error: pc', linea) = 0) and (Trim(linea) <> '[DESART-PASO]') then
        Result := Result + linea + #10;
    end;
  end;
end;

function MapearOriginal(Mapa: TStringList; LineaInstr: Integer): Integer;
var
  j, v, sig, ant: Integer;
begin
  Result := LineaInstr;
  if Mapa = nil then Exit;
  sig := MaxInt;
  ant := -1;
  for j := 0 to Mapa.Count - 1 do
  begin
    v := PtrInt(Mapa.Objects[j]);
    if v = LineaInstr then
    begin
      Result := StrToIntDef(Mapa[j], LineaInstr);
      Exit;
    end;
    if (v > LineaInstr) and (v < sig) then
    begin
      sig := v;
      Result := StrToIntDef(Mapa[j], LineaInstr);
    end;
    if (v < LineaInstr) and (v > ant) then
      ant := v;
  end;
  if sig = MaxInt then
  begin
    Result := LineaInstr;
    for j := 0 to Mapa.Count - 1 do
      if PtrInt(Mapa.Objects[j]) = ant then
      begin
        Result := StrToIntDef(Mapa[j], LineaInstr);
        Break;
      end;
  end;
end;

procedure TFormPrincipal.ProcesarSalidaTexto(const S: string);
var
  p, hit: Integer;
  linea: string;
  esParada: Boolean;
begin
  FMensajesBuf := FMensajesBuf + S;
  repeat
    p := Pos(#10, FMensajesBuf);
    if p = 0 then Break;
    linea := Copy(FMensajesBuf, 1, p - 1);
    Delete(FMensajesBuf, 1, p);
    if Trim(linea) = '[DESART-PASO]' then
      FinPasoAuto;
    if FDepurando then
    begin
      if (Pos('exited normally', linea) > 0) or (Pos('exited with code', linea) > 0) then
        FDebugFin := True;
      if Pos('received signal', linea) > 0 then
      begin
        FSenalPendiente := True;
        EscribirConsola('[DEPURADOR] Senal: ' + Trim(linea));
        if FEstado <> nil then FEstado.Poner(4, 'Detalles: senal del depurador');
      end;
      esParada := Pos('hit Breakpoint', linea) > 0;
      hit := LineaDeParada(linea);
      if (hit > 0) or ((Copy(TrimLeft(linea), 1, 2) = '0x') and (Pos(' in ', linea) > 0)) then
        FUltimaUbicacion := linea;
      if hit > 0 then
      begin
        hit := MapearOriginal(FMapaLineas, hit);
        FLineaDebug := hit;
        if FEditor <> nil then
        begin
          FEditor.CaretY := hit;
          FEditor.CaretX := 1;
          FEditor.EnsureCursorPosVisible;
          FEditor.Invalidate;
        end;
        if FEstado <> nil then
          FEstado.Poner(4, 'Detalles: parada en linea ' + IntToStr(hit));
        if esParada or FSenalPendiente then
        begin
          FSenalPendiente := False;
          FUltimoFueBreakpoint := esParada;
          MostrarLocales(hit);
        end;
      end;
    end;
    if (Trim(linea) <> '[DESART-PASO]') and (Pos('Internal error: pc', linea) = 0) then
      AgregarMensaje(linea);
  until False;
end;

procedure TFormPrincipal.EscribirConsola(const S: string);
var
  sl: TStringList;
  i: Integer;
begin
  if FConsola = nil then Exit;
  sl := TStringList.Create;
  try
    sl.Text := S;
    for i := 0 to sl.Count - 1 do
    begin
      FConsola.Lines.Add(sl[i]);
      AgregarMensaje(sl[i]);
    end;
  finally
    sl.Free;
  end;
  FConsola.SelStart := Length(FConsola.Text);
  FConsola.SelLength := 0;
end;

procedure TFormPrincipal.LimpiarDiagnostico;
begin
  if FDiag <> nil then FDiag.Items.Clear;
end;

function TFormPrincipal.RutaFPC: string;
const
  Candidatos: array[0..3] of string = (
    'fpc.exe',
    'E:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe',
    'C:\FPC\3.2.2\bin\x86_64-win64\fpc.exe',
    'C:\FPC\3.2.2\bin\i386-win32\fpc.exe');
var
  i: Integer;
  p: string;
begin
  if (FFpcRuta <> '') and FileExists(FFpcRuta) then
  begin
    Result := FFpcRuta;
    Exit;
  end;
  p := FileSearch('fpc.exe', GetEnvironmentVariable('PATH'));
  if p <> '' then
  begin
    Result := p;
    Exit;
  end;
  Result := 'fpc.exe';
  for i := 1 to High(Candidatos) do
    if FileExists(Candidatos[i]) then
    begin
      Result := Candidatos[i];
      Exit;
    end;
end;

function TFormPrincipal.RutaGDB: string;
const
  Candidatos: array[0..3] of string = (
    'gdb.exe',
    'E:\lazarus\fpc\3.2.2\bin\x86_64-win64\gdb.exe',
    'C:\Program Files\Debugging Tools for Windows\gdb.exe',
    'C:\Users\Desart\AppData\Local\Microsoft\WinGet\Packages\BrechtSanders.WinLibs.POSIX.UCRT_Microsoft.Winget.Source_8wekyb3d8bbwe\mingw64\bin\gdb.exe');
var
  i: Integer;
  p: string;
begin
  if (FGdbRuta <> '') and FileExists(FGdbRuta) then
  begin
    Result := FGdbRuta;
    Exit;
  end;
  p := FileSearch('gdb.exe', GetEnvironmentVariable('PATH'));
  if p <> '' then
  begin
    Result := p;
    Exit;
  end;
  Result := 'gdb.exe';
  for i := 1 to High(Candidatos) do
    if FileExists(Candidatos[i]) then
    begin
      Result := Candidatos[i];
      Exit;
    end;
end;

function TFormPrincipal.TraducirError(const S: string): string;
begin
  Result := S;
  Result := StringReplace(Result, 'Identifier not found', 'Identificador no encontrado', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Syntax error', 'Error de sintaxis', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Unexpected end of file', 'Fin de archivo inesperado', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Illegal expression', 'Expresin no vilida', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Incompatible types', 'Tipos incompatibles', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Wrong number of parameters', 'Nmero de parimetros incorrecto', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Cannot find unit', 'No se encuentra la unidad', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Cannot open file', 'No se puede abrir el archivo', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Expected', 'Se esperaba', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'Error:', 'Error:', [rfReplaceAll]);
  Result := StringReplace(Result, 'Fatal:', 'Fatal:', [rfReplaceAll]);
  Result := StringReplace(Result, 'Warning:', 'Aviso:', [rfReplaceAll]);
  Result := StringReplace(Result, 'Note:', 'Nota:', [rfReplaceAll]);
  Result := StringReplace(Result, 'Hint:', 'Sugerencia:', [rfReplaceAll]);
end;

function TFormPrincipal.EjecutarProceso(const Exe: string; const Args: array of string;
  out Salida: string; out Codigo: Integer): Boolean;
var
  P: TProcess;
  i, n: Integer;
  buf: array[0..8191] of AnsiChar;
  s: string;
begin
  Result := False;
  Codigo := -1;
  Salida := '';
  P := TProcess.Create(nil);
  try
    P.Executable := Exe;
    P.Options := [poUsePipes, poStderrToOutPut];
    for i := Low(Args) to High(Args) do
      P.Parameters.Add(Args[i]);
    try
      P.Execute;
    except
      on E: Exception do
      begin
        Salida := 'No se pudo iniciar el compilador: ' + E.Message;
        Exit;
      end;
    end;
    while P.Running or (P.Output.NumBytesAvailable > 0) do
    begin
      n := P.Output.NumBytesAvailable;
      while n > 0 do
      begin
        if n > SizeOf(buf) then n := SizeOf(buf);
        n := P.Output.Read(buf, n);
        if n <= 0 then Break;
        SetLength(s, n);
        Move(buf[0], s[1], n);
        Salida := Salida + s;
        n := P.Output.NumBytesAvailable;
      end;
      if P.Running then Dormir(10);
    end;
    P.WaitOnExit;
    Codigo := P.ExitCode;
    Result := True;
  finally
    P.Free;
  end;
end;

function TFormPrincipal.LineaDeBreak(const Salida: string): Integer;
var
  sl: TStringList;
  i: Integer;
  s: string;
  p, q, r: Integer;
begin
  Result := 0;
  sl := TStringList.Create;
  try
    sl.Text := Salida;
    for i := 0 to sl.Count - 1 do
    begin
      s := sl[i];
      if Pos('hit Breakpoint', s) > 0 then
      begin
        p := Pos(' at ', s);
        if p > 0 then
        begin
          s := Copy(s, p + 4, MaxInt);
          q := Pos(')', s);
          if q > 0 then s := Copy(s, 1, q - 1);
          r := 0;
          for q := Length(s) downto 1 do
            if s[q] = ':' then
            begin
              r := q;
              Break;
            end;
          if r > 0 then
            Result := StrToIntDef(Copy(s, r + 1, MaxInt), 0);
        end;
      end;
    end;
  finally
    sl.Free;
  end;
end;

function TFormPrincipal.LineaDeParada(const S: string): Integer;
var
  s2: string;
  p, q, r, i: Integer;
begin
  Result := 0;
  s2 := S;
  while Copy(s2, 1, 6) = '(gdb) ' do
    Delete(s2, 1, 6);
  if (Pos('hit Breakpoint', s2) > 0) or (Copy(s2, 1, 10) = 'Breakpoint') then
  begin
    p := Pos(' at ', s2);
    if p > 0 then
    begin
      s2 := Copy(s2, p + 4, MaxInt);
      q := Pos(')', s2);
      if q > 0 then s2 := Copy(s2, 1, q - 1);
      r := 0;
      for i := Length(s2) downto 1 do
        if s2[i] = ':' then
        begin
          r := i;
          Break;
        end;
      if r > 0 then
        Result := StrToIntDef(Copy(s2, r + 1, MaxInt), 0);
    end;
  end
  else
  begin
    i := 1;
    while (i <= Length(s2)) and (s2[i] in ['0'..'9']) do
      Inc(i);
    if (i > 1) and (i <= Length(s2)) and (s2[i] = #9) then
      Result := StrToIntDef(Copy(s2, 1, i - 1), 0);
  end;
end;

function TFormPrincipal.IniciarDepurador: Boolean;
var
  gdb, src: string;
  lineaOrig, lineaMap, idx: Integer;
  i: Integer;
begin
  Result := False;
  gdb := RutaGDB;
  if not FileExists(gdb) then
  begin
    EscribirConsola('No se encontro el depurador (gdb): ' + gdb);
    Exit;
  end;
  src := IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.pas';
  FDepurador := TDepuradorGDB.Create;
  if not FDepurador.Iniciar(gdb, FExeSalida, FDirProyecto) then
  begin
    FreeAndNil(FDepurador);
    EscribirConsola('No se pudo iniciar gdb.');
    Exit;
  end;
  FDepurador.Comando('set pagination off');
  FDepurador.Comando('set confirm off');
  FDepurador.Cargar(FExeSalida);
  if (DocumentoActual <> nil) and (DocumentoActual.Breakpoints <> nil) then
  begin
    for i := 0 to DocumentoActual.Breakpoints.Count - 1 do
    begin
      if TBreakpoint(DocumentoActual.Breakpoints[i]).Activo then
      begin
        lineaOrig := TBreakpoint(DocumentoActual.Breakpoints[i]).Linea;
        lineaMap := lineaOrig;
        if FMapaLineas <> nil then
        begin
          idx := FMapaLineas.IndexOf(IntToStr(lineaOrig));
          if idx >= 0 then lineaMap := PtrInt(FMapaLineas.Objects[idx]);
        end;
        FDepurador.Breakpoint(src, lineaMap);
      end;
    end;
  end;
  FDepurador.Ejecutar;
  FDepurando := True;
  FDebugFin := False;
  FPasoAuto := False;
  FSenalPendiente := False;
  Result := True;
end;

procedure TFormPrincipal.ParsearDiagnostico(const Salida: string);
var
  sl: TStringList;
  i, p1, p2, p3, num: Integer;
  linea, resto: string;
begin
  if FDiag = nil then Exit;
  sl := TStringList.Create;
  try
    sl.Text := Salida;
    for i := 0 to sl.Count - 1 do
    begin
      linea := sl[i];
      p1 := Pos('(', linea);
      if p1 = 0 then Continue;
      p2 := Pos(',', Copy(linea, p1, MaxInt));
      p3 := Pos(')', Copy(linea, p1, MaxInt));
      if (p2 = 0) or (p3 = 0) then Continue;
      p2 := p1 + p2 - 1;
      p3 := p1 + p3 - 1;
      num := StrToIntDef(Trim(Copy(linea, p1 + 1, p2 - p1 - 1)), 0);
      resto := Trim(Copy(linea, p3 + 1, MaxInt));
      if (Pos('Error:', resto) = 1) or (Pos('Fatal:', resto) = 1) or
         (Pos('Warning:', resto) = 1) or (Pos('Note:', resto) = 1) or
         (Pos('Hint:', resto) = 1) then
      begin
        if num > 0 then
          FDiag.Items.AddObject(Format('Linea %d: %s', [num, TraducirError(resto)]), TObject(PtrInt(num)))
        else
          FDiag.Items.AddObject(TraducirError(resto), nil);
      end;
    end;
  finally
    sl.Free;
  end;
end;

function TFormPrincipal.InstrumentarFuente(const Src: string; Doc: TDocumento): string;
begin
  if FMapaLineas <> nil then FMapaLineas.Clear;
  if Doc = nil then Result := Src
  else Result := UInstrumentar.InstrumentarFuente(Src, Doc.Trazas, Doc.Sistema, FMapaLineas);
end;

function TFormPrincipal.CompilarProyecto: Boolean;
var
  fuente, salida, cmd: string;
  exitcode: Integer;
  ok: Boolean;
begin
  Result := False;
  FCompilado := False;
  if FEditor = nil then Exit;
  if FDepurar then FModoBuild := 0;
  if DocumentoActual <> nil then DocumentoActual.SincronizarTrazas;
  if (DocumentoActual <> nil) and (DocumentoActual.Archivo <> '') and DocumentoActual.Modificado then
  begin
    try
      GuardarEn(DocumentoActual.Archivo);
    except
      on E: Exception do
        EscribirConsola('Aviso: no se pudo guardar antes de compilar: ' + E.Message);
    end;
  end;
  ForceDirectories(FDirProyecto);
  fuente := IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.pas';
  if (DocumentoActual <> nil) and (DocumentoActual.Trazas <> nil) and
     (DocumentoActual.Sistema <> nil) and DocumentoActual.Sistema.Creado and
     DocumentoActual.Sistema.Activo and (DocumentoActual.Trazas.Count > 0) then
  begin
    with TStringList.Create do
    try
      Text := InstrumentarFuente(FEditor.Lines.Text, DocumentoActual);
      SaveToFile(fuente);
      SaveToFile(IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto_instrumentado.pas');
    finally
      Free;
    end;
  end
  else
  begin
    if FMapaLineas <> nil then FMapaLineas.Clear;
    FEditor.Lines.SaveToFile(fuente);
  end;
  LimpiarDiagnostico;
  if FConsola <> nil then FConsola.Lines.Clear;
  if FTrazas <> nil then FTrazas.Lines.Clear;
  if FMensajes <> nil then FMensajes.Lines.Clear;
  FMensajesBuf := '';
  cmd := RutaFPC;
  EscribirConsola('Compilando: ' + fuente);
  EscribirConsola('Compilador: ' + cmd);
  salida := '';
  exitcode := -1;
  if FModoBuild = 0 then
    ok := EjecutarProceso(cmd,
      ['-Mdelphi', '-gl', '-g', '-vw',
       '-FE' + FDirProyecto, '-FU' + FDirProyecto,
       '-o' + FExeSalida, fuente],
      salida, exitcode)
  else
    ok := EjecutarProceso(cmd,
      ['-Mdelphi', '-CX', '-XX', '-Xs',
       '-FE' + FDirProyecto, '-FU' + FDirProyecto,
       '-o' + FExeSalida, fuente],
      salida, exitcode);
  if salida <> '' then
    EscribirConsola(salida);
  ParsearDiagnostico(salida);
  if ok and (exitcode = 0) then
  begin
    if FileExists(FExeSalida) then
    begin
      FCompilado := True;
      EscribirConsola('Compilacin correcta.');
      FEstado.Poner(4, 'Detalles: compilacin correcta');
    end
    else
    begin
      EscribirConsola('Compilacin correcta, pero no se gener ejecutable (es una unit?).');
      FEstado.Poner(4, 'Detalles: compilado sin ejecutable');
    end;
  end
  else
  begin
    EscribirConsola('Compilacin fallida (codigo ' + IntToStr(exitcode) + ').');
    FEstado.Poner(4, 'Detalles: compilacin fallida');
  end;
  Result := FCompilado;
end;

procedure TFormPrincipal.DoCompilar(Sender: TObject);
begin
  CompilarProyecto;
end;

procedure TFormPrincipal.DoCompilarModo(Sender: TObject);
var
  modo: string;
begin
  FModoBuild := 0;
  if (FDesComp <> nil) and (FDesComp.ItemIndex = 1) then FModoBuild := 1;
  FDesComp.ItemIndex := FModoBuild;
  if FModoBuild = 0 then modo := 'Debug' else modo := 'Release';
  FEstado.Poner(4, 'Detalles: compilando en ' + modo);
end;

procedure TFormPrincipal.DoEjecutar(Sender: TObject);
var
  i: Integer;
begin
  if FProc <> nil then
  begin
    EscribirConsola('Ya hay un proceso en ejecucin.');
    Exit;
  end;
  if FDepurador <> nil then
  begin
    FDepurador.Continuar;
    EscribirConsola('Continuando ejecucin...');
    Exit;
  end;
  FLineaDebug := 0;
  if FEditor <> nil then FEditor.Invalidate;
  FDepurar := False;
  if (DocumentoActual <> nil) and (DocumentoActual.Breakpoints <> nil) then
  begin
    for i := 0 to DocumentoActual.Breakpoints.Count - 1 do
      if TBreakpoint(DocumentoActual.Breakpoints[i]).Activo then
      begin
        FDepurar := True;
        Break;
      end;
  end;
  if FDepurar then
    EscribirConsola('Modo depuracion activo (breakpoints detectados).');
  if not CompilarProyecto then Exit;
  if FDepurar then
  begin
    EscribirConsola('Ejecutando con depurador: ' + RutaGDB);
    if not IniciarDepurador then Exit;
    Exit;
  end;
  EscribirConsola('Ejecutando: ' + FExeSalida);
  FProc := TProcess.Create(nil);
  FProc.Executable := FExeSalida;
  FProc.CurrentDirectory := FDirProyecto;
  FProc.Options := [poUsePipes, poNoConsole];
  FSalidaUltima := '';
  try
    FProc.Execute;
  except
    on E: Exception do
    begin
      EscribirConsola('No se pudo ejecutar: ' + E.Message);
      FreeAndNil(FProc);
    end;
  end;
end;

procedure TFormPrincipal.LeerSalidaProceso;
var
  buf: array[0..4095] of AnsiChar;
  n: Integer;
  s: string;
begin
  if FProc = nil then Exit;
  n := FProc.Output.NumBytesAvailable;
  while n > 0 do
  begin
    if n > SizeOf(buf) then n := SizeOf(buf);
    n := FProc.Output.Read(buf, n);
    if n <= 0 then Break;
    SetLength(s, n);
    Move(buf[0], s[1], n);
    FConsola.Text := FConsola.Text + s;
    FConsola.SelStart := Length(FConsola.Text);
    FConsola.SelLength := 0;
    ProcesarSalidaTexto(s);
    FSalidaUltima := FSalidaUltima + s;
    n := FProc.Output.NumBytesAvailable;
  end;
  if (not FProc.Running) and (FProc.Output.NumBytesAvailable = 0) then
  begin
    if FMensajesBuf <> '' then
    begin
      AgregarMensaje(FMensajesBuf);
      FMensajesBuf := '';
    end;
    EscribirConsola('');
    if FDepurando then
      EscribirConsola('Depuracion terminada (codigo ' + IntToStr(FProc.ExitCode) + ').')
    else
      EscribirConsola('Proceso terminado (codigo ' + IntToStr(FProc.ExitCode) + ').');
    FDepurando := False;
    if FProc.ExitCode <> 0 then
    begin
      ParsearDiagnostico(FSalidaUltima);
      FEstado.Poner(4, 'Detalles: error en ejecucin (codigo ' + IntToStr(FProc.ExitCode) + ')');
    end;
    FreeAndNil(FProc);
  end;
end;

procedure TFormPrincipal.LeerSalidaDepurador;
var
  s, limpio: string;
begin
  if FDepurador = nil then Exit;
  s := FDepurador.Leer;
  if s = '' then Exit;
  limpio := FiltrarRuidoGDB(s);
  if limpio <> '' then
  begin
    FConsola.Text := FConsola.Text + limpio;
    FConsola.SelStart := Length(FConsola.Text);
    FConsola.SelLength := 0;
  end;
  ProcesarSalidaTexto(s);
  if FDebugFin then
  begin
    FDepurando := False;
    FPasoAuto := False;
    FSenalPendiente := False;
    FreeAndNil(FDepurador);
    EscribirConsola('Depuracion finalizada.');
    if FEstado <> nil then FEstado.Poner(4, 'Detalles: depuracion finalizada');
  end;
end;

procedure TFormPrincipal.MostrarLocales(Linea: Integer);
var
  vars: TStringList;
  k: Integer;
begin
  if FDepurador = nil then Exit;
  EscribirConsola('[DEPURADOR] Parada en linea ' + IntToStr(Linea) + '. Locales:');
  if FEditor <> nil then
  begin
    vars := VariablesDeRutina(FEditor.Lines, Linea);
    try
      for k := 0 to vars.Count - 1 do
      begin
        if k >= 30 then Break;
        FDepurador.Comando('printf "' + vars[k] + ' = "');
        FDepurador.Comando('output ' + vars[k]);
        FDepurador.Comando('printf "\n"');
      end;
    finally
      vars.Free;
    end;
  end;
  FDepurador.Comando('bt 3');
end;

procedure TFormPrincipal.IniciarPaso(const Cmd: string);
begin
  if FDepurador = nil then Exit;
  FPasoAuto := True;
  FPasoIntentos := 0;
  FUltimaUbicacion := '';
  FUltimoFueBreakpoint := False;
  FDepurador.Comando(Cmd);
  FDepurador.Comando('echo [DESART-PASO]\n');
end;

procedure TFormPrincipal.DoPasoDebug;
begin
  IniciarPaso('next');
end;

procedure TFormPrincipal.DoEntrarDebug;
begin
  IniciarPaso('step');
end;

procedure TFormPrincipal.DoEvaluarExpresion;
var
  expr: string;
begin
  if (FDepurador = nil) or (not FDepurando) then
  begin
    EscribirConsola('No hay sesion de depuracion activa.');
    Exit;
  end;
  expr := '';
  if not InputQuery('Evaluar expresion', 'Expresion:', expr) then Exit;
  expr := Trim(expr);
  if expr = '' then Exit;
  EscribirConsola('[DEPURADOR] print ' + expr);
  FDepurador.Comando('print ' + expr);
end;

procedure TFormPrincipal.FinPasoAuto;
var
  ub: string;
  enProyecto: Boolean;
begin
  if not FPasoAuto then Exit;
  if FDepurador = nil then
  begin
    FPasoAuto := False;
    Exit;
  end;
  ub := FUltimaUbicacion;
  if FDebugFin or (Trim(ub) = '') then
  begin
    FPasoAuto := False;
    Exit;
  end;
  enProyecto := (Pos('proyecto.pas', ub) > 0) or
                ((LineaDeParada(ub) > 0) and (Pos(' at ', ub) = 0));
  if enProyecto then
  begin
    FPasoAuto := False;
    if not FUltimoFueBreakpoint then
      MostrarLocales(FLineaDebug);
    Exit;
  end;
  if FPasoIntentos >= 40 then
  begin
    FPasoAuto := False;
    EscribirConsola('[DEPURADOR] Paso detenido fuera del codigo del proyecto.');
    Exit;
  end;
  Inc(FPasoIntentos);
  FDepurador.Comando('next');
  FDepurador.Comando('echo [DESART-PASO]\n');
end;

procedure TFormPrincipal.DoAyuda(Sender: TObject);
var
  dlg: TForm;
  memo: TMemo;
  btn: TButton;
begin
  dlg := TForm.CreateNew(Self);
  try
    dlg.Caption := 'Ayuda de Desart';
    dlg.Position := poOwnerFormCenter;
    dlg.BorderStyle := bsSizeable;
    dlg.Width := 760;
    dlg.Height := 560;
    dlg.Color := TemaActual.Fondo;
    dlg.Font.Name := 'Segoe UI';
    dlg.Font.Size := 9;

    memo := TMemo.Create(dlg);
    memo.Parent := dlg;
    memo.Align := alClient;
    memo.ReadOnly := True;
    memo.ScrollBars := ssVertical;
    memo.WordWrap := True;
    memo.BorderStyle := bsNone;
    memo.Font.Name := 'Segoe UI';
    memo.Font.Size := 9;
    memo.Color := TemaActual.Panel;
    memo.Font.Color := TemaActual.Texto;
    memo.Lines.Text :=
      'AYUDA DE DESART' + LineEnding +
      LineEnding +
      '== Barra superior ==' + LineEnding +
      'Ayuda: abre esta ventana (F1).' + LineEnding +
      'Ejecutar (F9): compila si hace falta y ejecuta el archivo activo.' + LineEnding +
      'Depuracion (F9 con breakpoints): compila con -gl -g y ejecuta bajo gdb.' + LineEnding +
    'F9: continuar bajo el depurador. F7: entrar. F8: saltar. Ctrl+F2: detener. Ctrl+F4: evaluar.' + LineEnding +
    'Al parar se muestran las variables locales de la rutina y la pila.' + LineEnding +
    'Compilar (Ctrl+F9): compila el archivo activo con el constructor seleccionado.' + LineEnding +
      'Detener: termina el proceso en ejecucin.' + LineEnding +
      'Sesion: guarda/carga la disposicin y estado de trabajo.' + LineEnding +
      'Constructor: selecciona el modo de compilacin.' + LineEnding +
      'Estilo: cambia el tema visual.' + LineEnding +
      'Modo de trabajo: Normal, Plegado o Enfoque.' + LineEnding +
      LineEnding +
      '== Constructor (Build) ==' + LineEnding +
      'Debug:' + LineEnding +
      '  -Mdelphi  : modo Delphi, compatibilidad con sintaxis Delphi.' + LineEnding +
      '  -gl       : informacin de depuracion para trazas y lineas.' + LineEnding +
      '  -vw       : muestra avisos.' + LineEnding +
      '  Uso: desarrollo, depuracion y diagnostico.' + LineEnding +
      'Release:' + LineEnding +
      '  -Mdelphi  : modo Delphi.' + LineEnding +
      '  -CX       : smartlinking, reduce tamao eliminando codigo no usado.' + LineEnding +
      '  -XX       : enlazado inteligente adicional.' + LineEnding +
      '  -Xs       : elimina tabla de simbolos para binario mis pequeo.' + LineEnding +
      '  Uso: distribucin final.' + LineEnding +
      'Salida: el ejecutable se genera junto al archivo fuente o segn opciones de proyecto.' + LineEnding +
      'Errores: se muestran en Diagnostico; doble clic navega a la linea.' + LineEnding +
      LineEnding +
      '== Panel central ==' + LineEnding +
      'Pestanas de archivo: cambian el documento activo. + crea archivo,  cierra el activo.' + LineEnding +
      'Codigo/Formulario: alterna entre editor y diseador visual.' + LineEnding +
      'En Codigo: herramientas de navegacin, numeracin de lineas e ir a linea.' + LineEnding +
      'En Formulario: propiedades del control, Zoom y Centrado de la vista.' + LineEnding +
      '< > : navegacin anterior/siguiente en el contexto del subpanel.' + LineEnding +
      LineEnding +
      '== Paneles dock ==' + LineEnding +
      'Los paneles laterales e inferior se pueden mover, plegar y anclar.' + LineEnding +
      'Usa el menu de pestaa para mover un panel a otra zona.' + LineEnding +
      LineEnding +
      '== Depuracion y trazas ==' + LineEnding +
      'Al ejecutar, si el proceso termina con error se analiza la salida y se reporta en Diagnostico.' + LineEnding +
      'Los mensajes se traducen al espaol cuando es posible.' + LineEnding +
      'Trazas: clic derecho en la numeracion (gutter) abre el menu de la linea.' + LineEnding +
      '  - Punto de ruptura: marca roja con ? en el gutter (visual por ahora).' + LineEnding +
      '  - Traza: marca navy con T junto al numero de linea.' + LineEnding +
      '  - Crear/editar sistema de trazas define UNA configuracion para todo el documento.' + LineEnding +
      '  - Agregar traza solo pone el marcador; usa el sistema ya definido (no pide datos).' + LineEnding +
      '  - Quitar traza borra el marcador de esa linea.' + LineEnding +
      '  - El sistema define texto, variables (con (L)/(G)/(GL)), valor, nivel, fecha/hora y funcion.' + LineEnding +
      '  - Valor N: dentro de un for imprime en 0, N, 2N... (0/1 = siempre).' + LineEnding +
      '  - Niveles: INFO, ADVERTENCIA, ERROR, CRITICO. ERROR/CRITICO anaden la variable del for y la excepcion.' + LineEnding +
      '  - La salida aparece en las pestanas Consola, Trazas y Mensajes del panel inferior.';

    btn := TButton.Create(dlg);
    btn.Parent := dlg;
    btn.Align := alBottom;
    btn.Height := 36;
    btn.Caption := 'Cerrar';
    btn.ModalResult := mrOk;

    dlg.ShowModal;
  finally
    dlg.Free;
  end;
end;

procedure TFormPrincipal.EditorSpecialLine(Sender: TObject; Line: integer;
  var Special: boolean; var FG, BG: TColor);
var
  d: TDocumento;
  t: TTrazapunto;
begin
  d := DocumentoActual;
  if d = nil then Exit;
  if (Sender = FEditor) and (FLineaDebug > 0) and (Line = FLineaDebug) then
  begin
    Special := True;
    FG := clBlack;
    BG := TColor($0050C8FF);
    Exit;
  end;
  t := d.TrazaEnLinea(Line);
  // marcador en gutter; sin resaltar linea de codigo
  if (t <> nil) and t.Activa then
  begin
    Special := False;
  end;
end;


procedure TFormPrincipal.DetectarVariables(E: TSynEdit; Linea: Integer; Lista: TStringList);
var
  i, procStart: Integer;
  Locales, Globales: TStringList;
  l: string;

  function EsInicioRutina(const s: string): Boolean;
  begin
    Result := (Pos('procedure ', s) = 1) or (Pos('function ', s) = 1) or
      (Pos('constructor ', s) = 1) or (Pos('destructor ', s) = 1);
  end;

  function EsFinRutina(const s: string): Boolean;
  begin
    Result := (Pos('end;', LowerCase(Trim(s))) = 1) and
      (Length(s) = Length(TrimLeft(s)));
  end;

  procedure AddVar(Destino: TStringList; const v: string);
  var
    x: string;
    c: Char;
    ok: Boolean;
  begin
    x := Trim(v);
    if x = '' then Exit;
    ok := True;
    for c in x do
      if not CharInSet(c, ['a'..'z', 'A'..'Z', '0'..'9', '_']) then ok := False;
    if (not ok) or (x[1] in ['0'..'9']) then Exit;
    if Destino.IndexOf(x) < 0 then Destino.Add(x);
  end;

  procedure Recoger(Destino: TStringList; Desde, Hasta: Integer);
  var
    ii, pp: Integer;
    ss, ll, izq, tv: string;
  begin
    for ii := Desde to Hasta do
    begin
      if (ii < 0) or (ii >= E.Lines.Count) then Continue;
      ss := Trim(E.Lines[ii]);
      ll := LowerCase(ss);
      if ss = '' then Continue;
      if (Pos('//', ll) = 1) or (Pos('{', ll) = 1) or (Pos('(*', ll) = 1) then Continue;

      if Pos('for ', ll) = 1 then
      begin
        pp := Pos(':=', ss);
        if pp > 0 then AddVar(Destino, Copy(ss, 5, pp - 5));
        Continue;
      end;

      if EsInicioRutina(ll) then
      begin
        pp := Pos('(', ss);
        if pp > 0 then
        begin
          tv := Copy(ss, pp + 1, MaxInt);
          pp := Pos(')', tv);
          if pp > 0 then tv := Copy(tv, 1, pp - 1);
          while Pos(';', tv) > 0 do
          begin
            izq := Trim(Copy(tv, 1, Pos(';', tv) - 1));
            tv := Trim(Copy(tv, Pos(';', tv) + 1, MaxInt));
            pp := Pos(':', izq); if pp > 0 then izq := Trim(Copy(izq, 1, pp - 1));
            izq := StringReplace(izq, 'const ', '', [rfIgnoreCase]);
            izq := StringReplace(izq, 'var ', '', [rfIgnoreCase]);
            izq := StringReplace(izq, 'out ', '', [rfIgnoreCase]);
            while Pos(',', izq) > 0 do
            begin
              AddVar(Destino, Copy(izq, 1, Pos(',', izq) - 1));
              izq := Copy(izq, Pos(',', izq) + 1, MaxInt);
            end;
            AddVar(Destino, izq);
          end;
          izq := Trim(tv);
          pp := Pos(':', izq); if pp > 0 then izq := Trim(Copy(izq, 1, pp - 1));
          izq := StringReplace(izq, 'const ', '', [rfIgnoreCase]);
          izq := StringReplace(izq, 'var ', '', [rfIgnoreCase]);
          izq := StringReplace(izq, 'out ', '', [rfIgnoreCase]);
          while Pos(',', izq) > 0 do
          begin
            AddVar(Destino, Copy(izq, 1, Pos(',', izq) - 1));
            izq := Copy(izq, Pos(',', izq) + 1, MaxInt);
          end;
          AddVar(Destino, izq);
        end;
        Continue;
      end;

      if (ll = 'var') or (ll = 'const') or (ll = 'type') or (ll = 'begin') or
         (ll = 'end') or (ll = 'uses') or (ll = 'interface') or
         (ll = 'implementation') or (Pos('property ', ll) = 1) or
         (Pos('case ', ll) = 1) then Continue;

      pp := Pos(':', ss);
      if (pp > 1) and (Pos(':=', ss) = 0) then
      begin
        izq := Trim(Copy(ss, 1, pp - 1));
        if Pos('var ', LowerCase(izq)) = 1 then izq := Trim(Copy(izq, 5, MaxInt))
        else if Pos('const ', LowerCase(izq)) = 1 then izq := Trim(Copy(izq, 7, MaxInt));
        if izq = '' then Continue;
        if (Pos(' ', izq) > 0) and (Pos(',', izq) = 0) then Continue;
        while Pos(',', izq) > 0 do
        begin
          AddVar(Destino, Copy(izq, 1, Pos(',', izq) - 1));
          izq := Copy(izq, Pos(',', izq) + 1, MaxInt);
        end;
        AddVar(Destino, izq);
      end;
    end;
  end;

begin
  Lista.Clear;
  if E = nil then Exit;

  procStart := -1;
  for i := Linea - 2 downto 0 do
  begin
    l := LowerCase(Trim(E.Lines[i]));
    if EsInicioRutina(l) then
    begin
      procStart := i;
      Break;
    end;
  end;

  Locales := TStringList.Create;
  Globales := TStringList.Create;
  try
    if procStart >= 0 then
      Recoger(Locales, procStart, Linea - 1)
    else
      Recoger(Locales, 0, Linea - 1);

    { Globales: declaraciones a nivel de unidad, fuera de cualquier rutina. }
    i := 0;
    while i < E.Lines.Count do
    begin
      if EsInicioRutina(LowerCase(Trim(E.Lines[i]))) and
         (Length(E.Lines[i]) = Length(TrimLeft(E.Lines[i]))) then
      begin
        Inc(i);
        while (i < E.Lines.Count) and (not EsFinRutina(E.Lines[i])) do Inc(i);
        Inc(i);
        Continue;
      end;
      Recoger(Globales, i, i);
      Inc(i);
    end;

    for i := 0 to Locales.Count - 1 do
      if Globales.IndexOf(Locales[i]) >= 0 then
        Lista.Add(Locales[i] + ' (GL)')
      else
        Lista.Add(Locales[i] + ' (L)');
    for i := 0 to Globales.Count - 1 do
      if Locales.IndexOf(Globales[i]) < 0 then
        Lista.Add(Globales[i] + ' (G)');
  finally
    Locales.Free;
    Globales.Free;
  end;
end;

procedure TFormPrincipal.DoTraceAddVar(Sender: TObject);
var
  i: Integer;
  v, cur: string;
begin
  if (FTraceExprEdit = nil) or (FTraceVarList = nil) then Exit;
  cur := Trim(FTraceExprEdit.Text);
  for i := 0 to FTraceVarList.Items.Count - 1 do
    if FTraceVarList.Selected[i] then
    begin
      v := FTraceVarList.Items[i];
      { La lista muestra "nombre (L)/(G)/(GL)"; al destino solo va el nombre. }
      if Pos(' (', v) > 0 then v := Copy(v, 1, Pos(' (', v) - 1);
      v := Trim(v);
      if v = '' then Continue;
      if cur = '' then cur := v
      else if Pos(',' + v + ',', ',' + StringReplace(cur, ' ', '', [rfReplaceAll]) + ',') = 0 then
        cur := cur + ', ' + v;
    end;
  FTraceExprEdit.Text := cur;
end;

procedure TFormPrincipal.DoTraceAddAllVars(Sender: TObject);
var
  i: Integer;
  v, acum: string;
begin
  if (FTraceExprEdit = nil) or (FTraceVarList = nil) then Exit;
  acum := '';
  for i := 0 to FTraceVarList.Items.Count - 1 do
  begin
    v := FTraceVarList.Items[i];
    if Pos(' (', v) > 0 then v := Copy(v, 1, Pos(' (', v) - 1);
    v := Trim(v);
    if v = '' then Continue;
    if acum = '' then acum := v else acum := acum + ', ' + v;
  end;
  FTraceExprEdit.Text := acum;
end;

function TFormPrincipal.MostrarSistemaTrazas(ALinea: Integer): Boolean;
var
  d: TDocumento;
  dlg: TForm;
  lbl: TLabel;
  edtTexto, edtVar: TEdit;
  spValor: TSpinEdit;
  cbNivel: TComboBox;
  lbVars: TListBox;
  btnAddVar, btnAllVars, btnOk, btnCancel: TButton;
  chkActiva, chkFechaHora, chkProc: TCheckBox;
  lista: TStringList;
  temp: TSistemaTrazas;
  nom: string;
  i: Integer;
begin
  Result := False;
  d := DocumentoActual;
  if d = nil then Exit;
  if (ALinea < 1) or (ALinea > d.Editor.Lines.Count) then ALinea := 1;

  FTraceDoc := d;
  FTraceLinea := ALinea;

  temp := TSistemaTrazas.Create;
  temp.Assign(d.Sistema);

  dlg := TForm.CreateNew(Self);
  try
    dlg.Caption := 'Sistema de trazas - ' + d.NombreMostrar;
    dlg.Position := poOwnerFormCenter;
    dlg.BorderStyle := bsDialog;
    dlg.Width := 680;
    dlg.Height := 560;
    dlg.Font.Name := 'Segoe UI';
    dlg.Font.Size := 9;
    dlg.Color := TemaActual.Panel;

    lbl := TLabel.Create(dlg); lbl.Parent := dlg;
    lbl.Caption := 'Texto (mensaje que sale antes del valor)';
    lbl.SetBounds(12, 10, 500, 18); lbl.Font.Color := TemaActual.Texto;
    edtTexto := TEdit.Create(dlg); edtTexto.Parent := dlg;
    edtTexto.SetBounds(12, 28, 640, 24);
    edtTexto.Color := TemaActual.Editor; edtTexto.Font.Color := TemaActual.Texto;

    lbl := TLabel.Create(dlg); lbl.Parent := dlg;
    lbl.Caption := 'Variable(s) de la traza, separadas por comas';
    lbl.SetBounds(12, 60, 360, 18); lbl.Font.Color := TemaActual.Texto;
    edtVar := TEdit.Create(dlg); edtVar.Parent := dlg;
    edtVar.SetBounds(12, 78, 420, 24);
    edtVar.Color := TemaActual.Editor; edtVar.Font.Color := TemaActual.Texto;

    lbl := TLabel.Create(dlg); lbl.Parent := dlg;
    lbl.Caption := 'Valor (0/1 = todas)';
    lbl.SetBounds(444, 60, 180, 18); lbl.Font.Color := TemaActual.Texto;
    spValor := TSpinEdit.Create(dlg); spValor.Parent := dlg;
    spValor.SetBounds(444, 78, 90, 24);
    spValor.MinValue := 0; spValor.MaxValue := 1000000; spValor.Value := 1;
    spValor.Color := TemaActual.Editor; spValor.Font.Color := TemaActual.Texto;
    lbl := TLabel.Create(dlg); lbl.Parent := dlg;
    lbl.Caption := 'N = 0, N, 2N... dentro de un for';
    lbl.SetBounds(540, 82, 200, 18); lbl.Font.Color := TemaActual.TextoSuave;

    lbl := TLabel.Create(dlg); lbl.Parent := dlg;
    lbl.Caption := 'Nivel';
    lbl.SetBounds(12, 112, 40, 18); lbl.Font.Color := TemaActual.Texto;
    cbNivel := TComboBox.Create(dlg); cbNivel.Parent := dlg;
    cbNivel.SetBounds(56, 110, 160, 24); cbNivel.Style := csDropDownList;
    cbNivel.Items.Add('INFO'); cbNivel.Items.Add('ADVERTENCIA');
    cbNivel.Items.Add('ERROR'); cbNivel.Items.Add('CRITICO');
    cbNivel.ItemIndex := Ord(temp.Nivel);
    cbNivel.Color := TemaActual.Editor; cbNivel.Font.Color := TemaActual.Texto;

    lbl := TLabel.Create(dlg); lbl.Parent := dlg;
    lbl.Caption := 'Variables detectadas (L = local, G = global, GL = ambas)';
    lbl.SetBounds(12, 144, 500, 18); lbl.Font.Color := TemaActual.Texto;
    lbVars := TListBox.Create(dlg); lbVars.Parent := dlg;
    lbVars.SetBounds(12, 162, 500, 160);
    lbVars.MultiSelect := True; lbVars.ExtendedSelect := True;
    lbVars.Color := TemaActual.Editor; lbVars.Font.Color := TemaActual.Texto;

    btnAddVar := TButton.Create(dlg); btnAddVar.Parent := dlg;
    btnAddVar.Caption := 'Anadir seleccionadas >';
    btnAddVar.SetBounds(524, 162, 124, 28);
    btnAllVars := TButton.Create(dlg); btnAllVars.Parent := dlg;
    btnAllVars.Caption := 'Anadir todas';
    btnAllVars.SetBounds(524, 196, 124, 28);

    chkActiva := TCheckBox.Create(dlg); chkActiva.Parent := dlg;
    chkActiva.Caption := 'Sistema activo'; chkActiva.SetBounds(12, 336, 120, 22);
    chkActiva.Font.Color := TemaActual.Texto;
    chkFechaHora := TCheckBox.Create(dlg); chkFechaHora.Parent := dlg;
    chkFechaHora.Caption := 'Fecha y hora'; chkFechaHora.SetBounds(150, 336, 120, 22);
    chkFechaHora.Font.Color := TemaActual.Texto;
    chkProc := TCheckBox.Create(dlg); chkProc.Parent := dlg;
    chkProc.Caption := 'Funcion / procedure'; chkProc.SetBounds(280, 336, 170, 22);
    chkProc.Font.Color := TemaActual.Texto;

    lbl := TLabel.Create(dlg); lbl.Parent := dlg;
    lbl.Caption := 'Salida: [NIVEL] fecha - linea - funcion - texto: valor';
    lbl.SetBounds(12, 368, 600, 18); lbl.Font.Color := TemaActual.TextoSuave;

    btnOk := TButton.Create(dlg); btnOk.Parent := dlg;
    btnOk.Caption := 'Guardar'; btnOk.ModalResult := mrOk;
    btnOk.SetBounds(440, 400, 100, 30); btnOk.Default := True;
    btnCancel := TButton.Create(dlg); btnCancel.Parent := dlg;
    btnCancel.Caption := 'Cancelar'; btnCancel.ModalResult := mrCancel;
    btnCancel.SetBounds(552, 400, 104, 30); btnCancel.Cancel := True;

    FTraceTextoEdit := edtTexto;
    FTraceExprEdit := edtVar;
    FTraceValorSpin := spValor;
    FTraceNivelCombo := cbNivel;
    FTraceVarList := lbVars;
    FTraceChkActiva := chkActiva;
    FTraceChkFechaHora := chkFechaHora;
    FTraceChkProc := chkProc;

    edtTexto.Text := temp.Texto;
    edtVar.Text := temp.Variable;
    if temp.Valor < spValor.MinValue then spValor.Value := spValor.MinValue
    else if temp.Valor > spValor.MaxValue then spValor.Value := spValor.MaxValue
    else spValor.Value := temp.Valor;
    chkActiva.Checked := temp.Activo;
    chkFechaHora.Checked := temp.IncluirFechaHora;
    chkProc.Checked := temp.IncluirProc;

    lista := TStringList.Create;
    try
      DetectarVariables(d.Editor, ALinea, lista);
      lbVars.Items.Assign(lista);
    finally
      lista.Free;
    end;

    { Preseleccionar en la lista las variables que ya usa el sistema. }
    for i := 0 to lbVars.Items.Count - 1 do
    begin
      nom := lbVars.Items[i];
      if Pos(' (', nom) > 0 then nom := Copy(nom, 1, Pos(' (', nom) - 1);
      if Pos(',' + LowerCase(nom) + ',',
        ',' + LowerCase(StringReplace(temp.Variable, ' ', '', [rfReplaceAll])) + ',') > 0 then
        lbVars.Selected[i] := True;
    end;

    btnAddVar.OnClick := DoTraceAddVar;
    btnAllVars.OnClick := DoTraceAddAllVars;

    if dlg.ShowModal = mrOk then
    begin
      temp.Creado := True;
      temp.Activo := chkActiva.Checked;
      temp.Texto := edtTexto.Text;
      temp.Variable := Trim(edtVar.Text);
      temp.Valor := spValor.Value;
      temp.Nivel := TNivelTraza(cbNivel.ItemIndex);
      temp.IncluirFechaHora := chkFechaHora.Checked;
      temp.IncluirProc := chkProc.Checked;
      d.Sistema.Assign(temp);
      d.GuardarSistema;
      RefrescarMarcasDocumento(d);
      FEstado.Poner(4, 'Detalles: sistema de trazas guardado (' + d.SistemaRuta + ')');
      Result := True;
    end;
  finally
    FTraceTextoEdit := nil;
    FTraceExprEdit := nil;
    FTraceValorSpin := nil;
    FTraceNivelCombo := nil;
    FTraceVarList := nil;
    FTraceChkActiva := nil;
    FTraceChkFechaHora := nil;
    FTraceChkProc := nil;
    FTraceDoc := nil;
    temp.Free;
    dlg.Free;
  end;
end;

procedure TFormPrincipal.RefrescarMarcasDocumento(d: TDocumento);
var
  i: Integer;
begin
  if (d = nil) or (d.Editor = nil) then Exit;
  d.SincronizarTrazas;
  LimpiarMarcas(d.Editor);
  for i := 0 to d.Breakpoints.Count - 1 do
    if TBreakpoint(d.Breakpoints[i]).Activo then
      AgregarMarca(d.Editor, TBreakpoint(d.Breakpoints[i]).Linea, tmBreakpoint);
  for i := 0 to d.Trazas.Count - 1 do
    if TTrazapunto(d.Trazas[i]).Activa then
      AgregarMarca(d.Editor, TTrazapunto(d.Trazas[i]).Linea, tmTraza, d.Trazas[i]);
  d.Editor.InvalidateGutter;
end;

function TFormPrincipal.LineaDeRaton(E: TSynEdit): Integer;
var
  p, r: TPoint;
begin
  Result := 1;
  if E = nil then Exit;
  Result := E.CaretY;
  p := E.ScreenToClient(Mouse.CursorPos);
  if not PtInRect(E.ClientRect, p) then Exit;
  r := E.PixelsToRowColumn(p);
  if (r.Y >= 1) and (r.Y <= E.Lines.Count) then Result := r.Y;
end;

procedure TFormPrincipal.DoEditorPopup(Sender: TObject);
begin
  if FEditor = nil then Exit;
  FMenuLinea := LineaDeRaton(FEditor);
end;

procedure TFormPrincipal.DoAlternarBreakpoint(Sender: TObject);
var
  d: TDocumento;
  src: string;
  lineaMap, idx: Integer;
begin
  d := DocumentoActual;
  if (d = nil) or (FMenuLinea < 1) then Exit;
  d.AlternarBreakpoint(FMenuLinea);
  RefrescarMarcasDocumento(d);
  if (FDepurador <> nil) and FDepurando then
  begin
    src := IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.pas';
    lineaMap := FMenuLinea;
    if FMapaLineas <> nil then
    begin
      idx := FMapaLineas.IndexOf(IntToStr(FMenuLinea));
      if idx >= 0 then lineaMap := PtrInt(FMapaLineas.Objects[idx]);
    end;
    if d.TieneBreakpoint(FMenuLinea) then
      FDepurador.Breakpoint(src, lineaMap)
    else
      FDepurador.Comando('clear "' + StringReplace(src, '\', '/', [rfReplaceAll]) + ':' + IntToStr(lineaMap) + '"');
  end;
  FEstado.Poner(4, 'Detalles: punto de ruptura en linea ' + IntToStr(FMenuLinea));
end;

procedure TFormPrincipal.DoEditarSistemaTrazas(Sender: TObject);
begin
  MostrarSistemaTrazas(FMenuLinea);
end;

procedure TFormPrincipal.DoAgregarTraza(Sender: TObject);
var
  d: TDocumento;
begin
  d := DocumentoActual;
  if (d = nil) or (FMenuLinea < 1) then Exit;
  d.SincronizarTrazas;
  { Si aun no existe la configuracion unica, se crea primero. }
  if (not d.Sistema.Creado) then
    if not MostrarSistemaTrazas(FMenuLinea) then Exit;
  d.AgregarTraza(FMenuLinea);
  RefrescarMarcasDocumento(d);
  FEstado.Poner(4, 'Detalles: traza en linea ' + IntToStr(FMenuLinea));
end;

procedure TFormPrincipal.DoQuitarTrazasMenu(Sender: TObject);
var
  d: TDocumento;
begin
  d := DocumentoActual;
  if (d = nil) or (FMenuLinea < 1) then Exit;
  d.SincronizarTrazas;
  d.QuitarTrazas(FMenuLinea);
  RefrescarMarcasDocumento(d);
  FEstado.Poner(4, 'Detalles: traza quitada en linea ' + IntToStr(FMenuLinea));
end;

procedure TFormPrincipal.DoGutterClick(Sender: TObject; X, Y, Line: integer; mark: TSynEditMark);
var
  p: TPoint;
begin
  if Line < 1 then Exit;
  FMenuLinea := Line;
  p := Mouse.CursorPos;
  FMenuEditor.Popup(p.X, p.Y);
end;


procedure TFormPrincipal.DoDetener(Sender: TObject);
var
  pid, cod: Integer;
  salida: string;
begin
  if FDepurador <> nil then
  begin
    FreeAndNil(FDepurador);
    FDepurando := False;
    FPasoAuto := False;
    FSenalPendiente := False;
    EscribirConsola('Depuracion detenida.');
    if FEstado <> nil then FEstado.Poner(4, 'Detalles: depuracion detenida');
    Exit;
  end;
  if FProc <> nil then
  begin
    pid := FProc.ProcessID;
    if FDepurando and (pid > 0) then
    begin
      FDepurando := False;
      EjecutarProceso(IncludeTrailingPathDelimiter(GetEnvironmentVariable('SystemRoot')) +
        'System32\taskkill.exe', ['/F', '/T', '/PID', IntToStr(pid)], salida, cod);
    end
    else
      FProc.Terminate(1);
    EscribirConsola('Deteniendo proceso...');
  end
  else
    EscribirConsola('No hay proceso en ejecucin.');
end;

procedure TFormPrincipal.DoDiagDblClick(Sender: TObject);
var
  n: Integer;
begin
  if (FDiag = nil) or (FDiag.ItemIndex < 0) or (FEditor = nil) then Exit;
  n := PtrInt(FDiag.Items.Objects[FDiag.ItemIndex]);
  if n < 1 then Exit;
  MostrarDocumento(0);
  if n > FEditor.Lines.Count then n := FEditor.Lines.Count;
  FEditor.CaretY := n;
  FEditor.CaretX := 1;
  if FEditor.CanFocus and Showing then FEditor.SetFocus;
end;

procedure TFormPrincipal.AcercaDe;
var
  f: TForm;
  l: TLabel;
  b: TBotonTema;
begin
  f := TForm.CreateNew(Self);
  f.Caption := 'Acerca de Desart';
  f.BorderStyle := bsDialog;
  f.SetBounds(0, 0, 420, 190);
  f.Position := poOwnerFormCenter;
  f.Color := TemaActual.Panel;
  f.Font.Name := 'Segoe UI';
  f.Font.Size := 9;
  f.Font.Color := TemaActual.Texto;

  l := TLabel.Create(f);
  l.Parent := f;
  l.AutoSize := False;
  l.WordWrap := True;
  l.SetBounds(18, 16, 384, 100);
  l.Caption := 'Desart - IDE Pascal portable' + sLineBreak + sLineBreak +
    'Spike del shell: dock, temas, menu, barra de estado y editor.' + sLineBreak +
    'El disenador y el depurador llegan en las siguientes fases.';

  b := TBotonTema.Create(f);
  b.Parent := f;
  b.Caption := 'Cerrar';
  b.SetBounds(308, 128, 94, 30);
  b.OnClick := DoModalOk;

  f.ShowModal;
  f.Free;
end;

procedure TFormPrincipal.GenerarCodigoFormulario;
var
  d: TDocumento;
  sl: TStringList;
  i: Integer;
  c: TDesComp;
  nomForm, nomUnit, tipoLCL, usesExtra: string;

  function TipoALCL(const Tipo: string): string;
  begin
    if Tipo = 'Label' then Result := 'TLabel'
    else if Tipo = 'Edit' then Result := 'TEdit'
    else if Tipo = 'Panel' then Result := 'TPanel'
    else if Tipo = 'Button' then Result := 'TButton'
    else if Tipo = 'CheckBox' then Result := 'TCheckBox'
    else if Tipo = 'RadioButton' then Result := 'TRadioButton'
    else if Tipo = 'ComboBox' then Result := 'TComboBox'
    else if Tipo = 'ListBox' then Result := 'TListBox'
    else if Tipo = 'Memo' then Result := 'TMemo'
    else if Tipo = 'Bevel' then Result := 'TBevel'
    else if Tipo = 'Calendar' then Result := 'TCalendar'
    else if Tipo = 'Image' then Result := 'TImage'
    else if Tipo = 'Group' then Result := 'TGroupBox'
    else if Tipo = 'Progress' then Result := 'TProgressBar'
    else if Tipo = 'Spin' then Result := 'TSpinEdit'
    else if Tipo = 'Tabs' then Result := 'TPageControl'
    else Result := 'TControl';
  end;

  function UnitDeTipo(const Tipo: string): string;
  begin
    if (Tipo = 'Label') or (Tipo = 'Edit') or (Tipo = 'Button') or (Tipo = 'CheckBox') or
       (Tipo = 'RadioButton') or (Tipo = 'ComboBox') or (Tipo = 'ListBox') or
       (Tipo = 'Memo') or (Tipo = 'Group') then Result := 'StdCtrls'
    else if (Tipo = 'Panel') or (Tipo = 'Bevel') or (Tipo = 'Calendar') or (Tipo = 'Image') then Result := 'ExtCtrls'
    else if (Tipo = 'Progress') or (Tipo = 'Tabs') then Result := 'ComCtrls'
    else if (Tipo = 'Spin') then Result := 'Spin'
    else Result := 'Controls';
  end;

  procedure AgregarUse(const u: string);
  begin
    if Pos(u, usesExtra) = 0 then
    begin
      if usesExtra <> '' then usesExtra := usesExtra + ', ';
      usesExtra := usesExtra + u;
    end;
  end;

begin
  d := DocumentoActual;
  if (d = nil) or (d.Hoja = nil) then
  begin
    MessageDlg('No hay formulario activo.', mtInformation, [mbOK], 0);
    Exit;
  end;

  nomForm := d.Hoja.Titulo;
  if nomForm = '' then nomForm := d.Nombre;
  if nomForm = '' then nomForm := 'Formulario1';
  nomUnit := 'u' + nomForm;
  usesExtra := '';
  for i := 0 to d.Hoja.CompCount - 1 do
    AgregarUse(UnitDeTipo(d.Hoja.Comps[i].Tipo));

  sl := TStringList.Create;
  try
    sl.Add('unit ' + nomUnit + ';');
    sl.Add('{$mode objfpc}{$H+}');
    sl.Add('');
    sl.Add('interface');
    sl.Add('');
    sl.Add('uses');
    if usesExtra <> '' then
      sl.Add('  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ' + usesExtra + ';')
    else
      sl.Add('  Classes, SysUtils, Forms, Controls, Graphics, Dialogs;');
    sl.Add('');
    sl.Add('type');
    sl.Add('  T' + nomForm + ' = class(TForm)');
    for i := 0 to d.Hoja.CompCount - 1 do
    begin
      c := d.Hoja.Comps[i];
      tipoLCL := TipoALCL(c.Tipo);
      sl.Add('    ' + c.Nombre + ': ' + tipoLCL + ';');
    end;
    sl.Add('  private');
    sl.Add('  public');
    sl.Add('  end;');
    sl.Add('');
    sl.Add('var');
    sl.Add('  ' + nomForm + ': T' + nomForm + ';');
    sl.Add('');
    sl.Add('implementation');
    sl.Add('');
    sl.Add('{$R *.lfm}');
    sl.Add('');
    sl.Add('end.');
    sl.Add('');
    sl.Add('{ Diseno (referencia Desart):');
    sl.Add('  Form: ' + nomForm + '  ' +
      IntToStr(d.Hoja.FormRect.Left) + ',' + IntToStr(d.Hoja.FormRect.Top) + ',' +
      IntToStr(d.Hoja.FormRect.Right - d.Hoja.FormRect.Left) + 'x' +
      IntToStr(d.Hoja.FormRect.Bottom - d.Hoja.FormRect.Top));
    for i := 0 to d.Hoja.CompCount - 1 do
    begin
      c := d.Hoja.Comps[i];
      sl.Add('  ' + c.Nombre + ': ' + c.Tipo +
        '  L=' + IntToStr(c.R.Left) + ' T=' + IntToStr(c.R.Top) +
        ' W=' + IntToStr(c.R.Right - c.R.Left) + ' H=' + IntToStr(c.R.Bottom - c.R.Top) +
        ' Caption="' + c.Caption + '" Text="' + c.Texto + '" Checked=' + BoolToStr(c.Marcado, True));
    end;
    sl.Add('}');

    NuevoDocumento(False, sl.Text, nomUnit, Rect(140, 100, 760, 560));
    if FEstado <> nil then FEstado.Poner(4, 'Detalles: codigo de formulario generado');
  finally
    sl.Free;
  end;
end;

procedure TFormPrincipal.MostrarConfigEntorno;
var
  f: TForm;
  lblFpc, lblGdb, lblDir, lblInfo: TLabel;
  edtFpc, edtGdb, edtDir: TEdit;
  bOk, bCancel: TBotonTema;
begin
  f := TForm.CreateNew(Self);
  try
    f.Caption := 'Configuracion del entorno';
    f.BorderStyle := bsDialog;
    f.SetBounds(0, 0, 620, 300);
    f.Position := poOwnerFormCenter;
    f.Color := TemaActual.Panel;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;
    f.Font.Color := TemaActual.Texto;

    lblFpc := TLabel.Create(f); lblFpc.Parent := f; lblFpc.Caption := 'Compilador Free Pascal (fpc.exe) - ruta completa o vacio para autodetectar';
    lblFpc.SetBounds(18, 18, 560, 18); lblFpc.Font.Color := TemaActual.TextoSuave;
    edtFpc := TEdit.Create(f); edtFpc.Parent := f; edtFpc.SetBounds(18, 38, 574, 24);
    edtFpc.Text := FFpcRuta; edtFpc.Color := TemaActual.PanelAlt; edtFpc.Font.Color := TemaActual.Texto;

    lblGdb := TLabel.Create(f); lblGdb.Parent := f; lblGdb.Caption := 'Depurador (gdb.exe) - ruta completa o vacio para autodetectar';
    lblGdb.SetBounds(18, 74, 560, 18); lblGdb.Font.Color := TemaActual.TextoSuave;
    edtGdb := TEdit.Create(f); edtGdb.Parent := f; edtGdb.SetBounds(18, 94, 574, 24);
    edtGdb.Text := FGdbRuta; edtGdb.Color := TemaActual.PanelAlt; edtGdb.Font.Color := TemaActual.Texto;

    lblDir := TLabel.Create(f); lblDir.Parent := f; lblDir.Caption := 'Carpeta de proyectos por defecto';
    lblDir.SetBounds(18, 130, 560, 18); lblDir.Font.Color := TemaActual.TextoSuave;
    edtDir := TEdit.Create(f); edtDir.Parent := f; edtDir.SetBounds(18, 150, 574, 24);
    edtDir.Text := FDirProyecto; edtDir.Color := TemaActual.PanelAlt; edtDir.Font.Color := TemaActual.Texto;

    lblInfo := TLabel.Create(f); lblInfo.Parent := f;
    lblInfo.Caption := 'Detectado ahora: FPC=' + RutaFPC + '   GDB=' + RutaGDB;
    lblInfo.SetBounds(18, 188, 574, 36); lblInfo.Font.Color := TemaActual.TextoSuave;
    lblInfo.WordWrap := True;

    bOk := TBotonTema.Create(f); bOk.Parent := f; bOk.Caption := 'Aceptar'; bOk.SetBounds(392, 236, 96, 30);
    bOk.OnClick := DoModalOk; bOk.Destacado := True; bOk.Tag := 1;
    bCancel := TBotonTema.Create(f); bCancel.Parent := f; bCancel.Caption := 'Cancelar'; bCancel.SetBounds(496, 236, 96, 30);
    bCancel.OnClick := DoModalOk; bCancel.Tag := 2;

    if f.ShowModal = mrOk then
    begin
      FFpcRuta := Trim(edtFpc.Text);
      FGdbRuta := Trim(edtGdb.Text);
      FDirProyecto := Trim(edtDir.Text);
      if FDirProyecto <> '' then
        ForceDirectories(FDirProyecto);
      GuardarLayout;
      if FEstado <> nil then FEstado.Poner(4, 'Detalles: entorno configurado');
    end;
  finally
    f.Free;
  end;
end;

procedure TFormPrincipal.MostrarOpcionesProyecto;
var
  f: TForm;
  lblDir, lblExe, lblFpc, lblModo: TLabel;
  edtDir, edtExe: TEdit;
  bOk, bCancel: TBotonTema;
begin
  f := TForm.CreateNew(Self);
  try
    f.Caption := 'Opciones del proyecto';
    f.BorderStyle := bsDialog;
    f.SetBounds(0, 0, 560, 260);
    f.Position := poOwnerFormCenter;
    f.Color := TemaActual.Panel;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;
    f.Font.Color := TemaActual.Texto;

    lblDir := TLabel.Create(f); lblDir.Parent := f; lblDir.Caption := 'Directorio del proyecto';
    lblDir.SetBounds(18, 18, 200, 18); lblDir.Font.Color := TemaActual.TextoSuave;
    edtDir := TEdit.Create(f); edtDir.Parent := f; edtDir.SetBounds(18, 38, 520, 24);
    edtDir.Text := FDirProyecto; edtDir.Color := TemaActual.PanelAlt; edtDir.Font.Color := TemaActual.Texto;

    lblExe := TLabel.Create(f); lblExe.Parent := f; lblExe.Caption := 'Ejecutable de salida';
    lblExe.SetBounds(18, 72, 200, 18); lblExe.Font.Color := TemaActual.TextoSuave;
    edtExe := TEdit.Create(f); edtExe.Parent := f; edtExe.SetBounds(18, 92, 520, 24);
    edtExe.Text := FExeSalida; edtExe.Color := TemaActual.PanelAlt; edtExe.Font.Color := TemaActual.Texto;

    lblFpc := TLabel.Create(f); lblFpc.Parent := f; lblFpc.Caption := 'FPC: ' + RutaFPC;
    lblFpc.SetBounds(18, 130, 520, 18); lblFpc.Font.Color := TemaActual.TextoSuave;

    lblModo := TLabel.Create(f); lblModo.Parent := f;
    if FModoBuild = 0 then lblModo.Caption := 'Modo: Debug' else lblModo.Caption := 'Modo: Release';
    lblModo.SetBounds(18, 152, 200, 18); lblModo.Font.Color := TemaActual.TextoSuave;

    bOk := TBotonTema.Create(f); bOk.Parent := f; bOk.Caption := 'Aceptar'; bOk.SetBounds(344, 196, 94, 30);
    bOk.OnClick := DoModalOk; bOk.Destacado := True; bOk.Tag := 1;
    bCancel := TBotonTema.Create(f); bCancel.Parent := f; bCancel.Caption := 'Cancelar'; bCancel.SetBounds(444, 196, 94, 30);
    bCancel.OnClick := DoModalOk; bCancel.Tag := 2;

    if f.ShowModal = mrOk then
    begin
      FDirProyecto := Trim(edtDir.Text);
      FExeSalida := Trim(edtExe.Text);
      FEstado.Poner(4, 'Detalles: opciones de proyecto actualizadas');
    end;
  finally
    f.Free;
  end;
end;

procedure TFormPrincipal.DoModalOk(Sender: TObject);
begin
  if (Sender is TControl) and (TControl(Sender).Parent is TForm) then
  begin
    if TControl(Sender).Tag = 2 then
      TForm(TControl(Sender).Parent).ModalResult := mrCancel
    else
      TForm(TControl(Sender).Parent).ModalResult := mrOk;
  end;
end;

{ ------------------------------------------------------------------- flyout }

procedure TFormPrincipal.UbicarFlyout(Z: TZonaDock);
var
  t, x, y, w, hh: Integer;
begin
  t := Z.Tamano;
  if t < 90 then t := 90;
  case Z.Lado of
    ldIzquierda:
      begin
        x := Z.Left + ANCHO_PLEGADO;
        y := Z.Top;
        w := t;
        hh := Z.Height;
      end;
    ldDerecha:
      begin
        w := t;
        x := Z.Left - t + ANCHO_PLEGADO;
        y := Z.Top;
        hh := Z.Height;
      end;
    else
      begin
        x := Z.Left;
        y := Z.Top - t;
        w := Z.Width;
        hh := t;
      end;
  end;
  if x < 0 then x := 0;
  if y < 0 then y := 0;
  FFlyout.SetBounds(x, y, w, hh);
  FMarco.Color := TemaActual.Panel;
  FMarco.SetBounds(1, 1, w - 2, hh - 2);
  Z.AcoplarA(FMarco);
end;

procedure TFormPrincipal.MostrarFlyout(Z: TZonaDock);
begin
  if (FFlyout.Visible) and (FFlyoutZona = Z) then
  begin
    UbicarFlyout(Z);
    Exit;
  end;
  OcultarFlyout;
  FFlyoutZona := Z;
  UbicarFlyout(Z);
  FFlyout.Visible := True;
  FFlyout.BringToFront;
end;

procedure TFormPrincipal.OcultarFlyout;
begin
  if not FFlyout.Visible then Exit;
  FFlyout.Visible := False;
  if Assigned(FFlyoutZona) then
  begin
    FFlyoutZona.Devolver;
    FFlyoutZona := nil;
  end;
end;

function TFormPrincipal.RatonEn(C: TControl): Boolean;
var
  p: TPoint;
begin
  p := C.ScreenToClient(Mouse.CursorPos);
  Result := PtInRect(C.ClientRect, p);
end;

function TFormPrincipal.ZonaBajoRaton: TZonaDock;
  function Check(Z: TZonaDock): TZonaDock;
  begin
    if Z.Visible and Z.Plegada and RatonEn(Z) then Result := Z else Result := nil;
  end;
begin
  Result := nil;
  if FEnfoque then Exit;
  Result := Check(FZonaIzq1Sup); if Assigned(Result) then Exit;
  Result := Check(FZonaIzq1Inf); if Assigned(Result) then Exit;
  Result := Check(FZonaIzq2Sup); if Assigned(Result) then Exit;
  Result := Check(FZonaIzq2Inf); if Assigned(Result) then Exit;
  Result := Check(FZonaDer2Sup); if Assigned(Result) then Exit;
  Result := Check(FZonaDer2Inf); if Assigned(Result) then Exit;
  Result := Check(FZonaDer1Sup); if Assigned(Result) then Exit;
  Result := Check(FZonaDer1Inf); if Assigned(Result) then Exit;
  Result := Check(FZonaAbajoIzq); if Assigned(Result) then Exit;
  Result := Check(FZonaAbajoCen); if Assigned(Result) then Exit;
  Result := Check(FZonaAbajoDer);
end;

procedure TFormPrincipal.TimerTick(Sender: TObject);
var
  z: TZonaDock;
  p: TPoint;
  n: Integer;
begin
  if FProc <> nil then LeerSalidaProceso;
  if FDepurador <> nil then LeerSalidaDepurador;

  if FResize <> rNinguno then
  begin
    if EstadoBoton(1) < 0 then
    begin
      p := ScreenToClient(Mouse.CursorPos);
      case FResize of
        rIzq:
          begin
            n := p.X;
            if n < 120 then n := 120;
            if n > ClientWidth - 500 then n := ClientWidth - 500;
            FZonaIzq1Sup.Tamano := n; FZonaIzq1Inf.Tamano := n;
          end;
        rIzqMid:
          begin
            if (FZonaIzq2Sup <> nil) and FZonaIzq2Sup.Visible then
            begin
              n := p.X - FZonaIzq1Sup.Tamano - 5;
              if n < 120 then n := 120;
              if n > ClientWidth - 500 then n := ClientWidth - 500;
              FZonaIzq2Sup.Tamano := n; FZonaIzq2Inf.Tamano := n;
            end
            else
            begin
              n := p.X;
              if n < 120 then n := 120;
              if n > ClientWidth - 500 then n := ClientWidth - 500;
              FZonaIzq1Sup.Tamano := n; FZonaIzq1Inf.Tamano := n;
            end;
          end;
        rDer:
          begin
            n := ClientWidth - p.X;
            if n < 120 then n := 120;
            if n > ClientWidth - 500 then n := ClientWidth - 500;
            FZonaDer1Sup.Tamano := n; FZonaDer1Inf.Tamano := n;
          end;
        rDerMid:
          begin
            if (FZonaDer2Sup <> nil) and FZonaDer2Sup.Visible then
            begin
              n := ClientWidth - p.X - FZonaDer1Sup.Tamano - 5;
              if n < 120 then n := 120;
              if n > ClientWidth - 500 then n := ClientWidth - 500;
              FZonaDer2Sup.Tamano := n; FZonaDer2Inf.Tamano := n;
            end
            else
            begin
              n := ClientWidth - p.X;
              if n < 120 then n := 120;
              if n > ClientWidth - 500 then n := ClientWidth - 500;
              FZonaDer1Sup.Tamano := n; FZonaDer1Inf.Tamano := n;
            end;
          end;
        rAbajo:
          begin
            n := ClientHeight - p.Y;
            if n < 100 then n := 100;
            if n > ClientHeight - 260 then n := ClientHeight - 260;
            if n < 100 then n := 100;
            FZonaAbajoIzq.Tamano := n; FZonaAbajoCen.Tamano := n; FZonaAbajoDer.Tamano := n;
          end;
        rAbW1:
          begin
            n := p.X;
            if n < 60 then n := 60;
            if n > ClientWidth - 180 then n := ClientWidth - 180;
            FAbW1 := n;
          end;
        rAbW2:
          begin
            n := p.X - FAbW1 - 5;
            if n < 60 then n := 60;
            if n > ClientWidth - FAbW1 - 120 then n := ClientWidth - FAbW1 - 120;
            FAbW2 := n;
          end;
        rSepIzq1:
          begin
            n := p.Y - FZonaIzq1Sup.Top;
            if n < 40 then n := 40;
            if n > FZonaIzq1Sup.Height + FZonaIzq1Inf.Height - 40 then n := FZonaIzq1Sup.Height + FZonaIzq1Inf.Height - 40;
            FSplitIzq1 := n;
          end;
        rSepIzq2:
          begin
            n := p.Y - FZonaIzq2Sup.Top;
            if n < 40 then n := 40;
            if n > FZonaIzq2Sup.Height + FZonaIzq2Inf.Height - 40 then n := FZonaIzq2Sup.Height + FZonaIzq2Inf.Height - 40;
            FSplitIzq2 := n;
          end;
        rSepDer1:
          begin
            n := p.Y - FZonaDer1Sup.Top;
            if n < 40 then n := 40;
            if n > FZonaDer1Sup.Height + FZonaDer1Inf.Height - 40 then n := FZonaDer1Sup.Height + FZonaDer1Inf.Height - 40;
            FSplitDer1 := n;
          end;
        rSepDer2:
          begin
            n := p.Y - FZonaDer2Sup.Top;
            if n < 40 then n := 40;
            if n > FZonaDer2Sup.Height + FZonaDer2Inf.Height - 40 then n := FZonaDer2Sup.Height + FZonaDer2Inf.Height - 40;
            FSplitDer2 := n;
          end;
      end;
      Recalcular;
      Exit;
    end
    else
    begin
      FResize := rNinguno;
      FTimer.Interval := 120;
      GuardarLayout;
    end;
  end;

  FEstado.Poner(5, FormatDateTime('dd/mm/yyyy', Now));
  FEstado.Poner(6, FormatDateTime('hh:nn:ss', Now));

  if FFlyout.Visible then
  begin
    if RatonEn(FFlyout) then Exit;
    if Assigned(FFlyoutZona) and RatonEn(FFlyoutZona) then Exit;
    OcultarFlyout;
    Exit;
  end;
  z := ZonaBajoRaton;
  if Assigned(z) then MostrarFlyout(z);
end;

procedure TFormPrincipal.DoPinChange(Sender: TObject);
begin
  Recalcular;
end;

procedure TFormPrincipal.DoMoverClick(Sender: TObject);
var
  f: TForm;
  lbl: TLabel;
  i: Integer;

  function MkBtn(const Cap: string; X, Y, W, H, Tag: Integer; Ocupada: Boolean): TBotonTema;
  begin
    Result := TBotonTema.Create(f);
    Result.Parent := f;
    Result.Caption := Cap;
    Result.SetBounds(X, Y, W, H);
    Result.Tag := Tag;
    Result.OnClick := DoMoverOpcion;
    Result.Destacado := Ocupada;
  end;

  function Txt(Z: TZonaDock; const Base: string): string;
  begin
    if Z.Pestanas.Paginas.Count > 0 then
      Result := Base + ' (' + IntToStr(Z.Pestanas.Paginas.Count) + ')'
    else
      Result := Base + ' (vacia)';
  end;

begin
  if not (Sender is TZonaDock) then Exit;
  FZonaMover := TZonaDock(Sender);

  f := TForm.CreateNew(Self);
  try
    f.Caption := 'Mover pestaa';
    f.BorderStyle := bsDialog;
    f.Position := poOwnerFormCenter;
    f.SetBounds(0, 0, 760, 360);
    f.Color := TemaActual.Panel;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;
    f.Font.Color := TemaActual.Texto;

    lbl := TLabel.Create(f); lbl.Parent := f;
    lbl.Caption := 'Pestaa a mover:'; lbl.SetBounds(320, 16, 120, 20); lbl.Font.Color := TemaActual.Texto;

    FMoveCombo := TDesplegable.Create(f);
    FMoveCombo.Parent := f;
    FMoveCombo.SetBounds(300, 38, 160, 26);
    for i := 0 to FZonaMover.Pestanas.Paginas.Count - 1 do
      FMoveCombo.Items.Add(FZonaMover.Pestanas.Paginas[i]);
    FMoveCombo.ItemIndex := FZonaMover.Pestanas.Indice;

    lbl := TLabel.Create(f); lbl.Parent := f; lbl.Caption := 'Ocupada = resaltada / Vaca = fondo normal';
    lbl.SetBounds(250, 70, 280, 18); lbl.Font.Color := TemaActual.TextoSuave;

    lbl := TLabel.Create(f); lbl.Parent := f; lbl.Caption := 'Panel I'; lbl.SetBounds(20, 95, 120, 18); lbl.Font.Color := TemaActual.TextoSuave;
    lbl := TLabel.Create(f); lbl.Parent := f; lbl.Caption := 'Panel I2'; lbl.SetBounds(180, 95, 120, 18); lbl.Font.Color := TemaActual.TextoSuave;
    lbl := TLabel.Create(f); lbl.Parent := f; lbl.Caption := 'Panel D2'; lbl.SetBounds(460, 95, 120, 18); lbl.Font.Color := TemaActual.TextoSuave;
    lbl := TLabel.Create(f); lbl.Parent := f; lbl.Caption := 'Panel D'; lbl.SetBounds(620, 95, 120, 18); lbl.Font.Color := TemaActual.TextoSuave;

    MkBtn(Txt(FZonaIzq1Sup,'Superior'), 20, 120, 140, 30, 101, FZonaIzq1Sup.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaIzq1Inf,'Inferior'), 20, 156, 140, 30, 102, FZonaIzq1Inf.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaIzq2Sup,'Superior'), 180,120, 140, 30, 111, FZonaIzq2Sup.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaIzq2Inf,'Inferior'), 180,156, 140, 30, 112, FZonaIzq2Inf.Pestanas.Paginas.Count > 0);

    MkBtn(Txt(FZonaDer2Sup,'Superior'), 460,120, 140, 30, 211, FZonaDer2Sup.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaDer2Inf,'Inferior'), 460,156, 140, 30, 212, FZonaDer2Inf.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaDer1Sup,'Superior'), 620,120, 120, 30, 201, FZonaDer1Sup.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaDer1Inf,'Inferior'), 620,156, 120, 30, 202, FZonaDer1Inf.Pestanas.Paginas.Count > 0);

    lbl := TLabel.Create(f); lbl.Parent := f; lbl.Caption := 'Panel inferior (3 secciones)';
    lbl.SetBounds(290, 210, 200, 18); lbl.Font.Color := TemaActual.TextoSuave;
    MkBtn(Txt(FZonaAbajoIzq,'Izquierda'), 200, 235, 110, 30, 301, FZonaAbajoIzq.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaAbajoCen,'Centro'),    315, 235, 110, 30, 302, FZonaAbajoCen.Pestanas.Paginas.Count > 0);
    MkBtn(Txt(FZonaAbajoDer,'Derecha'),   430, 235, 110, 30, 303, FZonaAbajoDer.Pestanas.Paginas.Count > 0);

    MkBtn('Cerrar', 650, 310, 90, 30, 999, False);

    f.ShowModal;
  finally
    FMoveCombo := nil;
    f.Free;
  end;
end;

procedure TFormPrincipal.DoMoverOpcion(Sender: TObject);
var
  tag, tabIdx: Integer;
  tabName: string;
  dest: TZonaDock;

  function Txt(Z: TZonaDock; const Base: string): string;
  begin
    if Z.Pestanas.Paginas.Count > 0 then
      Result := Base + ' (' + IntToStr(Z.Pestanas.Paginas.Count) + ')'
    else
      Result := Base + ' (vacia)';
  end;

begin
  if not (Sender is TBotonTema) then Exit;
  tag := TBotonTema(Sender).Tag;
  tabIdx := -1;
  tabName := '';
  if Assigned(FMoveCombo) then
  begin
    tabIdx := FMoveCombo.ItemIndex;
    if (tabIdx >= 0) and (tabIdx < FMoveCombo.Items.Count) then
      tabName := FMoveCombo.Items[tabIdx];
  end;

  if (TBotonTema(Sender).Owner is TForm) then
  begin
    if tag = 999 then
    begin
      TForm(TBotonTema(Sender).Owner).ModalResult := mrOk;
      Exit;
    end;
  end;

  dest := nil;
  case tag of
    101: dest := FZonaIzq1Sup;
    102: dest := FZonaIzq1Inf;
    111: dest := FZonaIzq2Sup;
    112: dest := FZonaIzq2Inf;
    201: dest := FZonaDer1Sup;
    202: dest := FZonaDer1Inf;
    211: dest := FZonaDer2Sup;
    212: dest := FZonaDer2Inf;
    301: dest := FZonaAbajoIzq;
    302: dest := FZonaAbajoCen;
    303: dest := FZonaAbajoDer;
  end;
  if (dest = nil) or (tabName = '') then Exit;

  if dest <> FZonaMover then
  begin
    if (tabIdx >= 0) and (tabIdx < FZonaMover.Pestanas.Paginas.Count) then
      FZonaMover.Pestanas.Paginas.Delete(tabIdx);
    dest.Pestanas.Paginas.Add(tabName);
    dest.Pestanas.Indice := dest.Pestanas.Paginas.Count - 1;
    if FZonaMover.Pestanas.Paginas.Count > 0 then
      FZonaMover.Pestanas.Indice := 0;
    FZonaMover.Refrescar;
    dest.Refrescar;
    Recalcular;
    ActualizarAbajo;

    if Assigned(FMoveCombo) then
    begin
      FMoveCombo.Items.Assign(FZonaMover.Pestanas.Paginas);
      if FMoveCombo.Items.Count > 0 then
        FMoveCombo.ItemIndex := 0
      else
        FMoveCombo.ItemIndex := -1;
    end;

    if (TBotonTema(Sender).Owner is TForm) then
      with TForm(TBotonTema(Sender).Owner) do
        for tabIdx := 0 to ControlCount - 1 do
          if Controls[tabIdx] is TBotonTema then
            case TBotonTema(Controls[tabIdx]).Tag of
              101: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaIzq1Sup,'Superior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaIzq1Sup.Pestanas.Paginas.Count > 0; end;
              102: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaIzq1Inf,'Inferior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaIzq1Inf.Pestanas.Paginas.Count > 0; end;
              111: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaIzq2Sup,'Superior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaIzq2Sup.Pestanas.Paginas.Count > 0; end;
              112: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaIzq2Inf,'Inferior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaIzq2Inf.Pestanas.Paginas.Count > 0; end;
              201: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaDer1Sup,'Superior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaDer1Sup.Pestanas.Paginas.Count > 0; end;
              202: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaDer1Inf,'Inferior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaDer1Inf.Pestanas.Paginas.Count > 0; end;
              211: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaDer2Sup,'Superior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaDer2Sup.Pestanas.Paginas.Count > 0; end;
              212: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaDer2Inf,'Inferior'); TBotonTema(Controls[tabIdx]).Destacado := FZonaDer2Inf.Pestanas.Paginas.Count > 0; end;
              301: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaAbajoIzq,'Izquierda'); TBotonTema(Controls[tabIdx]).Destacado := FZonaAbajoIzq.Pestanas.Paginas.Count > 0; end;
              302: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaAbajoCen,'Centro');    TBotonTema(Controls[tabIdx]).Destacado := FZonaAbajoCen.Pestanas.Paginas.Count > 0; end;
              303: begin TBotonTema(Controls[tabIdx]).Caption := Txt(FZonaAbajoDer,'Derecha');   TBotonTema(Controls[tabIdx]).Destacado := FZonaAbajoDer.Pestanas.Paginas.Count > 0; end;
            end;
  end;

  FEstado.Poner(4, 'Detalles: "' + tabName + '" movida');
end;

procedure TFormPrincipal.DoGripDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then Exit;
  if Sender = FGIzq then FResize := rIzq
  else if Sender = FGIzqMid then FResize := rIzqMid
  else if Sender = FGDEr then FResize := rDer
  else if Sender = FGDerMid then FResize := rDerMid
  else if Sender = FGAbajo then FResize := rAbajo
  else if Sender = FGAbW1 then FResize := rAbW1
  else if Sender = FGAbW2 then FResize := rAbW2
  else if Sender = FGSepIzq1 then FResize := rSepIzq1
  else if Sender = FGSepIzq2 then FResize := rSepIzq2
  else if Sender = FGSepDer1 then FResize := rSepDer1
  else if Sender = FGSepDer2 then FResize := rSepDer2
  else Exit;
  if FFlyout.Visible then OcultarFlyout;
  FTimer.Interval := 25;
end;

{ --------------------------------------------------------------- teclado etc }

procedure TFormPrincipal.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_F11 then
  begin
    if FModo = 2 then AplicarModo(0) else AplicarModo(2);
    Key := 0;
  end
  else if Key = VK_F1 then
  begin
    DoAyuda(nil);
    Key := 0;
  end
  else if (Key = VK_DELETE) and (FDoc = 1) and (FHoja <> nil) and (FHoja.SelComp >= 0) then
  begin
    if (ActiveControl is TEdit) or (ActiveControl is TMemo) or (ActiveControl is TSpinEdit) then Exit;
    FHoja.EliminarSeleccionado;
    DoHojaSelChange(nil);
    Key := 0;
  end;
end;

procedure TFormPrincipal.FormClose2(Sender: TObject; var Action: TCloseAction);
var
  i: Integer;
  hayModificados: Boolean;
  resp: Integer;
begin
  hayModificados := False;
  if FDocumentos <> nil then
    for i := 0 to FDocumentos.Count - 1 do
    begin
      if TDocumento(FDocumentos[i]).Modificado then
      begin
        hayModificados := True;
        Break;
      end;
    end;

  if hayModificados then
  begin
    resp := MessageDlg('Hay archivos con cambios sin guardar.'#13#10'Desea guardarlos antes de salir?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if resp = mrCancel then
    begin
      Action := caNone;
      Exit;
    end;
    if resp = mrYes then
    begin
      GuardarTodos;
      // si aun quedan modificados no cerramos
      for i := 0 to FDocumentos.Count - 1 do
        if TDocumento(FDocumentos[i]).Modificado then
        begin
          Action := caNone;
          Exit;
        end;
    end
    else
    begin
      Action := caNone;
      Exit;
    end;
  end;

  if FProyectoArchivo <> '' then
    GuardarProyecto;
  GuardarLayout;
  Action := caFree;
end;

{ ------------------------------------------------------------------ layout io }

function TFormPrincipal.DirDatos: string;
var
  base, marca: string;
begin
  base := ExtractFileDir(ParamStr(0));
  marca := IncludeTrailingPathDelimiter(base) + '_sc_';
  if FileExists(marca) then
    Result := IncludeTrailingPathDelimiter(base) + 'data'
  else
  begin
    Result := GetEnvironmentVariable('APPDATA');
    if Result = '' then Result := base;
    Result := IncludeTrailingPathDelimiter(Result) + 'Desart';
  end;
  if not DirectoryExists(Result) then
    ForceDirectories(Result);
end;

function TFormPrincipal.RutaConfigGlobal: string;
begin
  Result := IncludeTrailingPathDelimiter(DirDatos) + 'Desart.ini';
end;

procedure TFormPrincipal.CargarConfigGlobal;
var
  ini: TIniFile;
  ruta: string;
begin
  ruta := RutaConfigGlobal;
  if not FileExists(ruta) then
  begin
    ini := TIniFile.Create(ruta);
    try
      ini.WriteInteger('Desart', 'Version', 1);
      ini.WriteString('Desart', 'Nombre', 'Desart');
    finally
      ini.Free;
    end;
  end;
end;

function TFormPrincipal.RutaSistemaDoc(const ADoc: TDocumento): string;
begin
  if ADoc.Archivo <> '' then
    Result := ADoc.RutaSistemaDe(ADoc.Archivo)
  else
    Result := IncludeTrailingPathDelimiter(FDirProyecto) + ADoc.Nombre + '.pt';
end;

procedure TFormPrincipal.CargarLayout;
var
  ini: TIniFile;
  ruta: string;
  anc, alt, x, y: Integer;
begin
  ruta := IncludeTrailingPathDelimiter(DirDatos) + 'layout.ini';
  if not FileExists(ruta) then Exit;
  ini := TIniFile.Create(ruta);
  try
    anc := ini.ReadInteger('Ventana', 'Ancho', 0);
    alt := ini.ReadInteger('Ventana', 'Alto', 0);
    if (anc >= 760) and (alt >= 520) then
    begin
      x := ini.ReadInteger('Ventana', 'X', Left);
      y := ini.ReadInteger('Ventana', 'Y', Top);
      if (x < -50) or (x > Screen.Width - 200) then x := 100;
      if (y < -10) or (y > Screen.Height - 200) then y := 60;
      SetBounds(x, y, anc, alt);
    end;

    FTemaIdx := ini.ReadInteger('Ventana', 'Tema', 0);
    if (FTemaIdx < 0) or (FTemaIdx > 4) then FTemaIdx := 0;

    FModo := ini.ReadInteger('Ventana', 'Modo', 0);
    if (FModo < 0) or (FModo > 2) then FModo := 0;

    FZonaIzq1Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoIzq1', ini.ReadInteger('Zonas', 'AnchoIzq', FZonaIzq1Sup.Tamano));
    FZonaIzq1Inf.Tamano := FZonaIzq1Sup.Tamano;
    FZonaIzq2Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoIzq2', FZonaIzq2Sup.Tamano);
    FZonaIzq2Inf.Tamano := FZonaIzq2Sup.Tamano;
    FZonaDer1Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoDer1', ini.ReadInteger('Zonas', 'AnchoDer', FZonaDer1Sup.Tamano));
    FZonaDer1Inf.Tamano := FZonaDer1Sup.Tamano;
    FZonaDer2Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoDer2', FZonaDer2Sup.Tamano);
    FZonaDer2Inf.Tamano := FZonaDer2Sup.Tamano;
    FZonaAbajoIzq.Tamano := ini.ReadInteger('Zonas', 'AltoAbajo', FZonaAbajoIzq.Tamano);
    FZonaAbajoCen.Tamano := FZonaAbajoIzq.Tamano;
    FZonaAbajoDer.Tamano := FZonaAbajoIzq.Tamano;
    FAbW1 := ini.ReadInteger('Zonas', 'AbW1', 0);
    FAbW2 := ini.ReadInteger('Zonas', 'AbW2', 0);
    FSplitIzq1 := ini.ReadInteger('Zonas', 'SplitIzq1', 0);
    FSplitIzq2 := ini.ReadInteger('Zonas', 'SplitIzq2', 0);
    FSplitDer1 := ini.ReadInteger('Zonas', 'SplitDer1', 0);
    FSplitDer2 := ini.ReadInteger('Zonas', 'SplitDer2', 0);
    FColocRect.Left := ini.ReadInteger('Form', 'ColocX', FColocRect.Left);
    FColocRect.Top := ini.ReadInteger('Form', 'ColocY', FColocRect.Top);
    FColocRect.Right := FColocRect.Left + ini.ReadInteger('Form', 'ColocW', FColocRect.Right - FColocRect.Left);
    FColocRect.Bottom := FColocRect.Top + ini.ReadInteger('Form', 'ColocH', FColocRect.Bottom - FColocRect.Top);
    if FZonaIzq1Sup.Tamano < 120 then FZonaIzq1Sup.Tamano := 120;
    if FZonaIzq2Sup.Tamano < 120 then FZonaIzq2Sup.Tamano := 120;
    if FZonaDer1Sup.Tamano < 120 then FZonaDer1Sup.Tamano := 120;
    if FZonaDer2Sup.Tamano < 120 then FZonaDer2Sup.Tamano := 120;
    if FZonaAbajoIzq.Tamano < 100 then FZonaAbajoIzq.Tamano := 100;

    FZonaIzq1Sup.Pestanas.Indice := ini.ReadInteger('Pestanas', 'Izq1Sup', 0);
    FZonaIzq2Sup.Pestanas.Indice := ini.ReadInteger('Pestanas', 'Izq2Sup', 0);
    FZonaDer1Sup.Pestanas.Indice := ini.ReadInteger('Pestanas', 'Der1Sup', 0);
    FZonaDer2Sup.Pestanas.Indice := ini.ReadInteger('Pestanas', 'Der2Sup', 0);
    FZonaAbajoIzq.Pestanas.Indice := ini.ReadInteger('Pestanas', 'Abajo', 0);
    FModoBuild := ini.ReadInteger('Proyecto', 'ModoBuild', 0);
    if (FModoBuild < 0) or (FModoBuild > 1) then FModoBuild := 0;
    FDirProyecto := Trim(ini.ReadString('Proyecto', 'Dir', FDirProyecto));
    FExeSalida := Trim(ini.ReadString('Proyecto', 'Exe', FExeSalida));
    FFpcRuta := Trim(ini.ReadString('Entorno', 'FPC', FFpcRuta));
    FGdbRuta := Trim(ini.ReadString('Entorno', 'GDB', FGdbRuta));
    if FDesComp <> nil then FDesComp.ItemIndex := FModoBuild;
  finally
    ini.Free;
  end;
  if FColocSpin[0] <> nil then
  begin
    FColocSpin[0].Value := FColocRect.Left; FColocSpin[1].Value := FColocRect.Top;
    FColocSpin[2].Value := FColocRect.Right - FColocRect.Left; FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FPropSpin[2] <> nil then
  begin
    FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
    FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FHoja <> nil then begin FHoja.FormRect := FColocRect; FHoja.Invalidate; end;
  RestaurarArchivos;
end;

procedure TFormPrincipal.GuardarLayout;
var
  ini: TIniFile;
  i, n, activo: Integer;
begin
  ini := TIniFile.Create(IncludeTrailingPathDelimiter(DirDatos) + 'layout.ini');
  try
    ini.WriteInteger('Ventana', 'X', Left);
    ini.WriteInteger('Ventana', 'Y', Top);
    ini.WriteInteger('Ventana', 'Ancho', Width);
    ini.WriteInteger('Ventana', 'Alto', Height);
    ini.WriteInteger('Ventana', 'Tema', FTemaIdx);
    ini.WriteInteger('Ventana', 'Modo', FModo);
    ini.WriteInteger('Zonas', 'AnchoIzq1', FZonaIzq1Sup.Tamano);
    ini.WriteInteger('Zonas', 'AnchoIzq2', FZonaIzq2Sup.Tamano);
    ini.WriteInteger('Zonas', 'AnchoDer1', FZonaDer1Sup.Tamano);
    ini.WriteInteger('Zonas', 'AnchoDer2', FZonaDer2Sup.Tamano);
    ini.WriteInteger('Zonas', 'AltoAbajo', FZonaAbajoIzq.Tamano);
    ini.WriteInteger('Zonas', 'AbW1', FAbW1);
    ini.WriteInteger('Zonas', 'AbW2', FAbW2);
    ini.WriteInteger('Zonas', 'SplitIzq1', FSplitIzq1);
    ini.WriteInteger('Zonas', 'SplitIzq2', FSplitIzq2);
    ini.WriteInteger('Zonas', 'SplitDer1', FSplitDer1);
    ini.WriteInteger('Zonas', 'SplitDer2', FSplitDer2);
    ini.WriteInteger('Form', 'ColocX', FColocRect.Left);
    ini.WriteInteger('Form', 'ColocY', FColocRect.Top);
    ini.WriteInteger('Form', 'ColocW', FColocRect.Right - FColocRect.Left);
    ini.WriteInteger('Form', 'ColocH', FColocRect.Bottom - FColocRect.Top);
      ini.WriteInteger('Pestanas', 'Izq1Sup', FZonaIzq1Sup.Pestanas.Indice);
    ini.WriteInteger('Pestanas', 'Izq2Sup', FZonaIzq2Sup.Pestanas.Indice);
    ini.WriteInteger('Pestanas', 'Der1Sup', FZonaDer1Sup.Pestanas.Indice);
    ini.WriteInteger('Pestanas', 'Der2Sup', FZonaDer2Sup.Pestanas.Indice);
    ini.WriteInteger('Pestanas', 'Abajo', FZonaAbajoIzq.Pestanas.Indice);
    ini.WriteInteger('Proyecto', 'ModoBuild', FModoBuild);
    ini.WriteString('Proyecto', 'Dir', FDirProyecto);
    ini.WriteString('Proyecto', 'Exe', FExeSalida);
    ini.WriteString('Entorno', 'FPC', FFpcRuta);
    ini.WriteString('Entorno', 'GDB', FGdbRuta);
    if FDocumentos <> nil then
    begin
      n := 0;
      activo := -1;
      for i := 0 to FDocumentos.Count - 1 do
      begin
        if TDocumento(FDocumentos[i]).Archivo <> '' then
        begin
          n := n + 1;
          ini.WriteString('Archivos', 'Archivo' + IntToStr(n - 1), TDocumento(FDocumentos[i]).Archivo);
          if FActivo = i then activo := n - 1;
        end;
      end;
      ini.WriteInteger('Archivos', 'Count', n);
      ini.WriteInteger('Archivos', 'Activo', activo);
    end;
  finally
    ini.Free;
  end;
end;

procedure TFormPrincipal.CargarProyecto;
var
  ini: TIniFile;
  ruta, s, line: string;
  p, idx: Integer;
  done: Boolean;
begin
  ruta := FProyectoArchivo;
  if ruta = '' then ruta := IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.desart';
  if not FileExists(ruta) then Exit;
  ini := TIniFile.Create(ruta);
  try
    FDirProyecto := Trim(ini.ReadString('Proyecto', 'Dir', FDirProyecto));
    FExeSalida := Trim(ini.ReadString('Proyecto', 'Exe', FExeSalida));
    FModoBuild := ini.ReadInteger('Proyecto', 'ModoBuild', FModoBuild);
    if FNotas <> nil then
    begin
      s := ini.ReadString('Notas', 'Texto', '');
      s := StringReplace(s, '<NL>', LineEnding, [rfReplaceAll]);
      FNotas.Lines.Text := s;
    end;
    if FTodoList <> nil then
    begin
      s := ini.ReadString('Todo', 'Texto', '');
      FTodoList.Items.BeginUpdate;
      try
        FTodoList.Clear;
        while s <> '' do
        begin
          p := Pos('<NL>', s);
          if p > 0 then begin line := Copy(s, 1, p - 1); Delete(s, 1, p + 3); end
          else begin line := s; s := ''; end;
          if line = '' then Continue;
          done := Pos('1|', line) = 1;
          if (Pos('1|', line) = 1) or (Pos('0|', line) = 1) then Delete(line, 1, 2)
          else if Pos('[x] ', line) = 1 then begin done := True; Delete(line, 1, 4); end
          else if Pos('[ ] ', line) = 1 then begin done := False; Delete(line, 1, 4); end;
          idx := FTodoList.Items.Add(line);
          FTodoList.Checked[idx] := done;
        end;
      finally
        FTodoList.Items.EndUpdate;
      end;
    end;
    FProyectoArchivo := ruta;
  finally
    ini.Free;
  end;
end;

procedure TFormPrincipal.GuardarProyecto;
var
  ini: TIniFile;
  ruta, s, item: string;
  i: Integer;
begin
  ruta := FProyectoArchivo;
  if ruta = '' then ruta := IncludeTrailingPathDelimiter(FDirProyecto) + 'proyecto.desart';
  ForceDirectories(ExtractFileDir(ruta));
  ini := TIniFile.Create(ruta);
  try
    ini.WriteString('Proyecto', 'Nombre', ChangeFileExt(ExtractFileName(FExeSalida), ''));
    ini.WriteString('Proyecto', 'Dir', FDirProyecto);
    ini.WriteString('Proyecto', 'Exe', FExeSalida);
    ini.WriteInteger('Proyecto', 'ModoBuild', FModoBuild);
    if (DocumentoActual <> nil) and (DocumentoActual.Archivo <> '') then
      ini.WriteString('Proyecto', 'ArchivoPrincipal', DocumentoActual.Archivo);
    if FNotas <> nil then
    begin
      s := StringReplace(FNotas.Lines.Text, #13#10, '<NL>', [rfReplaceAll]);
      s := StringReplace(s, #10, '<NL>', [rfReplaceAll]);
      ini.WriteString('Notas', 'Texto', s);
    end;
    if FTodoList <> nil then
    begin
      s := '';
      for i := 0 to FTodoList.Items.Count - 1 do
      begin
        if FTodoList.Checked[i] then item := '1|' + FTodoList.Items[i]
        else item := '0|' + FTodoList.Items[i];
        if s <> '' then s := s + '<NL>';
        s := s + item;
      end;
      ini.WriteString('Todo', 'Texto', s);
    end;
    FProyectoArchivo := ruta;
  finally
    ini.Free;
  end;
end;

procedure TFormPrincipal.ActualizarDer;
  procedure ActualizarZona(Z: TZonaDock);
  var
    i: Integer;
    nombre: string;
    c: TControl;
  begin
    if (Z = nil) or (Z.Pestanas = nil) then Exit;
    nombre := '';
    if (Z.Pestanas.Indice >= 0) and (Z.Pestanas.Indice < Z.Pestanas.Paginas.Count) then
      nombre := Z.Pestanas.Paginas[Z.Pestanas.Indice];
    for i := 0 to Z.Contenido.ControlCount - 1 do
    begin
      c := Z.Contenido.Controls[i];
      if (c = FInspector) or (c = FEventosLista) then
        c.Visible := False;
    end;
    if nombre = 'Propiedades' then
    begin
      if FInspector <> nil then begin FInspector.Parent := Z.Contenido; FInspector.Visible := True; end;
    end
    else if nombre = 'Eventos' then
    begin
      if FEventosLista <> nil then begin FEventosLista.Parent := Z.Contenido; FEventosLista.Visible := True; end;
    end;
  end;
begin
  ActualizarZona(FZonaDer1Sup);
  ActualizarZona(FZonaDer1Inf);
  ActualizarZona(FZonaDer2Sup);
  ActualizarZona(FZonaDer2Inf);
end;

procedure TFormPrincipal.DoDerTab(Sender: TObject);
begin
  ActualizarDer;
end;

procedure TFormPrincipal.ActualizarAbajo;
  procedure ActualizarZona(Z: TZonaDock);
  var
    i: Integer;
    nombre: string;
    c: TControl;
  begin
    if (Z = nil) or (Z.Pestanas = nil) then Exit;
    nombre := '';
    if (Z.Pestanas.Indice >= 0) and (Z.Pestanas.Indice < Z.Pestanas.Paginas.Count) then
      nombre := Z.Pestanas.Paginas[Z.Pestanas.Indice];

    for i := 0 to Z.Contenido.ControlCount - 1 do
    begin
      c := Z.Contenido.Controls[i];
      if (c = FNotas) or (c = FTodoPanel) or (c = FPanelColoc) or (c = FConsola) or
         (c = FTrazas) or (c = FMensajes) or (c = FDiag) then
        c.Visible := False;
    end;

    if nombre = 'Notas' then begin FNotas.Parent := Z.Contenido; FNotas.Visible := True; end
    else if nombre = 'Todo' then begin FTodoPanel.Parent := Z.Contenido; FTodoPanel.Visible := True; end
    else if (nombre = 'Colocacion del Form') or (nombre = 'Colocacion del Form') then begin FPanelColoc.Parent := Z.Contenido; FPanelColoc.Visible := True; FPanelColoc.Invalidate; end
    else if nombre = 'Consola' then begin FConsola.Parent := Z.Contenido; FConsola.Visible := True; end
    else if nombre = 'Trazas' then begin FTrazas.Parent := Z.Contenido; FTrazas.Visible := True; end
    else if nombre = 'Mensajes' then begin FMensajes.Parent := Z.Contenido; FMensajes.Visible := True; end
    else if (nombre = 'Diagnostico') or (nombre = 'Diagnostico') then begin FDiag.Parent := Z.Contenido; FDiag.Visible := True; end;
  end;
begin
  ActualizarZona(FZonaAbajoIzq);
  ActualizarZona(FZonaAbajoCen);
  ActualizarZona(FZonaAbajoDer);
end;

procedure TFormPrincipal.DoAbajoTab(Sender: TObject);
begin
  ActualizarAbajo;
end;

procedure TFormPrincipal.DoHojaRectChange(Sender: TObject);
begin
  if FHoja = nil then Exit;
  FColocRect := FHoja.FormRect;
  if FColocSpin[0] <> nil then
  begin
    FColocSpin[0].Value := FColocRect.Left; FColocSpin[1].Value := FColocRect.Top;
    FColocSpin[2].Value := FColocRect.Right - FColocRect.Left; FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if (FHoja <> nil) and (FHoja.SelComp = -1) and (FPropSpin[2] <> nil) then
  begin
    FPropSpin[2].OnChange := nil; FPropSpin[3].OnChange := nil; FPropSpin[4].OnChange := nil; FPropSpin[5].OnChange := nil;
    FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
    FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
    FPropSpin[2].OnChange := DoPropChange; FPropSpin[3].OnChange := DoPropChange; FPropSpin[4].OnChange := DoPropChange; FPropSpin[5].OnChange := DoPropChange;
  end;
  if FPanelColoc <> nil then FPanelColoc.Invalidate;
end;

procedure TFormPrincipal.DoHojaSelChange(Sender: TObject);
var
  c: TDesComp;
  old0, old1, oldT, oldM: TNotifyEvent;
begin
  if (FHoja = nil) or (FPropEdt[0] = nil) then Exit;
  old0 := FPropEdt[0].OnChange; FPropEdt[0].OnChange := nil;
  old1 := FPropEdt[1].OnChange; FPropEdt[1].OnChange := nil;
  oldT := nil; oldM := nil;
  if FPropEdtTexto <> nil then begin oldT := FPropEdtTexto.OnChange; FPropEdtTexto.OnChange := nil; end;
  if FPropChkMarcado <> nil then begin oldM := FPropChkMarcado.OnClick; FPropChkMarcado.OnClick := nil; end;
  if FPropSpin[2] <> nil then begin FPropSpin[2].OnChange := nil; FPropSpin[3].OnChange := nil; FPropSpin[4].OnChange := nil; FPropSpin[5].OnChange := nil; end;
  if FHoja.SelComp >= 0 then
  begin
    c := FHoja.Comps[FHoja.SelComp];
    FPropEdt[0].Text := c.Nombre;
    FPropEdt[1].Text := c.Caption;
    if FPropEdtTexto <> nil then
      if (c.Tipo = 'ListBox') or (c.Tipo = 'ComboBox') then FPropEdtTexto.Text := c.Items
      else FPropEdtTexto.Text := c.Texto;
    if FPropChkMarcado <> nil then FPropChkMarcado.Checked := c.Marcado;
    if FPropSpin[2] <> nil then
    begin
      FPropSpin[2].Value := c.R.Left; FPropSpin[3].Value := c.R.Top;
      FPropSpin[4].Value := c.R.Right - c.R.Left; FPropSpin[5].Value := c.R.Bottom - c.R.Top;
    end;
  end
  else
  begin
    FPropEdt[0].Text := 'Formulario1';
    FPropEdt[1].Text := FHoja.Titulo;
    if FPropEdtTexto <> nil then FPropEdtTexto.Text := '';
    if FPropChkMarcado <> nil then FPropChkMarcado.Checked := False;
    if FPropSpin[2] <> nil then
    begin
      FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
      FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
    end;
  end;
  FPropEdt[0].OnChange := old0;
  FPropEdt[1].OnChange := old1;
  if FPropEdtTexto <> nil then FPropEdtTexto.OnChange := oldT;
  if FPropChkMarcado <> nil then FPropChkMarcado.OnClick := oldM;
  if FPropSpin[2] <> nil then begin FPropSpin[2].OnChange := DoPropChange; FPropSpin[3].OnChange := DoPropChange; FPropSpin[4].OnChange := DoPropChange; FPropSpin[5].OnChange := DoPropChange; end;
  ActualizarNavegacion;
  FCtxLbl.Visible := (FDoc = 1) and (FHoja <> nil) and (FHoja.SelComp < 0);
  RefrescarInspectorLateral;
end;

procedure TFormPrincipal.RefrescarInspectorLateral;

  procedure Add(const K, V: string); begin FInspector.Strings.Values[K] := V; end;

  function PropToStr(Obj: TObject; P: PPropInfo): string;
  var
    v: Int64;
    c: TColor;
  begin
    Result := '';
    case P^.PropType^.Kind of
      tkInteger, tkInt64, tkQWord:
        begin
          v := GetOrdProp(Obj, P);
          if P^.PropType^.Name = 'TColor' then
            Result := ColorToString(TColor(v))
          else if P^.PropType^.Name = 'TCursor' then
            Result := CursorToString(TCursor(v))
          else
            Result := IntToStr(v);
        end;
      tkEnumeration:
        Result := GetEnumName(P^.PropType, GetOrdProp(Obj, P));
      tkSet:
        Result := GetSetProp(Obj, P, True);
      tkFloat:
        Result := FloatToStr(GetFloatProp(Obj, P));
      tkSString, tkLString, tkAString, tkUString, tkWString:
        Result := GetStrProp(Obj, P);
      tkClass:
        begin
          if GetObjectProp(Obj, P) = nil then Result := '(ninguno)'
          else if GetObjectProp(Obj, P) is TComponent then
            Result := TComponent(GetObjectProp(Obj, P)).Name
          else
            Result := '(' + GetObjectProp(Obj, P).ClassName + ')';
        end;
      tkMethod:
        begin
          if GetMethodProp(Obj, P).Code = nil then Result := ''
          else Result := '(asignado)';
        end;
    else
      Result := GetPropValue(Obj, P^.Name, True);
    end;
  end;

  procedure AddProp(Obj: TObject; const PropName: string);
  var P: PPropInfo;
  begin
    P := GetPropInfo(Obj, PropName);
    if P = nil then Exit;
    Add(PropName, PropToStr(Obj, P));
  end;

  procedure SetPick(const K: string; const Vals: array of string);
  var ip: TItemProp; ii: Integer;
  begin
    if FInspector.Strings.IndexOfName(K) < 0 then Exit;
    ip := FInspector.ItemProps[K];
    if ip = nil then Exit;
    ip.EditStyle := esPickList;
    ip.PickList.Clear;
    ip.ReadOnly := False;
    for ii := Low(Vals) to High(Vals) do ip.PickList.Add(Vals[ii]);
  end;

  procedure SetEllipsis(const K: string);
  var ip: TItemProp;
  begin
    if FInspector.Strings.IndexOfName(K) < 0 then Exit;
    ip := FInspector.ItemProps[K];
    if ip <> nil then begin ip.EditStyle := esEllipsis; ip.ReadOnly := False; end;
  end;

  procedure SetReadOnlyKey(const K: string);
  var ip: TItemProp;
  begin
    if FInspector.Strings.IndexOfName(K) < 0 then Exit;
    ip := FInspector.ItemProps[K];
    if ip <> nil then ip.ReadOnly := True;
  end;

  procedure AddHeader(const Titulo: string);
  begin
    Add('[' + Titulo + ']', '----');
  end;

var
  c: TDesComp;
  t: string;
  obj: TObject;
  grupoColapsado: Boolean;
  grupos: TStringList;
  ci, cj: Integer;
  kn: string;
begin
  if FInspector = nil then Exit;
  FActualizandoInspector := True;
  try
    FInspector.Strings.BeginUpdate;
    try
      FInspector.Strings.Clear;
      if (FHoja <> nil) and (FHoja.SelComp >= 0) and (FHoja.SelComp < FHoja.CompCount) then
      begin
        c := FHoja.Comps[FHoja.SelComp];
        t := c.Tipo;
        obj := c.Control;

        if (t = 'Button') and (obj is TButton) then
        begin
          { ---- TButton: propiedades reales por RTTI, agrupadas ---- }
          AddHeader('Accion');
          AddProp(obj, 'Action');

          AddHeader('Apariencia');
          AddProp(obj, 'Caption');
          AddProp(obj, 'Color');
          AddProp(obj, 'Font');
          AddProp(obj, 'ParentFont');

          AddHeader('Comportamiento');
          AddProp(obj, 'Cancel');
          AddProp(obj, 'Default');
          AddProp(obj, 'Enabled');
          AddProp(obj, 'ModalResult');
          AddProp(obj, 'TabOrder');
          AddProp(obj, 'TabStop');
          AddProp(obj, 'Visible');

          AddHeader('Diseno');
          AddProp(obj, 'Align');
          AddProp(obj, 'AlignWithMargins');
          AddProp(obj, 'Anchors');
          AddProp(obj, 'AutoSize');
          AddProp(obj, 'BorderSpacing');
          AddProp(obj, 'Constraints');
          AddProp(obj, 'Height');
          AddProp(obj, 'Left');
          AddProp(obj, 'Top');
          AddProp(obj, 'Width');

          AddHeader('Ayuda');
          AddProp(obj, 'Cursor');
          AddProp(obj, 'HelpContext');
          AddProp(obj, 'HelpKeyword');
          AddProp(obj, 'HelpType');
          AddProp(obj, 'Hint');
          AddProp(obj, 'ParentShowHint');
          AddProp(obj, 'ShowHint');

          AddHeader('Arrastrar y soltar');
          AddProp(obj, 'DragCursor');
          AddProp(obj, 'DragKind');
          AddProp(obj, 'DragMode');

          AddHeader('Varios');
          AddProp(obj, 'BiDiMode');
          AddProp(obj, 'Name');
          Add('Tipo', c.Tipo);
          AddProp(obj, 'ParentBiDiMode');
          AddProp(obj, 'PopupMenu');
          AddProp(obj, 'ShowAccelChar');
          AddProp(obj, 'Tag');

          AddHeader('Metodos');
          Add('Click', '(sin parametros)');
          Add('Hide', '(sin parametros)');
          Add('SetFocus', '(sin parametros)');
          Add('Show', '(sin parametros)');
          Add('BringToFront', '(sin parametros)');
          Add('SendToBack', '(sin parametros)');
          Add('Invalidate', '(sin parametros)');
          Add('Repaint', '(sin parametros)');
        end
        else if (t = 'Label') then
        begin
          Add('Name', c.Nombre); Add('Type', c.Tipo);
          Add('Caption', c.Caption);
          Add('Alignment', c.Alignment);
          Add('AutoSize', BoolToStr(c.AutoSizeC, True));
          Add('WordWrap', BoolToStr(c.WordWrapC, True));
          Add('Transparent', BoolToStr(c.TransparentC, True));
          Add('Left', IntToStr(c.R.Left)); Add('Top', IntToStr(c.R.Top));
          Add('Width', IntToStr(c.R.Right - c.R.Left)); Add('Height', IntToStr(c.R.Bottom - c.R.Top));
          Add('Enabled', BoolToStr(c.Enabled, True)); Add('Visible', BoolToStr(c.Visible, True));
          Add('Color', IntToStr(Integer(c.Color))); Add('Hint', c.Hint);
        end
        else if (t = 'Edit') then
        begin
          Add('Name', c.Nombre); Add('Type', c.Tipo);
          Add('Text', c.Texto);
          Add('TextHint', c.TextHint);
          Add('Alignment', c.Alignment);
          Add('ReadOnly', BoolToStr(c.ReadOnlyC, True));
          Add('MaxLength', IntToStr(c.MaxLength));
          Add('Left', IntToStr(c.R.Left)); Add('Top', IntToStr(c.R.Top));
          Add('Width', IntToStr(c.R.Right - c.R.Left)); Add('Height', IntToStr(c.R.Bottom - c.R.Top));
          Add('Enabled', BoolToStr(c.Enabled, True)); Add('Visible', BoolToStr(c.Visible, True));
          Add('TabOrder', IntToStr(c.TabOrder)); Add('Hint', c.Hint);
          Add('Color', IntToStr(Integer(c.Color)));
        end
        else if (t = 'MainMenu') then
        begin
          Add('Name', c.Nombre); Add('Type', c.Tipo);
          Add('Items', c.Items); Add('Hint', c.Hint);
        end
        else if (t = 'PopupMenu') then
        begin
          Add('Name', c.Nombre); Add('Type', c.Tipo);
          Add('Items', c.Items); Add('AutoPopup', BoolToStr(c.Enabled, True)); Add('Hint', c.Hint);
        end
        else
        begin
          Add('Name', c.Nombre); Add('Type', c.Tipo);
          Add('Caption', c.Caption); Add('Text', c.Texto);
          Add('Left', IntToStr(c.R.Left)); Add('Top', IntToStr(c.R.Top));
          Add('Width', IntToStr(c.R.Right - c.R.Left)); Add('Height', IntToStr(c.R.Bottom - c.R.Top));
          Add('Hint', c.Hint); Add('Enabled', BoolToStr(c.Enabled, True));
          Add('Visible', BoolToStr(c.Visible, True)); Add('TabOrder', IntToStr(c.TabOrder));
          Add('Color', IntToStr(Integer(c.Color))); Add('Checked', BoolToStr(c.Marcado, True));
          Add('Items', c.Items);
        end;
      end
      else if FHoja <> nil then
      begin
        Add('Name', 'Form1'); Add('Type', 'TForm'); Add('Caption', FHoja.Titulo);
        Add('Left', IntToStr(FColocRect.Left)); Add('Top', IntToStr(FColocRect.Top));
        Add('Width', IntToStr(FColocRect.Right - FColocRect.Left));
        Add('Height', IntToStr(FColocRect.Bottom - FColocRect.Top));
        Add('Hint', ''); Add('Color', '');
      end
      else
        Add('(sin seleccion)', '');
    finally
      FInspector.Strings.EndUpdate;
    end;

    { aplicar grupos colapsados }
    if (FInspectorColapsados <> nil) and (FInspectorColapsados.Count > 0) then
    begin
      ci := 0;
      while ci < FInspector.Strings.Count do
      begin
        kn := FInspector.Strings.Names[ci];
        if (kn <> '') and (kn[1] = '[') and (FInspectorColapsados.IndexOf(kn) >= 0) then
        begin
          cj := ci + 1;
          while cj < FInspector.Strings.Count do
          begin
            kn := FInspector.Strings.Names[cj];
            if (kn <> '') and (kn[1] = '[') then Break;
            FInspector.Strings.Delete(cj);
          end;
          { marcar colapsado }
          FInspector.Strings.Values[FInspector.Strings.Names[ci]] := '[+]';
          kn := '';
        end;
        Inc(ci);
      end;
    end;
    { editores por tipo de propiedad (TButton y comunes) }
    if FInspector.Strings.IndexOfName('Color') >= 0 then
      SetEllipsis('Color');
    SetPick('Enabled', ['True','False']);
    SetPick('Visible', ['True','False']);
    SetPick('Checked', ['True','False']);
    SetPick('AutoPopup', ['True','False']);
    SetPick('AutoSize', ['True','False']);
    SetPick('WordWrap', ['True','False']);
    SetPick('ReadOnly', ['True','False']);
    SetPick('Transparent', ['True','False']);
    SetPick('Default', ['True','False']);
    SetPick('Cancel', ['True','False']);
    SetPick('TabStop', ['True','False']);
    SetPick('ParentFont', ['True','False']);
    SetPick('ParentShowHint', ['True','False']);
    SetPick('ShowHint', ['True','False']);
    SetPick('ShowAccelChar', ['True','False']);
    SetPick('ParentBiDiMode', ['True','False']);
    SetPick('AlignWithMargins', ['True','False']);
    SetPick('AutoSize', ['True','False']);
    SetPick('Alignment', ['taLeftJustify','taRightJustify','taCenter']);
    SetPick('Align', ['alNone','alTop','alBottom','alLeft','alRight','alClient','alCustom']);
    SetPick('DragKind', ['dkDrag','dkDock']);
    SetPick('DragMode', ['dmManual','dmAutomatic']);
    SetPick('HelpType', ['htContext','htKeyword']);
    SetPick('BiDiMode', ['bdLeftToRight','bdRightToLeft','bdRightToLeftNoAlign','bdRightToLeftReadingOnly']);
    if FInspector.Strings.IndexOfName('Cursor') >= 0 then
    begin
      SetPick('Cursor', ['crDefault','crArrow','crCross','crIBeam','crSize','crSizeNESW','crSizeNS','crSizeNWSE','crSizeWE','crHandPoint','crHourGlass','crDrag','crNo','crAppStart','crHelp','crMultiDrag']);
    end;
    if FInspector.Strings.IndexOfName('ModalResult') >= 0 then
      SetPick('ModalResult', ['mrNone','mrOk','mrCancel','mrAbort','mrRetry','mrIgnore','mrYes','mrNo','mrAll','mrNoToAll','mrYesToAll','mrClose']);
    if FInspector.Strings.IndexOfName('Font') >= 0 then
      SetEllipsis('Font');
    if FInspector.Strings.IndexOfName('Action') >= 0 then
      SetEllipsis('Action');
    if FInspector.Strings.IndexOfName('PopupMenu') >= 0 then
      SetEllipsis('PopupMenu');
    if FInspector.Strings.IndexOfName('BorderSpacing') >= 0 then
      SetEllipsis('BorderSpacing');
    if FInspector.Strings.IndexOfName('Constraints') >= 0 then
      SetEllipsis('Constraints');
    if FInspector.Strings.IndexOfName('Anchors') >= 0 then
      SetEllipsis('Anchors');
    { headers no editables }
    SetReadOnlyKey('[Accion]');
    SetReadOnlyKey('[Apariencia]');
    SetReadOnlyKey('[Comportamiento]');
    SetReadOnlyKey('[Diseno]');
    SetReadOnlyKey('[Ayuda]');
    SetReadOnlyKey('[Arrastrar y soltar]');
    SetReadOnlyKey('[Varios]');
    SetReadOnlyKey('[Metodos]');
    SetReadOnlyKey('Click');
    SetReadOnlyKey('Hide');
    SetReadOnlyKey('SetFocus');
    SetReadOnlyKey('Show');
    SetReadOnlyKey('BringToFront');
    SetReadOnlyKey('SendToBack');
    SetReadOnlyKey('Invalidate');
    SetReadOnlyKey('Repaint');

  finally
    FActualizandoInspector := False;
  end;

  { eventos por tipo }
  if FEventosLista <> nil then
  begin
    FEventosLista.Items.BeginUpdate;
    try
      FEventosLista.Items.Clear;
      if (FHoja <> nil) and (FHoja.SelComp >= 0) and (FHoja.SelComp < FHoja.CompCount) then
      begin
        t := FHoja.Comps[FHoja.SelComp].Tipo;
        if t = 'MainMenu' then
          FEventosLista.Items.Add('OnChange')
        else if t = 'PopupMenu' then
        begin
          FEventosLista.Items.Add('OnPopup');
          FEventosLista.Items.Add('OnClose');
          FEventosLista.Items.Add('OnChange');
        end
        else if t = 'Button' then
        begin
          FEventosLista.Items.Add('Action');
          FEventosLista.Items.Add('OnChangeBounds');
          FEventosLista.Items.Add('OnClick');
          FEventosLista.Items.Add('OnContextPopup');
          FEventosLista.Items.Add('OnDragDrop');
          FEventosLista.Items.Add('OnDragOver');
          FEventosLista.Items.Add('OnEndDrag');
          FEventosLista.Items.Add('OnEnter');
          FEventosLista.Items.Add('OnExit');
          FEventosLista.Items.Add('OnKeyDown');
          FEventosLista.Items.Add('OnKeyPress');
          FEventosLista.Items.Add('OnKeyUp');
          FEventosLista.Items.Add('OnMouseDown');
          FEventosLista.Items.Add('OnMouseEnter');
          FEventosLista.Items.Add('OnMouseLeave');
          FEventosLista.Items.Add('OnMouseMove');
          FEventosLista.Items.Add('OnMouseUp');
          FEventosLista.Items.Add('OnMouseWheel');
          FEventosLista.Items.Add('OnMouseWheelDown');
          FEventosLista.Items.Add('OnMouseWheelUp');
          FEventosLista.Items.Add('OnResize');
          FEventosLista.Items.Add('OnStartDrag');
          FEventosLista.Items.Add('OnUTF8KeyPress');
        end
        else if t = 'Label' then
        begin
          FEventosLista.Items.Add('OnClick');
          FEventosLista.Items.Add('OnDblClick');
          FEventosLista.Items.Add('OnMouseDown');
          FEventosLista.Items.Add('OnMouseMove');
          FEventosLista.Items.Add('OnMouseUp');
        end
        else if t = 'Edit' then
        begin
          FEventosLista.Items.Add('OnChange');
          FEventosLista.Items.Add('OnClick');
          FEventosLista.Items.Add('OnDblClick');
          FEventosLista.Items.Add('OnEnter');
          FEventosLista.Items.Add('OnExit');
          FEventosLista.Items.Add('OnKeyDown');
          FEventosLista.Items.Add('OnKeyPress');
          FEventosLista.Items.Add('OnKeyUp');
        end
        else
        begin
          FEventosLista.Items.Add('OnClick');
          FEventosLista.Items.Add('OnChange');
          FEventosLista.Items.Add('OnCreate');
        end;
      end
      else
        FEventosLista.Items.Add('(sin seleccion)');
    finally
      FEventosLista.Items.EndUpdate;
    end;
  end;
end;

procedure TFormPrincipal.DoInspectorButton(Sender: TObject; ACol, ARow: Integer);
var
  key: string;
  dlg: TColorDialog;
  fd: TFontDialog;
  n: Integer;
  c: TDesComp;
  obj: TObject;
  P: PPropInfo;
begin
  if (FInspector = nil) or (ARow < 0) or (ARow >= FInspector.RowCount) then Exit;
  key := FInspector.Keys[ARow];
  if key = '' then Exit;

  { caso Button con RTTI }
  if (FHoja <> nil) and (FHoja.SelComp >= 0) and (FHoja.SelComp < FHoja.CompCount) then
  begin
    c := FHoja.Comps[FHoja.SelComp];
    obj := c.Control;
    if (c.Tipo = 'Button') and (obj <> nil) then
    begin
      P := GetPropInfo(obj, key);
      if P <> nil then
      begin
        if P^.PropType^.Name = 'TColor' then
        begin
          dlg := TColorDialog.Create(Self);
          try
            dlg.Color := TColor(GetOrdProp(obj, P));
            if dlg.Execute then
            begin
              SetOrdProp(obj, P, Integer(dlg.Color));
              RefrescarInspectorLateral;
            end;
          finally
            dlg.Free;
          end;
          Exit;
        end
        else if (P^.PropType^.Kind = tkClass) and (GetObjectProp(obj, P) is TFont) then
        begin
          fd := TFontDialog.Create(Self);
          try
            fd.Font.Assign(TFont(GetObjectProp(obj, P)));
            if fd.Execute then
            begin
              TFont(GetObjectProp(obj, P)).Assign(fd.Font);
              RefrescarInspectorLateral;
            end;
          finally
            fd.Free;
          end;
          Exit;
        end;
      end;
    end;
  end;

  { fallback generico }
  if key = 'Color' then
  begin
    dlg := TColorDialog.Create(Self);
    try
      if TryStrToInt(FInspector.Values['Color'], n) then dlg.Color := TColor(n);
      if dlg.Execute then
      begin
        FInspector.Values['Color'] := IntToStr(Integer(dlg.Color));
        DoInspectorEdit(Sender);
      end;
    finally
      dlg.Free;
    end;
  end;
end;

procedure TFormPrincipal.DoInspectorDblClick(Sender: TObject);
var
  key: string;
  row: Integer;
begin
  if (FInspector = nil) or (FInspectorColapsados = nil) then Exit;
  row := FInspector.Row;
  if (row < 0) or (row >= FInspector.RowCount) then Exit;
  key := FInspector.Keys[row];
  if (key = '') or (key[1] <> '[') then Exit;
  if FInspectorColapsados.IndexOf(key) >= 0 then
    FInspectorColapsados.Delete(FInspectorColapsados.IndexOf(key))
  else
    FInspectorColapsados.Add(key);
  RefrescarInspectorLateral;
end;

procedure TFormPrincipal.DoEventoDblClick(Sender: TObject);
var
  evName, compName, handlerName, procDecl, procImpl, unitName, s: string;
  d: TDocumento;
  ed: TSynEdit;
  i, insertLine: Integer;
  found: Boolean;
begin
  if (FEventosLista = nil) or (FEventosLista.ItemIndex < 0) then Exit;
  if (FHoja = nil) or (FHoja.SelComp < 0) or (FHoja.SelComp >= FHoja.CompCount) then Exit;
  evName := Trim(FEventosLista.Items[FEventosLista.ItemIndex]);
  if (evName = '') or (Pos('(', evName) > 0) or (Pos('[', evName) > 0) then Exit;
  compName := FHoja.Comps[FHoja.SelComp].Nombre;
  if compName = '' then compName := FHoja.Comps[FHoja.SelComp].Tipo + '1';
  if Pos('On', evName) = 1 then
    handlerName := compName + Copy(evName, 3, MaxInt)
  else
    handlerName := compName + evName;

  d := DocumentoActual;
  if d = nil then Exit;
  ed := d.Editor;
  if ed = nil then Exit;

  unitName := ChangeFileExt(ExtractFileName(d.Nombre), '');
  if unitName = '' then unitName := 'Unit1';
  { detectar nombre de clase form }
  s := 'TForm1';
  for i := 0 to ed.Lines.Count - 1 do
    if Pos('= class(TForm)', ed.Lines[i]) > 0 then
    begin
      s := Trim(Copy(ed.Lines[i], 1, Pos('=', ed.Lines[i]) - 1));
      Break;
    end;
  procDecl := '    procedure ' + handlerName + '(Sender: TObject);';
  procImpl := 'procedure ' + s + '.' + handlerName + '(Sender: TObject);' + LineEnding +
              'begin' + LineEnding +
              '' + LineEnding +
              'end;' + LineEnding;

  { buscar si ya existe }
  found := False;
  for i := 0 to ed.Lines.Count - 1 do
  begin
    if Pos(LowerCase('procedure ' + s + '.' + handlerName + '('), LowerCase(ed.Lines[i])) > 0 then
    begin
      found := True;
      ed.CaretY := i + 2;
      ed.CaretX := 1;
      Break;
    end;
  end;

  if not found then
  begin
    { insertar declaracion en type (antes de private/public/end del form) simple: antes de "  private" o "  public" o "end;" }
    insertLine := -1;
    for i := 0 to ed.Lines.Count - 1 do
      if Trim(LowerCase(ed.Lines[i])) = 'private' then begin insertLine := i; Break; end;
    if insertLine < 0 then
      for i := 0 to ed.Lines.Count - 1 do
        if Trim(LowerCase(ed.Lines[i])) = 'public' then begin insertLine := i; Break; end;
    if insertLine >= 0 then
      ed.Lines.Insert(insertLine, procDecl);

    { insertar implementacion antes de "end." }
    insertLine := -1;
    for i := ed.Lines.Count - 1 downto 0 do
      if Trim(LowerCase(ed.Lines[i])) = 'end.' then begin insertLine := i; Break; end;
    if insertLine >= 0 then
    begin
      ed.Lines.Insert(insertLine, procImpl);
      ed.CaretY := insertLine + 3;
      ed.CaretX := 3;
    end
    else
    begin
      ed.Lines.Add('');
      ed.Lines.Add(procImpl);
      ed.CaretY := ed.Lines.Count - 1;
      ed.CaretX := 3;
    end;
    d.Modificado := True;
  end;

  MostrarDocumento(0);
  ed.SetFocus;
end;

procedure TFormPrincipal.DoInspectorValidate(Sender: TObject; ACol, ARow: Longint;
  const KeyName, KeyValue: string);
var
  c: TDesComp;
  obj: TObject;
  P: PPropInfo;
  n: Integer;
begin
  if FActualizandoInspector or (FHoja = nil) or (FInspector = nil) then Exit;
  if FHoja.SelComp < 0 then Exit;
  c := FHoja.Comps[FHoja.SelComp];
  obj := c.Control;
  if (c.Tipo = 'Button') and (obj <> nil) then
  begin
    if (KeyName = '') or (KeyName[1] = '[') or (KeyName = 'Tipo') then Exit;
    P := GetPropInfo(obj, KeyName);
    if P = nil then Exit;
    try
      case P^.PropType^.Kind of
        tkInteger, tkInt64, tkQWord:
          begin
            if P^.PropType^.Name = 'TColor' then
              SetOrdProp(obj, P, Integer(StringToColor(KeyValue)))
            else if P^.PropType^.Name = 'TCursor' then
              SetOrdProp(obj, P, Integer(StringToCursor(KeyValue)))
            else if TryStrToInt(KeyValue, n) then
              SetOrdProp(obj, P, n);
          end;
        tkEnumeration:
          SetEnumProp(obj, P, KeyValue);
        tkSet:
          SetSetProp(obj, P, KeyValue);
        tkFloat:
          SetFloatProp(obj, P, StrToFloatDef(KeyValue, 0));
        tkSString, tkLString, tkAString, tkUString, tkWString:
          SetStrProp(obj, P, KeyValue);
      end;
    except
    end;
    c.Nombre := TButton(obj).Name;
    c.Caption := TButton(obj).Caption;
    c.R := Rect(TButton(obj).Left, TButton(obj).Top, TButton(obj).Left + TButton(obj).Width, TButton(obj).Top + TButton(obj).Height);
    c.Enabled := TButton(obj).Enabled;
    c.Visible := TButton(obj).Visible;
    c.Hint := TButton(obj).Hint;
    c.TabOrder := TButton(obj).TabOrder;
    c.Color := TButton(obj).Color;
    c.DefaultC := TButton(obj).Default;
    c.CancelC := TButton(obj).Cancel;
    c.ModalResult := Integer(TButton(obj).ModalResult);
    FHoja.Comps[FHoja.SelComp] := c;
    FHoja.Invalidate;
  end;
end;

procedure TFormPrincipal.DoInspectorEdit(Sender: TObject);
var
  c: TDesComp;
  v, key: string;
  n: Integer;
  row: Integer;
  P: PPropInfo;
  obj: TObject;
  function Has(const K: string): Boolean; begin Result := FInspector.Strings.IndexOfName(K) >= 0; end;
  function SVal(const K: string): string; begin Result := FInspector.Values[K]; end;
begin
  if FActualizandoInspector or (FHoja = nil) or (FInspector = nil) then Exit;

  if FHoja.SelComp < 0 then
  begin
    if Has('Caption') then begin v := SVal('Caption'); if v <> '' then begin FHoja.Titulo := v; if FPropEdt[1] <> nil then FPropEdt[1].Text := v; end; end;
    if Has('Left') and TryStrToInt(SVal('Left'), n) then FColocRect.Left := n;
    if Has('Top') and TryStrToInt(SVal('Top'), n) then FColocRect.Top := n;
    if Has('Width') and TryStrToInt(SVal('Width'), n) then FColocRect.Right := FColocRect.Left + n;
    if Has('Height') and TryStrToInt(SVal('Height'), n) then FColocRect.Bottom := FColocRect.Top + n;
    FHoja.FormRect := FColocRect;
    FHoja.Invalidate;
    Exit;
  end;

  c := FHoja.Comps[FHoja.SelComp];
  obj := c.Control;

  { Button: aplicar por RTTI al objeto real }
  if (c.Tipo = 'Button') and (obj <> nil) then
  begin
    row := FInspector.Row;
    if (row >= 0) and (row < FInspector.RowCount) then
    begin
      key := FInspector.Keys[row];
      v := FInspector.Cells[1, row];
      if (key <> '') and (key[1] <> '[') and (key <> 'Tipo') then
      begin
        P := GetPropInfo(obj, key);
        if P <> nil then
        begin
          try
            case P^.PropType^.Kind of
              tkInteger, tkInt64, tkQWord:
                begin
                  if P^.PropType^.Name = 'TColor' then
                    SetOrdProp(obj, P, Integer(StringToColor(v)))
                  else if P^.PropType^.Name = 'TCursor' then
                    SetOrdProp(obj, P, Integer(StringToCursor(v)))
                  else if TryStrToInt(v, n) then
                    SetOrdProp(obj, P, n);
                end;
              tkEnumeration:
                SetEnumProp(obj, P, v);
              tkSet:
                SetSetProp(obj, P, v);
              tkFloat:
                SetFloatProp(obj, P, StrToFloatDef(v, 0));
              tkSString, tkLString, tkAString, tkUString, tkWString:
                SetStrProp(obj, P, v);
            end;
          except
          end;
        end;
      end;
    end;
    { sincronizar record desde control real }
    c.Nombre := TButton(obj).Name;
    c.Caption := TButton(obj).Caption;
    c.R := Rect(TButton(obj).Left, TButton(obj).Top, TButton(obj).Left + TButton(obj).Width, TButton(obj).Top + TButton(obj).Height);
    c.Enabled := TButton(obj).Enabled;
    c.Visible := TButton(obj).Visible;
    c.Hint := TButton(obj).Hint;
    c.TabOrder := TButton(obj).TabOrder;
    c.Color := TButton(obj).Color;
    c.DefaultC := TButton(obj).Default;
    c.CancelC := TButton(obj).Cancel;
    c.ModalResult := Integer(TButton(obj).ModalResult);
    FHoja.Comps[FHoja.SelComp] := c;
    FHoja.Invalidate;
    ActualizarNavegacion;
    RefrescarInspectorLateral;
    Exit;
  end;

  { resto de componentes (modo anterior) }
  if Has('Name') then c.Nombre := SVal('Name');
  if Has('Caption') then c.Caption := SVal('Caption');
  if Has('Text') then c.Texto := SVal('Text');
  if Has('Items') then c.Items := SVal('Items');
  if Has('Hint') then c.Hint := SVal('Hint');
  if Has('Checked') then c.Marcado := LowerCase(Trim(SVal('Checked'))) = 'true';
  if Has('Enabled') then c.Enabled := LowerCase(Trim(SVal('Enabled'))) <> 'false';
  if Has('AutoPopup') then c.Enabled := LowerCase(Trim(SVal('AutoPopup'))) <> 'false';
  if Has('Visible') then c.Visible := LowerCase(Trim(SVal('Visible'))) <> 'false';
  if Has('AutoSize') then c.AutoSizeC := LowerCase(Trim(SVal('AutoSize'))) = 'true';
  if Has('WordWrap') then c.WordWrapC := LowerCase(Trim(SVal('WordWrap'))) = 'true';
  if Has('ReadOnly') then c.ReadOnlyC := LowerCase(Trim(SVal('ReadOnly'))) = 'true';
  if Has('Transparent') then c.TransparentC := LowerCase(Trim(SVal('Transparent'))) = 'true';
  if Has('Default') then c.DefaultC := LowerCase(Trim(SVal('Default'))) = 'true';
  if Has('Cancel') then c.CancelC := LowerCase(Trim(SVal('Cancel'))) = 'true';
  if Has('Alignment') then c.Alignment := SVal('Alignment');
  if Has('TextHint') then c.TextHint := SVal('TextHint');
  if Has('Action') then c.ActionName := SVal('Action');
  if Has('MaxLength') and TryStrToInt(SVal('MaxLength'), n) then c.MaxLength := n;
  if Has('ModalResult') and TryStrToInt(SVal('ModalResult'), n) then c.ModalResult := n;
  if Has('Left') and TryStrToInt(SVal('Left'), n) then c.R.Left := n;
  if Has('Top') and TryStrToInt(SVal('Top'), n) then c.R.Top := n;
  if Has('Width') and TryStrToInt(SVal('Width'), n) then c.R.Right := c.R.Left + n;
  if Has('Height') and TryStrToInt(SVal('Height'), n) then c.R.Bottom := c.R.Top + n;
  if Has('TabOrder') and TryStrToInt(SVal('TabOrder'), n) then c.TabOrder := n;
  if Has('Color') and TryStrToInt(SVal('Color'), n) then c.Color := TColor(n);
  FHoja.Comps[FHoja.SelComp] := c;
  if c.Control <> nil then
  begin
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
    end;
    c.Control.Enabled := False;
  end;
  FHoja.Invalidate;
  ActualizarNavegacion;
  RefrescarInspectorLateral;
end;

procedure TFormPrincipal.DoEditarItems(Sender: TObject);
var
  f: TForm;
  memo: TMemo;
  bOk, bCancel: TBotonTema;
  c: TDesComp;
  i: Integer;
  s: string;
  sl: TStringList;
begin
  if (FHoja = nil) or (FHoja.SelComp < 0) then Exit;
  c := FHoja.Comps[FHoja.SelComp];
  f := TForm.CreateNew(Self);
  sl := TStringList.Create;
  try
    f.Caption := 'Editar items - ' + c.Nombre;
    f.BorderStyle := bsDialog;
    f.SetBounds(0, 0, 420, 360);
    f.Position := poOwnerFormCenter;
    f.Color := TemaActual.Panel;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;

    memo := TMemo.Create(f);
    memo.Parent := f;
    memo.SetBounds(12, 12, 384, 260);
    memo.Font.Name := 'Consolas';
    memo.Font.Size := 9;
    memo.ScrollBars := ssVertical;
    memo.Color := TemaActual.PanelAlt;
    memo.Font.Color := TemaActual.Texto;

    s := c.Items;
    if Pos('|', s) > 0 then
    begin
      sl.Delimiter := '|';
      sl.StrictDelimiter := True;
      sl.DelimitedText := s;
      memo.Lines.Assign(sl);
    end
    else
      memo.Lines.Text := s;

    bOk := TBotonTema.Create(f); bOk.Parent := f; bOk.Caption := 'Aceptar'; bOk.SetBounds(206, 286, 90, 30); bOk.OnClick := DoModalOk; bOk.Destacado := True; bOk.Tag := 1;
    bCancel := TBotonTema.Create(f); bCancel.Parent := f; bCancel.Caption := 'Cancelar'; bCancel.SetBounds(306, 286, 90, 30); bCancel.OnClick := DoModalOk; bCancel.Tag := 2;
    if f.ShowModal = mrOk then
    begin
      sl.Clear;
      for i := 0 to memo.Lines.Count - 1 do
        sl.Add(memo.Lines[i]);
      c.Items := StringReplace(memo.Lines.Text, sLineBreak, '|', [rfReplaceAll]);
      while (Length(c.Items) > 0) and (c.Items[Length(c.Items)] = '|') do
        Delete(c.Items, Length(c.Items), 1);
      FHoja.Comps[FHoja.SelComp] := c;
      if FPropEdtTexto <> nil then FPropEdtTexto.Text := c.Items;
      FHoja.Invalidate;
    end;
  finally
    sl.Free;
    f.Free;
  end;
end;

procedure TFormPrincipal.DoTodoAgregar(Sender: TObject);
var
  s: string;
  idx: Integer;
begin
  if (FTodoList = nil) or (FTodoEdit = nil) then Exit;
  s := Trim(FTodoEdit.Text);
  if s = '' then Exit;
  idx := FTodoList.Items.Add(s);
  FTodoList.Checked[idx] := False;
  FTodoEdit.Clear;
  FTodoEdit.SetFocus;
end;

procedure TFormPrincipal.DoTodoQuitar(Sender: TObject);
begin
  if (FTodoList = nil) then Exit;
  if FTodoList.ItemIndex >= 0 then
    FTodoList.Items.Delete(FTodoList.ItemIndex);
end;

procedure TFormPrincipal.DoTodoKeyPress(Sender: TObject; var Key: char);
begin
  if Key = #13 then
  begin
    Key := #0;
    DoTodoAgregar(nil);
  end;
end;

procedure TFormPrincipal.DoPropChange(Sender: TObject);
var c: TDesComp;
begin
  if FHoja = nil then Exit;
  if FHoja.SelComp >= 0 then
  begin
    c := FHoja.Comps[FHoja.SelComp];
    if Sender = FPropEdt[0] then c.Nombre := FPropEdt[0].Text;
    if Sender = FPropEdt[1] then c.Caption := FPropEdt[1].Text;
    if (FPropEdtTexto <> nil) and (Sender = FPropEdtTexto) then
    begin
      if (c.Tipo = 'ListBox') or (c.Tipo = 'ComboBox') then c.Items := FPropEdtTexto.Text
      else c.Texto := FPropEdtTexto.Text;
    end;
    if (FPropChkMarcado <> nil) and (Sender = FPropChkMarcado) then c.Marcado := FPropChkMarcado.Checked;
    if (Sender = FPropSpin[2]) or (Sender = FPropSpin[3]) or (Sender = FPropSpin[4]) or (Sender = FPropSpin[5]) then
      c.R := Rect(FPropSpin[2].Value, FPropSpin[3].Value,
        FPropSpin[2].Value + FPropSpin[4].Value,
        FPropSpin[3].Value + FPropSpin[5].Value);
    FHoja.Comps[FHoja.SelComp] := c;
    FHoja.Invalidate;
  end
  else
  begin
    if (Sender = FPropEdt[1]) and (FPropEdt[1] <> nil) then
    begin
      FHoja.Titulo := FPropEdt[1].Text;
      FHoja.Invalidate;
    end;
    if (Sender = FPropSpin[2]) or (Sender = FPropSpin[3]) or (Sender = FPropSpin[4]) or (Sender = FPropSpin[5]) then
    begin
      FColocRect.Left := FPropSpin[2].Value;
      FColocRect.Top := FPropSpin[3].Value;
      FColocRect.Right := FColocRect.Left + FPropSpin[4].Value;
      FColocRect.Bottom := FColocRect.Top + FPropSpin[5].Value;
      FHoja.FormRect := FColocRect;
      if FColocSpin[0] <> nil then
      begin
        FColocSpin[0].Value := FColocRect.Left; FColocSpin[1].Value := FColocRect.Top;
        FColocSpin[2].Value := FColocRect.Right - FColocRect.Left; FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
      end;
      FHoja.Invalidate;
      if FPanelColoc <> nil then FPanelColoc.Invalidate;
    end;
  end;
  RefrescarInspectorLateral;
end;

procedure TFormPrincipal.DoCentradoChange(Sender: TObject);
begin
  if (Sender = FChkFormCentrado) and (FHoja <> nil) then
  begin
    FHoja.Centrado := FChkFormCentrado.Checked;
    FHoja.Invalidate;
  end;
  if (Sender = FChkColocCentrado) then
  begin
    FColocCentrado := FChkColocCentrado.Checked;
    if FPanelColoc <> nil then FPanelColoc.Invalidate;
  end;
end;

procedure TFormPrincipal.DoZoomChange(Sender: TObject);
begin
  if (FZoomSpin = nil) or (FHoja = nil) then Exit;
  FHoja.Zoom := FZoomSpin.Value / 100;
  FHoja.Invalidate;
end;

procedure TFormPrincipal.ColocPaint(Sender: TObject);
const
  DW = 1280; DH = 720;
var
  c: TCanvas;
  r, dr, fr: TRect;
  availW, availH, topY, ox, oy: Integer;
  scale: Double;
  i, hx, hy: Integer;

  function ToPanelX(v: Integer): Integer; begin Result := dr.Left + Round(v * scale); end;
  function ToPanelY(v: Integer): Integer; begin Result := dr.Top + Round(v * scale); end;
  function ToPanelRect(const vr: TRect): TRect;
  begin
    Result := Rect(ToPanelX(vr.Left), ToPanelY(vr.Top), ToPanelX(vr.Right), ToPanelY(vr.Bottom));
  end;
  procedure DrawHandle(ax, ay: Integer);
  begin
    c.Brush.Color := clWhite; c.Pen.Color := TemaActual.Acento;
    c.Rectangle(ax-3, ay-3, ax+4, ay+4);
  end;
begin
  if not (Sender is TPanel) then Exit;
  c := TPanel(Sender).Canvas;
  r := TPanel(Sender).ClientRect;
  c.Brush.Color := TemaActual.Fondo;
  c.FillRect(r);

  topY := 34;
  availW := r.Right - r.Left - 20;
  availH := r.Bottom - topY - 10;
  if (availW < 40) or (availH < 30) then Exit;
  scale := availW / DW;
  if DH * scale > availH then scale := availH / DH;
  if FColocCentrado then
  begin
    ox := (r.Right - r.Left - Round(DW * scale)) div 2;
    oy := topY + (availH - Round(DH * scale)) div 2;
  end
  else begin ox := 10; oy := topY; end;
  dr := Rect(ox, oy, ox + Round(DW * scale), oy + Round(DH * scale));

  { escritorio }
  c.Brush.Color := TemaActual.PanelAlt;
  c.Pen.Color := TemaActual.Borde;
  c.Rectangle(dr);
  c.Brush.Style := bsClear;
  c.Font.Color := TemaActual.TextoSuave;
  c.TextOut(dr.Left + 6, dr.Top + 4, 'Escritorio ' + IntToStr(DW) + 'x' + IntToStr(DH));

  { form }
  fr := ToPanelRect(FColocRect);
  c.Brush.Style := bsSolid;
  c.Brush.Color := TemaActual.Panel;
  c.Pen.Color := TemaActual.Acento;
  c.Rectangle(fr);
  c.Brush.Color := TemaActual.Acento;
  if fr.Bottom < fr.Top + 18 then
    c.FillRect(Rect(fr.Left, fr.Top, fr.Right, fr.Bottom))
  else
    c.FillRect(Rect(fr.Left, fr.Top, fr.Right, fr.Top + 18));
  c.Brush.Style := bsClear;
  c.Font.Color := clWhite;
  if (FPropEdt[1] <> nil) then
    c.TextOut(fr.Left + 4, fr.Top + 2, FPropEdt[1].Text)
  else
    c.TextOut(fr.Left + 4, fr.Top + 2, 'Formulario1');
  c.Font.Color := TemaActual.TextoSuave;
  if fr.Bottom - 14 > fr.Top + 20 then
    c.TextOut(fr.Left + 4, fr.Bottom - 14, IntToStr(FColocRect.Right-FColocRect.Left) + 'x' + IntToStr(FColocRect.Bottom-FColocRect.Top))
  else
    c.TextOut(fr.Left + 4, fr.Top + 20, IntToStr(FColocRect.Right-FColocRect.Left) + 'x' + IntToStr(FColocRect.Bottom-FColocRect.Top));

  { tiradores }
  for i := 0 to 7 do
  begin
    case i of
      0: begin hx := fr.Left;  hy := fr.Top; end;
      1: begin hx := (fr.Left+fr.Right) div 2; hy := fr.Top; end;
      2: begin hx := fr.Right; hy := fr.Top; end;
      3: begin hx := fr.Right; hy := (fr.Top+fr.Bottom) div 2; end;
      4: begin hx := fr.Right; hy := fr.Bottom; end;
      5: begin hx := (fr.Left+fr.Right) div 2; hy := fr.Bottom; end;
      6: begin hx := fr.Left;  hy := fr.Bottom; end;
    else begin hx := fr.Left;  hy := (fr.Top+fr.Bottom) div 2; end;
    end;
    DrawHandle(hx, hy);
  end;
end;

procedure TFormPrincipal.ColocMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
const
  DW = 1280; DH = 720;
var
  r, dr, fr: TRect;
  availW, availH, topY, i, hx, hy, ox, oy: Integer;
  scale: Double;
  function ToPanelX(v: Integer): Integer; begin Result := dr.Left + Round(v * scale); end;
  function ToPanelY(v: Integer): Integer; begin Result := dr.Top + Round(v * scale); end;
begin
  if Button <> mbLeft then Exit;
  r := TPanel(Sender).ClientRect;
  topY := 34;
  availW := r.Right - r.Left - 20; availH := r.Bottom - topY - 10;
  if (availW < 40) or (availH < 30) then Exit;
  scale := availW / DW; if DH * scale > availH then scale := availH / DH;
  if FColocCentrado then
  begin
    ox := (r.Right - r.Left - Round(DW * scale)) div 2;
    oy := topY + (availH - Round(DH * scale)) div 2;
  end
  else begin ox := 10; oy := topY; end;
  dr := Rect(ox, oy, ox + Round(DW * scale), oy + Round(DH * scale));
  fr := Rect(ToPanelX(FColocRect.Left), ToPanelY(FColocRect.Top), ToPanelX(FColocRect.Right), ToPanelY(FColocRect.Bottom));

  FColocResize := 0; FColocDrag := False;
  for i := 0 to 7 do
  begin
    case i of
      0: begin hx := fr.Left;  hy := fr.Top; end;
      1: begin hx := (fr.Left+fr.Right) div 2; hy := fr.Top; end;
      2: begin hx := fr.Right; hy := fr.Top; end;
      3: begin hx := fr.Right; hy := (fr.Top+fr.Bottom) div 2; end;
      4: begin hx := fr.Right; hy := fr.Bottom; end;
      5: begin hx := (fr.Left+fr.Right) div 2; hy := fr.Bottom; end;
      6: begin hx := fr.Left;  hy := fr.Bottom; end;
    else begin hx := fr.Left;  hy := (fr.Top+fr.Bottom) div 2; end;
    end;
    if (Abs(X-hx) <= 5) and (Abs(Y-hy) <= 5) then
    begin
      FColocResize := i + 1;
      FColocDragOff := Point(X, Y);
      Exit;
    end;
  end;
  if PtInRect(fr, Point(X, Y)) then
  begin
    FColocDrag := True;
    FColocDragOff := Point(X - fr.Left, Y - fr.Top);
  end;
end;

procedure TFormPrincipal.ColocMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
const
  DW = 1280; DH = 720;
var
  r, dr, fr, nr: TRect;
  availW, availH, topY, dx, dy, ox, oy, i, hx, hy: Integer;
  scale: Double;
  function ToPanelX(v: Integer): Integer; begin Result := dr.Left + Round(v * scale); end;
  function ToPanelY(v: Integer): Integer; begin Result := dr.Top + Round(v * scale); end;
  function ToVirtX(v: Integer): Integer; begin Result := Round((v - dr.Left) / scale); end;
  function ToVirtY(v: Integer): Integer; begin Result := Round((v - dr.Top) / scale); end;
  function CursorDeHandle: TCursor;
  var j: Integer;
  begin
    Result := crDefault;
    for j := 0 to 7 do
    begin
      case j of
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
        case j of 0,4: Result:=crSizeNWSE; 1,5: Result:=crSizeNS; 2,6: Result:=crSizeNESW; else Result:=crSizeWE; end;
        Exit;
      end;
    end;
    if PtInRect(fr, Point(X,Y)) then Result := crSizeAll;
  end;
begin
  r := TPanel(Sender).ClientRect;
  topY := 34;
  availW := r.Right - r.Left - 20; availH := r.Bottom - topY - 10;
  if (availW < 40) or (availH < 30) then begin if Sender is TControl then TControl(Sender).Cursor := crDefault; Exit; end;
  scale := availW / DW; if DH * scale > availH then scale := availH / DH;
  if FColocCentrado then
  begin
    ox := (r.Right - r.Left - Round(DW * scale)) div 2;
    oy := topY + (availH - Round(DH * scale)) div 2;
  end
  else begin ox := 10; oy := topY; end;
  dr := Rect(ox, oy, ox + Round(DW * scale), oy + Round(DH * scale));
  fr := Rect(ToPanelX(FColocRect.Left), ToPanelY(FColocRect.Top), ToPanelX(FColocRect.Right), ToPanelY(FColocRect.Bottom));

  if (not FColocDrag) and (FColocResize = 0) then
  begin
    if Sender is TControl then TControl(Sender).Cursor := CursorDeHandle;
    Exit;
  end;

  nr := FColocRect;
  if FColocDrag then
  begin
    dx := ToVirtX(X - FColocDragOff.X) - nr.Left;
    dy := ToVirtY(Y - FColocDragOff.Y) - nr.Top;
    Types.OffsetRect(nr, dx, dy);
  end
  else
  begin
    dx := ToVirtX(X); dy := ToVirtY(Y);
    case FColocResize of
      1: begin nr.Left := dx; nr.Top := dy; end;
      2: nr.Top := dy;
      3: begin nr.Right := dx; nr.Top := dy; end;
      4: nr.Right := dx;
      5: begin nr.Right := dx; nr.Bottom := dy; end;
      6: nr.Bottom := dy;
      7: begin nr.Left := dx; nr.Bottom := dy; end;
      8: nr.Left := dx;
    end;
    if nr.Right - nr.Left < 40 then nr.Right := nr.Left + 40;
    if nr.Bottom - nr.Top < 30 then nr.Bottom := nr.Top + 30;
  end;

  if FColocDrag then
  begin
    if nr.Left < 0 then Types.OffsetRect(nr, -nr.Left, 0);
    if nr.Top < 0 then Types.OffsetRect(nr, 0, -nr.Top);
    if nr.Right > DW then Types.OffsetRect(nr, DW - nr.Right, 0);
    if nr.Bottom > DH then Types.OffsetRect(nr, 0, DH - nr.Bottom);
  end
  else
  begin
    if nr.Left < 0 then nr.Left := 0;
    if nr.Top < 0 then nr.Top := 0;
    if nr.Right > DW then nr.Right := DW;
    if nr.Bottom > DH then nr.Bottom := DH;
    if nr.Right - nr.Left < 40 then
    begin
      if FColocResize in [1,7,8] then nr.Left := nr.Right - 40 else nr.Right := nr.Left + 40;
    end;
    if nr.Bottom - nr.Top < 30 then
    begin
      if FColocResize in [1,2,3] then nr.Top := nr.Bottom - 30 else nr.Bottom := nr.Top + 30;
    end;
  end;
  FColocRect := nr;

  if FColocSpin[0] <> nil then
  begin
    FColocSpin[0].Value := FColocRect.Left;
    FColocSpin[1].Value := FColocRect.Top;
    FColocSpin[2].Value := FColocRect.Right - FColocRect.Left;
    FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FPropSpin[2] <> nil then
  begin
    FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
    FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FHoja <> nil then begin FHoja.FormRect := FColocRect; FHoja.Invalidate; end;
  if Sender is TControl then TControl(Sender).Invalidate;
end;

procedure TFormPrincipal.ColocMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FColocDrag := False;
  FColocResize := 0;
  if FColocSpin[0] <> nil then
  begin
    FColocSpin[0].Value := FColocRect.Left;
    FColocSpin[1].Value := FColocRect.Top;
    FColocSpin[2].Value := FColocRect.Right - FColocRect.Left;
    FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FPropSpin[2] <> nil then
  begin
    FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
    FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FHoja <> nil then begin FHoja.FormRect := FColocRect; FHoja.Invalidate; end;
  if Sender is TControl then TControl(Sender).Invalidate;
end;

function SesionRuta(const Dir, Nombre: string): string;
var
  s: string;
  i: Integer;
begin
  s := Nombre;
  for i := 1 to Length(s) do
    if not (s[i] in ['a'..'z','A'..'Z','0'..'9','_','-',' ']) then s[i] := '_';
  Result := IncludeTrailingPathDelimiter(Dir) + 'sesion_' + s + '.ini';
end;

procedure TFormPrincipal.CargarListaSesiones;
var
  sr: TSearchRec;
  dir, n: string;
begin
  if FDesSesion = nil then Exit;
  FDesSesion.Items.Clear;
  FDesSesion.Items.Add('(sesion actual)');
  FDesSesion.Items.Add('(Normal por defecto)');
  dir := IncludeTrailingPathDelimiter(DirDatos);
  if FindFirst(dir + 'sesion_*.ini', faAnyFile, sr) = 0 then
  begin
    repeat
      n := ChangeFileExt(sr.Name, '');
      Delete(n, 1, Length('sesion_'));
      FDesSesion.Items.Add(n);
    until FindNext(sr) <> 0;
    FindClose(sr);
  end;
  FDesSesion.ItemIndex := 0;
end;

procedure TFormPrincipal.GuardarSesionComo;
var
  nombre, ruta: string;
  ini: TIniFile;
begin
  nombre := '';
  if not InputQuery('Guardar sesion', 'Nombre de la sesion:', nombre) then Exit;
  nombre := Trim(nombre);
  if nombre = '' then Exit;
  ruta := SesionRuta(DirDatos, nombre);
  ini := TIniFile.Create(ruta);
  try
    ini.WriteInteger('Ventana', 'Tema', FTemaIdx);
    ini.WriteInteger('Ventana', 'Modo', FModo);
    ini.WriteInteger('Zonas', 'AnchoIzq1', FZonaIzq1Sup.Tamano);
    ini.WriteInteger('Zonas', 'AnchoIzq2', FZonaIzq2Sup.Tamano);
    ini.WriteInteger('Zonas', 'AnchoDer1', FZonaDer1Sup.Tamano);
    ini.WriteInteger('Zonas', 'AnchoDer2', FZonaDer2Sup.Tamano);
    ini.WriteInteger('Zonas', 'AltoAbajo', FZonaAbajoIzq.Tamano);
    ini.WriteInteger('Zonas', 'AbW1', FAbW1);
    ini.WriteInteger('Zonas', 'AbW2', FAbW2);
    ini.WriteInteger('Zonas', 'SplitIzq1', FSplitIzq1);
    ini.WriteInteger('Zonas', 'SplitIzq2', FSplitIzq2);
    ini.WriteInteger('Zonas', 'SplitDer1', FSplitDer1);
    ini.WriteInteger('Zonas', 'SplitDer2', FSplitDer2);
    ini.WriteInteger('Form', 'ColocX', FColocRect.Left);
    ini.WriteInteger('Form', 'ColocY', FColocRect.Top);
    ini.WriteInteger('Form', 'ColocW', FColocRect.Right - FColocRect.Left);
    ini.WriteInteger('Form', 'ColocH', FColocRect.Bottom - FColocRect.Top);
    ini.WriteInteger('Proyecto', 'ModoBuild', FModoBuild);
    ini.WriteString('Proyecto', 'Dir', FDirProyecto);
    ini.WriteString('Proyecto', 'Exe', FExeSalida);
    ini.WriteString('Entorno', 'FPC', FFpcRuta);
    ini.WriteString('Entorno', 'GDB', FGdbRuta);
  finally
    ini.Free;
  end;
  CargarListaSesiones;
  FDesSesion.ItemIndex := FDesSesion.Items.IndexOf(nombre);
  if FDesSesion.ItemIndex < 0 then FDesSesion.ItemIndex := 0;
end;

procedure TFormPrincipal.CargarSesionNombre(const Nombre: string);
var
  ruta: string;
  ini: TIniFile;
begin
  if (Nombre = '') or (Nombre = '(sesion actual)') then Exit;
  if Nombre = '(Normal por defecto)' then
  begin
    FZonaIzq1Sup.Configurar('PANEL I', 'Panel izquierdo 1', ['Proyecto', 'Explorador']);
    FZonaIzq1Inf.Configurar('PANEL I INF', 'Seccion inferior', []);
    FZonaIzq2Sup.Configurar('PANEL I2', 'Panel izquierdo 2', []);
    FZonaIzq2Inf.Configurar('PANEL I2 INF', 'Seccion inferior', []);
    FZonaDer1Sup.Configurar('PANEL D', 'Panel derecho 1', ['Propiedades', 'Eventos']);
    FZonaDer1Inf.Configurar('PANEL D INF', 'Seccion inferior', []);
    FZonaDer2Sup.Configurar('PANEL D2', 'Panel derecho 2', []);
    FZonaDer2Inf.Configurar('PANEL D2 INF', 'Seccion inferior', []);
    FZonaAbajoIzq.Configurar('INFERIOR', 'Panel inferior', ['Notas', 'Todo', 'Colocacion del Form']);
    FZonaAbajoCen.Configurar('CONSOLA', 'Consola / mensajes', ['Consola', 'Trazas', 'Mensajes']);
    FZonaAbajoDer.Configurar('DIAGNSTICO', 'Diagnostico / errores', ['Diagnostico']);

    FZonaIzq1Sup.Tamano := 220; FZonaIzq1Inf.Tamano := 220;
    FZonaIzq2Sup.Tamano := 220; FZonaIzq2Inf.Tamano := 220;
    FZonaDer1Sup.Tamano := 220; FZonaDer1Inf.Tamano := 220;
    FZonaDer2Sup.Tamano := 220; FZonaDer2Inf.Tamano := 220;
    FZonaAbajoIzq.Tamano := 170; FZonaAbajoCen.Tamano := 170; FZonaAbajoDer.Tamano := 170;
    FAbW1 := 0; FAbW2 := 0; FSplitIzq1 := 0; FSplitIzq2 := 0; FSplitDer1 := 0; FSplitDer2 := 0;
    FColocRect := Rect(120, 80, 620, 430);
    if FColocSpin[0] <> nil then
    begin
      FColocSpin[0].Value := FColocRect.Left; FColocSpin[1].Value := FColocRect.Top;
      FColocSpin[2].Value := FColocRect.Right - FColocRect.Left; FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
    end;
    if FPropSpin[2] <> nil then
    begin
      FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
      FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
    end;
    if FHoja <> nil then begin FHoja.FormRect := FColocRect; FHoja.Titulo := FPropEdt[1].Text; FHoja.Invalidate; end;
    FZonaIzq1Sup.Pestanas.Indice := 0; FZonaDer1Sup.Pestanas.Indice := 0;
    FZonaAbajoIzq.Pestanas.Indice := 0; FZonaAbajoCen.Pestanas.Indice := 0; FZonaAbajoDer.Pestanas.Indice := 0;
    FZonaAbajoIzq.Pestanas.OnCambio := DoAbajoTab;
    FZonaAbajoCen.Pestanas.OnCambio := DoAbajoTab;
    FZonaAbajoDer.Pestanas.OnCambio := DoAbajoTab;
    FZonaDer1Sup.Pestanas.OnCambio := DoDerTab;
    FZonaDer1Inf.Pestanas.OnCambio := DoDerTab;
    FZonaDer2Sup.Pestanas.OnCambio := DoDerTab;
    FZonaDer2Inf.Pestanas.OnCambio := DoDerTab;
    ActualizarAbajo;
    ActualizarDer;
    FijarTema(0);
    AplicarModo(0);
    Recalcular;
    Exit;
  end;
  ruta := SesionRuta(DirDatos, Nombre);
  if not FileExists(ruta) then Exit;
  ini := TIniFile.Create(ruta);
  try
    FTemaIdx := ini.ReadInteger('Ventana', 'Tema', FTemaIdx);
    FModo := ini.ReadInteger('Ventana', 'Modo', FModo);
    FZonaIzq1Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoIzq1', FZonaIzq1Sup.Tamano);
    FZonaIzq1Inf.Tamano := FZonaIzq1Sup.Tamano;
    FZonaIzq2Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoIzq2', FZonaIzq2Sup.Tamano);
    FZonaIzq2Inf.Tamano := FZonaIzq2Sup.Tamano;
    FZonaDer1Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoDer1', FZonaDer1Sup.Tamano);
    FZonaDer1Inf.Tamano := FZonaDer1Sup.Tamano;
    FZonaDer2Sup.Tamano := ini.ReadInteger('Zonas', 'AnchoDer2', FZonaDer2Sup.Tamano);
    FZonaDer2Inf.Tamano := FZonaDer2Sup.Tamano;
    FZonaAbajoIzq.Tamano := ini.ReadInteger('Zonas', 'AltoAbajo', FZonaAbajoIzq.Tamano);
    FZonaAbajoCen.Tamano := FZonaAbajoIzq.Tamano; FZonaAbajoDer.Tamano := FZonaAbajoIzq.Tamano;
    FAbW1 := ini.ReadInteger('Zonas', 'AbW1', FAbW1);
    FAbW2 := ini.ReadInteger('Zonas', 'AbW2', FAbW2);
    FSplitIzq1 := ini.ReadInteger('Zonas', 'SplitIzq1', FSplitIzq1);
    FSplitIzq2 := ini.ReadInteger('Zonas', 'SplitIzq2', FSplitIzq2);
    FSplitDer1 := ini.ReadInteger('Zonas', 'SplitDer1', FSplitDer1);
    FSplitDer2 := ini.ReadInteger('Zonas', 'SplitDer2', FSplitDer2);
    FColocRect.Left := ini.ReadInteger('Form', 'ColocX', FColocRect.Left);
    FColocRect.Top := ini.ReadInteger('Form', 'ColocY', FColocRect.Top);
    FColocRect.Right := FColocRect.Left + ini.ReadInteger('Form', 'ColocW', FColocRect.Right - FColocRect.Left);
    FColocRect.Bottom := FColocRect.Top + ini.ReadInteger('Form', 'ColocH', FColocRect.Bottom - FColocRect.Top);
    FModoBuild := ini.ReadInteger('Proyecto', 'ModoBuild', FModoBuild);
    FDirProyecto := Trim(ini.ReadString('Proyecto', 'Dir', FDirProyecto));
    FExeSalida := Trim(ini.ReadString('Proyecto', 'Exe', FExeSalida));
    FFpcRuta := Trim(ini.ReadString('Entorno', 'FPC', FFpcRuta));
    FGdbRuta := Trim(ini.ReadString('Entorno', 'GDB', FGdbRuta));
    if FDesComp <> nil then FDesComp.ItemIndex := FModoBuild;
  finally
    ini.Free;
  end;
  if FColocSpin[0] <> nil then
  begin
    FColocSpin[0].Value := FColocRect.Left; FColocSpin[1].Value := FColocRect.Top;
    FColocSpin[2].Value := FColocRect.Right - FColocRect.Left; FColocSpin[3].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FPropSpin[2] <> nil then
  begin
    FPropSpin[2].Value := FColocRect.Left; FPropSpin[3].Value := FColocRect.Top;
    FPropSpin[4].Value := FColocRect.Right - FColocRect.Left; FPropSpin[5].Value := FColocRect.Bottom - FColocRect.Top;
  end;
  if FHoja <> nil then begin FHoja.FormRect := FColocRect; FHoja.Invalidate; end;
  FijarTema(FTemaIdx);
  AplicarModo(FModo);
  Recalcular;
end;

procedure TFormPrincipal.DoGuardarSesion(Sender: TObject);
begin
  GuardarSesionComo;
end;

procedure TFormPrincipal.DoSesionCambio(Sender: TObject);
begin
  if FDesSesion.ItemIndex > 0 then
    CargarSesionNombre(FDesSesion.Items[FDesSesion.ItemIndex]);
end;

end.
