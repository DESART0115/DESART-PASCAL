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
  Classes, SysUtils, Types, Contnrs, LCLType, LCLIntf, Graphics, Controls, Forms, ExtCtrls, StdCtrls,
  Buttons, Menus, IniFiles, Spin, Dialogs, Process, SynEdit, SynGutterLineNumber, SynEditTypes, SynEditMarks, LCLProc,
  ValEdit, Grids, CheckLst, TypInfo, UInspector, UOpciones, UFormTools,
  UTema, UWidgets, UDock, UEditor, UDocumento, UTraza, UInstrumentar, UDepurador;

type
  TModoResize = (rNinguno, rIzq, rIzqMid, rDer, rDerMid, rAbajo, rAbW1, rAbW2, rSepIzq1, rSepIzq2, rSepDer1, rSepDer2);

const
  { menu: archivo }
  mNuevo = 1;  mAbrir = 2;  mGuardar = 3;  mGuardarComo = 4;  mSalir = 5;
  mNuevoProyecto = 6;  mAbrirProyecto = 7;  mGuardarProyecto = 8;
  mNuevaUnidad = 9;  mNuevoFormulario = 10;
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
    FBarraCmd: TPanel;
    FComandos: array[0..15] of TSpeedButton;
    FPaletaTabs: TPestanas;
    FCompBtns: array[0..63] of TSpeedButton;
    FPaletaN: Integer;
    FFiltroComp: TEdit;
    FBtnFiltroComp: TSpeedButton;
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
    FInspector: TInspector;
    FEventosLista: TInspector;
    FHerramientasPanel: TPanel;
    FHerramientas: TScrollBox;
    FHerrTitulo: TLabel;
    FHerrModo: Integer;
    FHerrBtns: array of TSpeedButton;
    FEventosAsignados: TStringList;
    FTabOrderList: TListBox;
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
    function  GrupoDePropiedad(const N: string): string;
    function  GrupoDeEvento(const N: string): string;
    procedure DoTabOrderDialog;
    procedure DoTabOrderSubir(Sender: TObject);
    procedure DoTabOrderBajar(Sender: TObject);
    function  DescripcionPropiedad(const N: string): string;
    function  EditorDePropiedad(Obj: TObject; P: PPropInfo): TInspectorEditor;
    function  ValorPropiedad(Obj: TObject; P: PPropInfo): string;
    procedure LlenarOpciones(Item: TInspectorItem; Obj: TObject; P: PPropInfo);
    procedure SincronizarCompDesdeControl(var c: TDesComp; obj: TObject);
    procedure DoInspectorSetValor(Item: TInspectorItem; const Nuevo: string);
    procedure DoInspectorAccion(Item: TInspectorItem);
    procedure DoEventoCrear(Item: TInspectorItem);
    function  ListaHandlers: TStringList;
    function  FirmaEvento(const EvName: string): string;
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
    procedure DoComando(Sender: TObject);
    procedure DoVentanasCmd;
    procedure CargarComandos;
    procedure AjustarGlyphTema(B: TSpeedButton; const Ruta: string);
    procedure ReflowPaleta;
    procedure ConstruirHerramientas;
    procedure MostrarHerramientas(Modo: Integer);
    procedure ActualizarHerramientas;
    procedure DoHerramienta(Sender: TObject);
    procedure HerramientaCodigo(Idx: Integer);
    procedure HerramientaFormulario(Idx: Integer);
    procedure HerramientaFormularioViejo(Idx: Integer);
    procedure LineasSeleccion(out Y1, Y2: Integer);
    procedure EditorKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    function  AnchoComentario: Integer;
    function  LimpiarLinea(const S: string): string;
    function  PalabraEn(const S, W: string): Boolean;
    function  NombreRutinaCompleta(const Linea: string; out EsRutina: Boolean): string;
    function  ComentarFinal(const Linea, Texto: string): string;
    procedure AutoComentarBegin(E: TSynEdit; Linea: Integer);
    procedure AutoComentarEnd(E: TSynEdit; Linea: Integer);
    procedure AutoComentarSimple(E: TSynEdit; Linea: Integer; const Texto: string);
    function  EtiquetaDelBegin(E: TSynEdit; Linea: Integer): string;
    procedure DoFiltroComp(Sender: TObject);
    procedure LimpiarFiltroComp(Sender: TObject);
    procedure DoEjecutar(Sender: TObject);
    procedure DoCompilar(Sender: TObject);
    procedure DoCompilarModo(Sender: TObject);
    procedure DoDetener(Sender: TObject);
    procedure DoAyuda(Sender: TObject);
    procedure DoExportarTrazas(Sender: TObject);
    procedure DoDiagDblClick(Sender: TObject);
    procedure DoNuevo(Sender: TObject);
    procedure NuevoDocumentoDirecto(ConForm: Boolean);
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
    function  PreguntarGuardarSalir: TModalResult;
    procedure DoCerrarResp(Sender: TObject);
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
  if FEventosAsignados <> nil then FreeAndNil(FEventosAsignados);
  if FDepurador <> nil then FreeAndNil(FDepurador);
  if FMapaLineas <> nil then FreeAndNil(FMapaLineas);
  if FDocumentos <> nil then
    FreeAndNil(FDocumentos);
  inherited Destroy;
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

  TemaActual := Temas[FTemaIdx];
  AplicarTema;
  AplicarModo(FModo, False);
  MostrarDocumento(0);
  EditorStatus(FEditor, []);
  ActualizarChecksMenu;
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

function CarpetaIconos: string;
var
  d: string;
  i: Integer;
begin
  d := ExtractFileDir(Application.ExeName);
  for i := 1 to 8 do
  begin
    if DirectoryExists(IncludeTrailingPathDelimiter(d) + 'ICONOS') then
      Exit(IncludeTrailingPathDelimiter(d) + 'ICONOS');
    d := ExtractFileDir(d);
    if d = '' then Break;
  end;
  Result := '';
end;

const
  CMD_ICONS: array[0..15] of string = (
    '01_NuevaUnidad.bmp', '02_NuevoFormulario.bmp', '03_Abrir.bmp',
    '04_Guardar.bmp', '05_GuardarTodo.bmp', '06_AlternarFormUnidad.bmp',
    '07_Ventanas.bmp', '08_VerUnidades.bmp', '09_VerFormularios.bmp',
    '10_Compilar.bmp', '11_Ejecutar.bmp', '12_Pausa.bmp', '13_Detener.bmp',
    '14_PasoEntrar.bmp', '15_PasoSobre.bmp', '16_PasoSalir.bmp');
  CMD_HINTS: array[0..15] of string = (
    'Nueva unidad', 'Nuevo formulario', 'Abrir', 'Guardar', 'Guardar todo',
    'Alternar formulario/unidad', 'Ventanas', 'Ver unidades', 'Ver formularios',
    'Compilar', 'Ejecutar', 'Pausa', 'Detener', 'Paso entrando',
    'Paso sobre', 'Paso saliendo');
  CMD_ON: array[0..15] of Boolean = (
    True, True, True, True, True, True, True, True, True, True, True,
    True, True, True, True, True);
  PALETA_LABELS: array[0..14] of string = (
    'Standard', 'Additional', 'Common', 'Dialogs', 'Data Access', 'Data Ctl',
    'Misc', 'System', 'Chart', 'IPro', 'OpenGL', 'Script', 'RTTI',
    'SQLdb', 'SynEdit');
  PALETA_FOLDERS: array[0..14] of string = (
    'Standard', 'Additional', 'Common_Controls', 'Dialogs', 'Data_Access',
    'Data_Controls', 'Misc', 'System', 'Chart', 'IPro', 'OpenGL',
    'Pascal_Script', 'RTTI', 'SQLdb', 'SynEdit');
  HERR_CODIGO: array[0..21] of string = (
    'bmpcomment_line.bmp', 'bmpuncomment.bmp', 'bmpcomment_block.bmp',
    'bmpdoc_comment.bmp', 'bmpunit_header.bmp', 'bmpproc_header.bmp',
    'bmplicense_h.bmp', 'bmpbanner.bmp', 'bmpregion.bmp', 'bmptodo.bmp',
    'bmpdatetime.bmp', 'bmpguid.bmp', 'bmpcase.bmp', 'bmpsort_lines.bmp',
    'bmpalign_assign.bmp', 'bmpsort_uses.bmp', 'bmpsnippets.bmp',
    'bmpifdef.bmp', 'bmpbookmark.bmp', 'bmpfmt.bmp', 'bmpsurround.bmp',
    'bmpdupline.bmp');
  HERR_CODIGO_HINT: array[0..21] of string = (
    'Comentar / descomentar linea', 'Quitar comentarios', 'Comentar bloque',
    'Comentario de documentacion', 'Cabecera de unidad',
    'Cabecera de procedimiento', 'Cabecera de licencia',
    'Separador / banner', 'Region plegable', 'Nota TODO / FIXME',
    'Insertar fecha y hora', 'Insertar GUID',
    'Cambiar mayusculas/minusculas', 'Ordenar lineas',
    'Alinear asignaciones', 'Ordenar clausula uses', 'Plantillas de codigo',
    'Directiva de compilacion', 'Marcadores', 'Formatear codigo',
    'Rodear con...', 'Duplicar linea');
  HERR_FORM: array[0..23] of string = (
    'bmpa_left.bmp', 'bmpa_hc.bmp', 'bmpa_right.bmp', 'bmpa_top.bmp',
    'bmpa_vc.bmp', 'bmpa_bottom.bmp', 'bmps_w.bmp', 'bmps_h.bmp',
    'bmps_both.bmp', 'bmpd_h.bmp', 'bmpd_v.bmp', 'bmpsp_h_eq.bmp',
    'bmpsp_h_inc.bmp', 'bmpsp_h_dec.bmp', 'bmpsp_h_rm.bmp', 'bmpc_h.bmp',
    'bmpc_v.bmp', 'bmpfront.bmp', 'bmpback.bmp', 'bmplock.bmp',
    'bmptabord.bmp', 'bmpcrorder.bmp', 'bmpgrid_snap.bmp',
    'bmpalinear_dialogo.bmp');
  HERR_FORM_HINT: array[0..23] of string = (
    'Alinear a la izquierda', 'Centrar horizontalmente',
    'Alinear a la derecha', 'Alinear arriba', 'Centrar verticalmente',
    'Alinear abajo', 'Mismo ancho', 'Mismo alto', 'Mismo tamano',
    'Distribuir horizontalmente', 'Distribuir verticalmente',
    'Espaciado igual', 'Aumentar espaciado', 'Reducir espaciado',
    'Quitar espaciado', 'Centrar en el formulario (horizontal)',
    'Centrar en el formulario (vertical)', 'Traer al frente',
    'Enviar al fondo', 'Bloquear controles', 'Orden de tabulacion',
    'Orden de creacion', 'Opciones de rejilla', 'Alinear (dialogo completo)');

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

  FBarraCmd := TPanel.Create(Self);
  FBarraCmd.Parent := FBarra;
  FBarraCmd.BevelOuter := bvNone;
  FBarraCmd.ParentBackground := False;
  for i := 0 to 15 do
  begin
    FComandos[i] := TSpeedButton.Create(Self);
    FComandos[i].Parent := FBarraCmd;
    FComandos[i].Flat := True;
    FComandos[i].Transparent := True;
    FComandos[i].Tag := i;
    FComandos[i].SetBounds(i * 26, 2, 24, 24);
    FComandos[i].ShowHint := True;
    FComandos[i].OnClick := DoComando;
  end;
  CargarComandos;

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
  for i := 0 to High(PALETA_LABELS) do
    FPaletaTabs.Paginas.Add(PALETA_LABELS[i]);
  FPaletaTabs.OnCambio := DoPaletaTab;

  for i := 0 to High(FCompBtns) do
  begin
    FCompBtns[i] := TSpeedButton.Create(Self);
    FCompBtns[i].Parent := FPaleta;
    FCompBtns[i].Flat := True;
    FCompBtns[i].Transparent := True;
    FCompBtns[i].Spacing := 0;
    FCompBtns[i].Margin := 0;
    FCompBtns[i].ShowHint := True;
    FCompBtns[i].Visible := False;
    FCompBtns[i].Enabled := False;
    FCompBtns[i].OnClick := DoPaleta;
  end;
  FPaletaN := 0;

  FFiltroComp := TEdit.Create(Self);
  FFiltroComp.Parent := FPaleta;
  FFiltroComp.TextHint := 'Filtrar componentes...';
  FFiltroComp.OnChange := DoFiltroComp;

  FBtnFiltroComp := TSpeedButton.Create(Self);
  FBtnFiltroComp.Parent := FPaleta;
  FBtnFiltroComp.Caption := 'x';
  FBtnFiltroComp.Flat := True;
  FBtnFiltroComp.Hint := 'Borrar filtro de componentes';
  FBtnFiltroComp.ShowHint := True;
  FBtnFiltroComp.OnClick := LimpiarFiltroComp;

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
  for i := 0 to 3 do FBtnsDer[i].Visible := False;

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

  FInspector := TInspector.Create(Self);
  FInspector.Parent := FZonaDer1Sup.Contenido;
  FInspector.Align := alClient;
  FInspector.OnSetValor := DoInspectorSetValor;
  FInspector.OnAccion := DoInspectorAccion;

  FEventosLista := TInspector.Create(Self);
  FEventosLista.Parent := FZonaDer1Sup.Contenido;
  FEventosLista.Align := alClient;
  FEventosLista.OnSetValor := DoInspectorSetValor;
  FEventosLista.OnCrearEvento := DoEventoCrear;
  FEventosLista.Visible := False;

  ConstruirHerramientas;

  FEventosAsignados := TStringList.Create;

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
  MenuItem(m, 'Nueva &unidad', mNuevaUnidad);
  MenuItem(m, 'Nuevo &formulario', mNuevoFormulario);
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
  MenuItem(m, '&Opciones del IDE...', mConfig);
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
    mNuevaUnidad: NuevoDocumentoDirecto(False);
    mNuevoFormulario: NuevoDocumentoDirecto(True);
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
    mConfig: MostrarOpcionesIDE;
    mEditorTemas: Accion('Editor de temas');
    mGenForm: GenerarCodigoFormulario;
    mDocs: Accion('Documentacion');
    61: if FEditor <> nil then FEditor.Undo;
    62: if FEditor <> nil then FEditor.Redo;
    63: if FEditor <> nil then FEditor.CutToClipboard;
    64: if FEditor <> nil then FEditor.CopyToClipboard;
    65: if FEditor <> nil then FEditor.PasteFromClipboard;
    66: if FEditor <> nil then FEditor.SelectAll;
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
  if FBarraCmd <> nil then FBarraCmd.Color := TemaActual.Panel;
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
  if FInspector <> nil then begin FInspector.Color := TemaActual.Panel; FInspector.Font.Color := TemaActual.Texto; FInspector.AplicarTema; FInspector.Invalidate; end;
  if FEventosLista <> nil then begin FEventosLista.Color := TemaActual.Panel; FEventosLista.Font.Color := TemaActual.Texto; FEventosLista.AplicarTema; FEventosLista.Invalidate; end;
  if FHerramientasPanel <> nil then
  begin
    FHerramientasPanel.Color := TemaActual.Panel;
    if FHerramientas <> nil then FHerramientas.Color := TemaActual.Panel;
    if FHerrTitulo <> nil then FHerrTitulo.Font.Color := TemaActual.Texto;
    MostrarHerramientas(FHerrModo);
  end;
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
  for i := 0 to High(FCompBtns) do
  begin
    FCompBtns[i].Flat := True;
    FCompBtns[i].Font.Color := TemaActual.Texto;
    FCompBtns[i].Invalidate;
  end;
  FPaletaTabs.Invalidate;
  if FFiltroComp <> nil then
  begin
    FFiltroComp.Color := TemaActual.Editor;
    FFiltroComp.Font.Color := TemaActual.Texto;
  end;
  if FBtnFiltroComp <> nil then
    FBtnFiltroComp.Font.Color := TemaActual.Texto;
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

  if (FComandos[0] <> nil) then CargarComandos;
  if FPaletaTabs <> nil then DoPaletaTab(nil);
  if FHoja <> nil then FHoja.Repaint;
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
  FBarraCmd.Visible := w >= 1100;
  FBarraCmd.SetBounds(110, 2, 16 * 26, 30);
  FBtEjecutar.SetBounds(106, 5, 30, 26);
  FBtCompilar.SetBounds(142, 5, 30, 26);
  FBtDetener.SetBounds(178, 5, 30, 26);
  FBtExportar.SetBounds(214, 5, 96, 26);
  FBtEjecutar.Visible := not FBarraCmd.Visible;
  FBtCompilar.Visible := not FBarraCmd.Visible;
  FBtDetener.Visible := not FBarraCmd.Visible;
  FBtExportar.Visible := not FBarraCmd.Visible;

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
  FDesSesion.Visible := (w >= 720) and (not FBarraCmd.Visible);
  FDesComp.Visible := w >= 1120;
  FBtGuardarSesion.Visible := (w >= 680) and (not FBarraCmd.Visible);
  if FLblTemaBar <> nil then FLblTemaBar.Visible := FDesTema.Visible;
  if FLblModoBar <> nil then FLblModoBar.Visible := FDesModo.Visible;
  if FLblSesionBar <> nil then FLblSesionBar.Visible := FDesSesion.Visible;
  if FLblCompBar <> nil then FLblCompBar.Visible := FDesComp.Visible;

  FPaleta.SetBounds(0, AH, w, PAL);
  FPaletaTabs.SetBounds(0, 0, w, 28);
  px := 2;
  for i := 0 to High(FCompBtns) do
    if FCompBtns[i].Visible then
    begin
      FCompBtns[i].SetBounds(px, 30, 24, 24);
      Inc(px, 26);
    end;
  if FFiltroComp <> nil then
  begin
    FFiltroComp.Visible := w >= 620;
    FBtnFiltroComp.Visible := FFiltroComp.Visible;
    if FFiltroComp.Visible then
    begin
      FFiltroComp.SetBounds(w - 220, 32, 190, 24);
      FBtnFiltroComp.SetBounds(w - 28, 32, 22, 24);
    end;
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
  FBarraDer.SetBounds(FArea.Width - 66, 0, 66, FArea.Height);
  FBtnsDer[0].SetBounds(2, 4, 26, 24);
  FBtnsDer[1].SetBounds(2, 32, 26, 24);
  FBtnsDer[2].SetBounds(2, 60, 26, 24);
  FBtnsDer[3].SetBounds(2, 88, 26, 24);
  if FDocumentos <> nil then
    for i := 0 to FDocumentos.Count - 1 do
    begin
      doc := TDocumento(FDocumentos[i]);
      if doc.Editor <> nil then
        doc.Editor.SetBounds(0, 0, FArea.Width - 66, FArea.Height);
      if doc.Hoja <> nil then
        doc.Hoja.SetBounds(0, 0, FArea.Width - 66, FArea.Height);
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
  FEditor.OnKeyUp := EditorKeyUp;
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
  ActualizarHerramientas;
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

procedure TFormPrincipal.AjustarGlyphTema(B: TSpeedButton; const Ruta: string);
var
  bmp: TBitmap;
  x, y, lum, v: Integer;
  c, bg: TColor;
  vr: TColorRef;
  oscuro: Boolean;
begin
  if (B = nil) or (not FileExists(Ruta)) then Exit;
  bmp := TBitmap.Create;
  try
    bmp.LoadFromFile(Ruta);
    if (bmp.Width <= 0) or (bmp.Height <= 0) then Exit;
    bg := bmp.Canvas.Pixels[0, 0];
    vr := ColorToRGB(TemaActual.Fondo);
    oscuro := (GetRValue(vr) * 299 + GetGValue(vr) * 587 +
      GetBValue(vr) * 114) div 1000 < 128;
    if oscuro then
    begin
      for y := 0 to bmp.Height - 1 do
        for x := 0 to bmp.Width - 1 do
        begin
          c := bmp.Canvas.Pixels[x, y];
          if c = bg then
            bmp.Canvas.Pixels[x, y] := TemaActual.Panel
          else
          begin
            vr := ColorToRGB(c);
            lum := (GetRValue(vr) * 299 + GetGValue(vr) * 587 +
              GetBValue(vr) * 114) div 1000;
            v := 255 - lum;
            if v < 70 then v := 70;
            if v > 220 then v := 220;
            bmp.Canvas.Pixels[x, y] := TColor(v or (v shl 8) or (v shl 16));
          end;
        end;
      B.Glyph.Assign(bmp);
      B.Glyph.Transparent := False;
    end
    else
    begin
      B.Glyph.Assign(bmp);
      B.Glyph.Transparent := True;
      B.Glyph.TransparentColor := bg;
    end;
    B.NumGlyphs := 1;
  finally
    bmp.Free;
  end;
end;

procedure TFormPrincipal.CargarComandos;
var
  i: Integer;
  base, ruta: string;
begin
  base := CarpetaIconos;
  if base <> '' then
    base := IncludeTrailingPathDelimiter(base) + 'Comandos' + PathDelim;
  for i := 0 to 15 do
  begin
    FComandos[i].Hint := CMD_HINTS[i];
    FComandos[i].Enabled := CMD_ON[i];
    if base <> '' then
    begin
      ruta := base + CMD_ICONS[i];
      if FileExists(ruta) then
      begin
        try
          AjustarGlyphTema(FComandos[i], ruta);
        except
          FComandos[i].Glyph.Clear;
        end;
      end;
    end;
  end;
end;

procedure TFormPrincipal.DoComando(Sender: TObject);
var
  idx: Integer;
begin
  if not (Sender is TSpeedButton) then Exit;
  idx := TSpeedButton(Sender).Tag;
  case idx of
    0: NuevoDocumentoDirecto(False);
    1: NuevoDocumentoDirecto(True);
    2: DoAbrir(nil);
    3: DoGuardar(nil);
    4: GuardarTodos;
    5: if FDoc = 1 then MostrarDocumento(0) else MostrarDocumento(1);
    6: DoVentanasCmd;
    7: MostrarDocumento(0);
    8: MostrarDocumento(1);
    9: DoCompilar(nil);
    10: DoEjecutar(nil);
    11: if FDepurador <> nil then FDepurador.Pausa
        else Accion('Pausa: inicia el depurador para usar esta opcion');
    12: DoDetener(nil);
    13: DoEntrarDebug;
    14: DoPasoDebug;
    15: if FDepurador <> nil then FDepurador.Salir
        else Accion('Salir del procedimiento con el depurador');
  end;
end;

procedure TFormPrincipal.DoVentanasCmd;
var
  f: TForm;
  lb: TListBox;
  bOk, bCancel: TButton;
  i: Integer;
begin
  if FDocumentos = nil then Exit;
  f := TForm.CreateNew(nil);
  try
    f.Caption := 'Ventanas del IDE';
    f.BorderStyle := bsSizeable;
    f.Position := poScreenCenter;
    f.ClientWidth := 380;
    f.ClientHeight := 320;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;
    lb := TListBox.Create(f);
    lb.Parent := f;
    lb.SetBounds(12, 12, 356, 240);
    lb.Anchors := [akLeft, akTop, akRight, akBottom];
    for i := 0 to FDocumentos.Count - 1 do
      lb.Items.Add(TDocumento(FDocumentos[i]).NombreMostrar);
    if (FActivo >= 0) and (FActivo < lb.Items.Count) then
      lb.ItemIndex := FActivo;
    bOk := TButton.Create(f);
    bOk.Parent := f;
    bOk.Caption := 'Activar';
    bOk.ModalResult := mrOk;
    bOk.Default := True;
    bOk.SetBounds(f.ClientWidth - 190, f.ClientHeight - 40, 84, 28);
    bOk.Anchors := [akRight, akBottom];
    bCancel := TButton.Create(f);
    bCancel.Parent := f;
    bCancel.Caption := 'Cancelar';
    bCancel.ModalResult := mrCancel;
    bCancel.Cancel := True;
    bCancel.SetBounds(f.ClientWidth - 100, f.ClientHeight - 40, 84, 28);
    bCancel.Anchors := [akRight, akBottom];
    if f.ShowModal = mrOk then
    begin
      if (lb.ItemIndex >= 0) and (lb.ItemIndex < FDocumentos.Count) then
        ActivarDocumento(lb.ItemIndex);
    end;
  finally
    f.Free;
  end;
end;

procedure TFormPrincipal.ConstruirHerramientas;
begin
  FHerramientasPanel := TPanel.Create(Self);
  FHerramientasPanel.Parent := FBarraDer;
  FHerramientasPanel.Align := alClient;
  FHerramientasPanel.BevelOuter := bvNone;
  FHerramientasPanel.ParentBackground := False;
  FHerramientasPanel.Color := TemaActual.Panel;

  FHerrTitulo := TLabel.Create(Self);
  FHerrTitulo.Parent := FHerramientasPanel;
  FHerrTitulo.Align := alTop;
  FHerrTitulo.Height := 22;
  FHerrTitulo.AutoSize := False;
  FHerrTitulo.Transparent := True;
  FHerrTitulo.Caption := 'Herramientas';
  FHerrTitulo.Font.Color := TemaActual.Texto;
  FHerrTitulo.Visible := False;

  FHerramientas := TScrollBox.Create(Self);
  FHerramientas.Parent := FHerramientasPanel;
  FHerramientas.Align := alClient;
  FHerramientas.BorderStyle := bsNone;
  FHerramientas.Color := TemaActual.Panel;
  FHerramientas.HorzScrollBar.Visible := False;

  MostrarHerramientas(FDoc);
end;

procedure TFormPrincipal.MostrarHerramientas(Modo: Integer);
var
  i, col, row: Integer;
  b: TSpeedButton;
  base, folder, ruta: string;
begin
  if (FHerramientas = nil) or (FHerrTitulo = nil) then Exit;
  FHerrModo := Modo;
  for i := 0 to High(FHerrBtns) do
    if FHerrBtns[i] <> nil then FreeAndNil(FHerrBtns[i]);
  SetLength(FHerrBtns, 0);
  if Modo = 1 then
  begin
    FHerrTitulo.Caption := 'Herramientas de formulario';
    SetLength(FHerrBtns, Length(HERR_FORM));
    folder := 'Barra_Formulario';
  end
  else
  begin
    FHerrTitulo.Caption := 'Herramientas de codigo';
    SetLength(FHerrBtns, Length(HERR_CODIGO));
    folder := 'Barra_Codigo';
  end;
  base := IncludeTrailingPathDelimiter(CarpetaIconos) + 'BArra de herrmientas' +
    PathDelim + folder + PathDelim;
  for i := 0 to High(FHerrBtns) do
  begin
    b := TSpeedButton.Create(Self);
    b.Parent := FHerramientas;
    b.Flat := True;
    b.Transparent := True;
    b.ShowHint := True;
    b.Tag := i;
    col := i mod 2;
    row := i div 2;
    b.SetBounds(8 + col * 30, 6 + row * 32, 26, 26);
    if Modo = 1 then
    begin
      b.Hint := HERR_FORM_HINT[i];
      ruta := base + HERR_FORM[i];
    end
    else
    begin
      b.Hint := HERR_CODIGO_HINT[i];
      ruta := base + HERR_CODIGO[i];
    end;
    try
      AjustarGlyphTema(b, ruta);
    except
      b.Glyph.Clear;
    end;
    b.OnClick := DoHerramienta;
    FHerrBtns[i] := b;
  end;
  FHerramientas.VertScrollBar.Position := 0;
end;

procedure TFormPrincipal.ActualizarHerramientas;
begin
  if FHerramientas = nil then Exit;
  if FHerrModo <> FDoc then MostrarHerramientas(FDoc);
end;

procedure TFormPrincipal.DoHerramienta(Sender: TObject);
begin
  if not (Sender is TSpeedButton) then Exit;
  if FHerrModo = 1 then
    HerramientaFormulario(TSpeedButton(Sender).Tag)
  else
    HerramientaCodigo(TSpeedButton(Sender).Tag);
end;

procedure TFormPrincipal.LineasSeleccion(out Y1, Y2: Integer);
begin
  Y1 := 0;
  Y2 := -1;
  if FEditor = nil then Exit;
  if FEditor.SelText <> '' then
  begin
    Y1 := FEditor.BlockBegin.Y;
    Y2 := FEditor.BlockEnd.Y;
    if (FEditor.BlockEnd.X = 1) and (Y2 > Y1) then Dec(Y2);
  end
  else
  begin
    Y1 := FEditor.CaretY;
    Y2 := Y1;
  end;
  if Y2 < Y1 then
  begin
    Y2 := Y1 + Y2;
    Y1 := Y2 - Y1;
    Y2 := Y2 - Y1;
  end;
  if Y1 < 1 then Y1 := 1;
  if Y2 > FEditor.Lines.Count then Y2 := FEditor.Lines.Count;
end;

function TFormPrincipal.AnchoComentario: Integer;
begin
  Result := AnchoComentarioIDE;
end;

function TFormPrincipal.LimpiarLinea(const S: string): string;
var
  i: Integer;
  inStr, inBrace, inParen: Boolean;
begin
  Result := '';
  inStr := False; inBrace := False; inParen := False;
  i := 1;
  while i <= Length(S) do
  begin
    if inStr then
    begin
      if S[i] = '''' then inStr := False;
      Inc(i);
      Continue;
    end;
    if inBrace then
    begin
      if S[i] = '}' then inBrace := False;
      Inc(i);
      Continue;
    end;
    if inParen then
    begin
      if (S[i] = '*') and (i < Length(S)) and (S[i + 1] = ')') then
      begin
        inParen := False;
        Inc(i);
      end;
      Inc(i);
      Continue;
    end;
    if S[i] = '''' then
    begin
      inStr := True;
      Inc(i);
      Continue;
    end;
    if S[i] = '{' then
    begin
      inBrace := True;
      Inc(i);
      Continue;
    end;
    if (S[i] = '(') and (i < Length(S)) and (S[i + 1] = '*') then
    begin
      inParen := True;
      Inc(i, 2);
      Continue;
    end;
    if (S[i] = '/') and (i < Length(S)) and (S[i + 1] = '/') then Break;
    Result := Result + S[i];
    Inc(i);
  end;
end;

function TFormPrincipal.PalabraEn(const S, W: string): Boolean;
var
  p, l: Integer;
  low: string;
  function EsDel(C: Char): Boolean;
  begin
    Result := C in ['a'..'z', 'A'..'Z', '0'..'9', '_'];
  end;
begin
  Result := False;
  l := Length(W);
  if l = 0 then Exit;
  low := LowerCase(S);
  p := Pos(LowerCase(W), low);
  while p > 0 do
  begin
    if ((p = 1) or (not EsDel(S[p - 1]))) and
       ((p + l > Length(S)) or (not EsDel(S[p + l]))) then
      Exit(True);
    p := Pos(LowerCase(W), low, p + 1);
  end;
end;

function TFormPrincipal.NombreRutinaCompleta(const Linea: string; out EsRutina: Boolean): string;
var
  t, low: string;
  p, k: Integer;
begin
  Result := '';
  EsRutina := False;
  t := Trim(Linea);
  if t = '' then Exit;
  low := LowerCase(t);
  if Copy(low, 1, 9) = 'procedure' then k := 9
  else if Copy(low, 1, 8) = 'function' then k := 8
  else if Copy(low, 1, 11) = 'constructor' then k := 11
  else if Copy(low, 1, 10) = 'destructor' then k := 10
  else k := 0;
  if k = 0 then Exit;
  EsRutina := True;
  p := Pos('(', t);
  if p = 0 then p := Pos(';', t);
  if p = 0 then p := Length(t) + 1;
  Result := Trim(Copy(t, k + 1, p - k - 1));
end;

function TFormPrincipal.ComentarFinal(const Linea, Texto: string): string;
var
  base, com: string;
  n: Integer;
begin
  Result := Linea;
  if (Linea = '') or (Pos('//', Linea) > 0) then Exit;
  base := TrimRight(Linea);
  if base = '' then Exit;
  com := '// ' + Texto;
  n := ColumnaComentarioIDE - Length(base);
  if n < 2 then n := 2;
  Result := base + StringOfChar(' ', n) + com;
end;

function TFormPrincipal.EtiquetaDelBegin(E: TSynEdit; Linea: Integer): string;
var
  y, nivel, p: Integer;
  s: string;
begin
  Result := '';
  if (E = nil) or (Linea < 1) or (Linea > E.Lines.Count) then Exit;
  nivel := 1;
  for y := Linea - 1 downto 1 do
  begin
    s := LimpiarLinea(E.Lines[y - 1]);
    if PalabraEn(s, 'end') then Inc(nivel);
    if PalabraEn(s, 'begin') then
    begin
      Dec(nivel);
      if nivel = 0 then
      begin
        s := E.Lines[y - 1];
        p := Pos('// comienza el cuerpo de ', s);
        if p > 0 then
        begin
          Result := 'fin de ' +
            Trim(Copy(s, p + Length('// comienza el cuerpo de '), MaxInt));
          Exit;
        end;
        Result := 'cierra el bloque abierto';
        Exit;
      end;
    end;
  end;
end;

procedure TFormPrincipal.AutoComentarBegin(E: TSynEdit; Linea: Integer);
var
  s, prev, etq: string;
  esRut: Boolean;
  k: Integer;
begin
  if (E = nil) or (Linea < 1) or (Linea > E.Lines.Count) then Exit;
  s := E.Lines[Linea - 1];
  if Pos('//', s) > 0 then Exit;
  prev := '';
  k := Linea - 1;
  while (k >= 1) and (Trim(E.Lines[k - 1]) = '') do Dec(k);
  if k >= 1 then prev := E.Lines[k - 1];
  etq := NombreRutinaCompleta(prev, esRut);
  if esRut then
    E.Lines[Linea - 1] := ComentarFinal(s, 'comienza el cuerpo de ' + etq)
  else
    E.Lines[Linea - 1] := ComentarFinal(s, 'abre un bloque de instrucciones');
end;

procedure TFormPrincipal.AutoComentarEnd(E: TSynEdit; Linea: Integer);
var
  s, etq: string;
begin
  if (E = nil) or (Linea < 1) or (Linea > E.Lines.Count) then Exit;
  s := E.Lines[Linea - 1];
  if Pos('//', s) > 0 then Exit;
  etq := EtiquetaDelBegin(E, Linea);
  if etq = '' then etq := 'cierra el bloque abierto';
  E.Lines[Linea - 1] := ComentarFinal(s, etq);
end;

procedure TFormPrincipal.AutoComentarSimple(E: TSynEdit; Linea: Integer;
  const Texto: string);
begin
  if (E = nil) or (Linea < 1) or (Linea > E.Lines.Count) then Exit;
  if Pos('//', E.Lines[Linea - 1]) > 0 then Exit;
  E.Lines[Linea - 1] := ComentarFinal(E.Lines[Linea - 1], Texto);
end;

procedure TFormPrincipal.EditorKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  prev, i: Integer;
  s, low: string;
  esUnidad: Boolean;
begin
  if (Key <> VK_RETURN) or (FEditor = nil) or (Sender <> FEditor) then Exit;
  if not OpcionBoolIDE('Editor.Comentarios', 'Autocomentarios', True) then Exit;
  if FEditor.CaretY <= 1 then Exit;
  prev := FEditor.CaretY - 1;
  s := Trim(FEditor.Lines[prev - 1]);
  low := LowerCase(s);
  if (low = 'begin') or ((Length(low) > 5) and
    (Copy(low, Length(low) - 4, 5) = 'begin')) then
    AutoComentarBegin(FEditor, prev)
  else if (low = 'end') or (low = 'end;') then
    AutoComentarEnd(FEditor, prev)
  else if low = 'end.' then
  begin
    esUnidad := False;
    for i := 0 to FEditor.Lines.Count - 1 do
    begin
      s := LowerCase(Trim(FEditor.Lines[i]));
      if (Copy(s, 1, 5) = 'unit ') or (Copy(s, 1, 8) = 'library ') then
      begin
        esUnidad := True;
        Break;
      end;
      if Copy(s, 1, 8) = 'program ' then Break;
    end;
    if esUnidad then
      AutoComentarSimple(FEditor, prev, 'fin de la unidad!')
    else
      AutoComentarSimple(FEditor, prev, 'fin del programa!');
  end
  else if low = 'try' then
    AutoComentarSimple(FEditor, prev,
      'zona protegida: si algo falla salta a except/finally')
  else if low = 'except' then
    AutoComentarSimple(FEditor, prev,
      'este bloque solo se ejecuta si hubo error');
end;

procedure TFormPrincipal.HerramientaCodigo(Idx: Integer);
var
  y, y1, y2, i, p, q, r, maxp, n: Integer;
  s, t, guid, nombre, low, sub, part: string;
  sl: TStringList;
  g: TGUID;
  d: TDocumento;
begin
  if FEditor = nil then Exit;
  d := DocumentoActual;
  case Idx of
    0: begin
      LineasSeleccion(y1, y2);
      for y := y1 to y2 do
      begin
        s := FEditor.Lines[y - 1];
        p := 1;
        while (p <= Length(s)) and (s[p] in [' ', #9]) do Inc(p);
        if Copy(s, p, 2) = '//' then
        begin
          if (p + 2 <= Length(s)) and (s[p + 2] = ' ') then Delete(s, p, 3)
          else Delete(s, p, 2);
        end
        else
          Insert('// ', s, p);
        FEditor.Lines[y - 1] := s;
      end;
    end;
    1: begin
      LineasSeleccion(y1, y2);
      for y := y1 to y2 do
      begin
        s := FEditor.Lines[y - 1];
        p := 1;
        while (p <= Length(s)) and (s[p] in [' ', #9]) do Inc(p);
        if Copy(s, p, 2) = '//' then
        begin
          if (p + 2 <= Length(s)) and (s[p + 2] = ' ') then Delete(s, p, 3)
          else Delete(s, p, 2);
          FEditor.Lines[y - 1] := s;
        end
        else
        begin
          t := Trim(s);
          if (Length(t) >= 2) and (t[1] = '{') and (t[Length(t)] = '}') then
            FEditor.Lines[y - 1] := Copy(s, 1, p - 1) + Copy(t, 2, Length(t) - 2);
        end;
      end;
    end;
    2: begin
      if FEditor.SelText <> '' then
        FEditor.SelText := '{ ' + FEditor.SelText + ' }'
      else
      begin
        y := FEditor.CaretY;
        FEditor.Lines[y - 1] := '{ ' + FEditor.Lines[y - 1] + ' }';
      end;
    end;
    3: begin
      y := FEditor.CaretY;
      FEditor.Lines.Insert(y - 1, '{ Documentacion: }');
    end;
    4: begin
      nombre := '';
      for i := 0 to FEditor.Lines.Count - 1 do
      begin
        s := Trim(FEditor.Lines[i]);
        if (LowerCase(Copy(s, 1, 5)) = 'unit ') or
           (LowerCase(Copy(s, 1, 8)) = 'program ') or
           (LowerCase(Copy(s, 1, 7)) = 'library ') then
        begin
          nombre := Trim(Copy(s, Pos(' ', s) + 1, MaxInt));
          p := Pos(';', nombre);
          if p > 0 then nombre := Trim(Copy(nombre, 1, p - 1));
          Break;
        end;
      end;
      if nombre = '' then
      begin
        if (d <> nil) and (d.Archivo <> '') then
          nombre := ChangeFileExt(ExtractFileName(d.Archivo), '')
        else nombre := 'Sin titulo';
      end;
      sl := TStringList.Create;
      try
        sl.Add('{ ' + StringOfChar('=', AnchoComentario - 4));
        sl.Add('  UNIDAD     : ' + nombre);
        sl.Add('  PROYECTO   : ' + OpcionIDE('Editor.Comentarios', 'Proyecto', ''));
        sl.Add('  PROPÓSITO  : ');
        sl.Add('  CE         : ' + OpcionIDE('Editor.Comentarios', 'CE', ''));
        sl.Add('  CLASE      : ' + OpcionIDE('Editor.Comentarios', 'Clase', ''));
        sl.Add('  AUTOR      : ' + OpcionIDE('Editor.Comentarios', 'Autor', 'Desart') +
          '            VERSIÓN: ' + OpcionIDE('Editor.Comentarios', 'Version', '1.0.0'));
        sl.Add('  LICENCIA   : ' +
          OpcionIDE('Editor.Comentarios', 'Licencia del proyecto', 'GPL v3'));
        sl.Add('  DEPENDE DE : ');
        sl.Add('  HISTORIAL  : ' + OpcionIDE('Editor.Comentarios', 'Version', '1.0.0') +
          '  Creación de la unidad');
        sl.Add('  ' + StringOfChar('=', AnchoComentario - 4) + ' }');
        FEditor.CaretY := 1;
        FEditor.CaretX := 1;
        for i := sl.Count - 1 downto 0 do
          FEditor.Lines.Insert(0, sl[i]);
      finally
        sl.Free;
      end;
    end;
    5: begin
      y := FEditor.CaretY;
      nombre := '';
      n := 0;
      for i := y downto 1 do
      begin
        s := Trim(FEditor.Lines[i - 1]);
        low := LowerCase(s);
        if (Copy(low, 1, 9) = 'procedure') or (Copy(low, 1, 8) = 'function') or
           (Copy(low, 1, 11) = 'constructor') or (Copy(low, 1, 10) = 'destructor') then
        begin
          y := i;
          Break;
        end;
      end;
      s := Trim(FEditor.Lines[y - 1]);
      low := LowerCase(s);
      if Copy(low, 1, 9) = 'procedure' then n := 9
      else if Copy(low, 1, 8) = 'function' then n := 8
      else if Copy(low, 1, 11) = 'constructor' then n := 11
      else if Copy(low, 1, 10) = 'destructor' then n := 10;
      if n > 0 then
      begin
        p := Pos('(', s);
        if p = 0 then p := Pos(';', s);
        if p = 0 then p := Length(s) + 1;
        nombre := Trim(Copy(s, n + 1, p - n - 1));
      end;
      if nombre = '' then nombre := 'bloque';
      sl := TStringList.Create;
      try
        sl.Add('{ ---------------------------------------------------------');
        if n = 11 then sl.Add('  CONSTRUCTOR: ' + nombre)
        else if n = 10 then sl.Add('  DESTRUCTOR : ' + nombre)
        else if n = 8 then sl.Add('  FUNCIÓN    : ' + nombre)
        else sl.Add('  PROCEDIMIENTO: ' + nombre);
        if n > 0 then
        begin
          p := Pos('(', s);
          if p > 0 then
          begin
            q := Pos(')', s);
            if q > p then
            begin
              sub := Copy(s, p + 1, q - p - 1);
              part := '';
              maxp := 0;
              r := 1;
              while r <= Length(sub) do
              begin
                if sub[r] = ';' then
                begin
                  if Trim(part) <> '' then
                  begin
                    if maxp = 0 then
                    begin
                      sl.Add('  PARÁMETROS : ' + Trim(part));
                      maxp := 1;
                    end
                    else
                      sl.Add('               ' + Trim(part));
                    part := '';
                  end;
                end
                else
                  part := part + sub[r];
                Inc(r);
              end;
              if Trim(part) <> '' then
              begin
                if maxp = 0 then
                  sl.Add('  PARÁMETROS : ' + Trim(part))
                else
                  sl.Add('               ' + Trim(part));
              end;
            end;
          end;
          if Copy(low, 1, 8) = 'function' then
          begin
            q := Pos('):', s);
            if q > 0 then
              sl.Add('  DEVUELVE   : ' + Trim(Copy(s, q + 2, MaxInt)));
          end;
        end;
        sl.Add('  PROPÓSITO  : ');
        sl.Add('  --------------------------------------------------------- }');
        for i := sl.Count - 1 downto 0 do
          FEditor.Lines.Insert(y - 1, sl[i]);
      finally
        sl.Free;
      end;
    end;
    6: begin
      FEditor.CaretY := 1;
      FEditor.CaretX := 1;
      FEditor.SelText :=
        '{ Desart Pascal IDE' + LineEnding +
        '  Copyright (C) 2026 DESART0115' + LineEnding + LineEnding +
        '  This program is free software: you can redistribute it and/or modify' + LineEnding +
        '  it under the terms of the GNU General Public License as published by' + LineEnding +
        '  the Free Software Foundation, either version 3 of the License, or' + LineEnding +
        '  (at your option) any later version. }' + LineEnding;
    end;
    7: begin
      y := FEditor.CaretY;
      FEditor.Lines.Insert(y - 1,
        '{ ------------------------------------------------------------------ }');
    end;
    8: begin
      if FEditor.SelText <> '' then
        FEditor.SelText := '{$REGION ''Region''}' + LineEnding +
          FEditor.SelText + LineEnding + '{$ENDREGION}'
      else
      begin
        y := FEditor.CaretY;
        FEditor.Lines.Insert(y - 1, '{$REGION ''Region''}');
        FEditor.Lines.Insert(y, '');
        FEditor.Lines.Insert(y + 1, '{$ENDREGION}');
        FEditor.CaretY := y + 1;
        FEditor.CaretX := 1;
      end;
    end;
    9: begin
      y := FEditor.CaretY;
      FEditor.Lines.Insert(y - 1,
        '// TODO (' + FormatDateTime('dd/mm/yyyy', Now) + '): ');
    end;
    10: FEditor.SelText := FormatDateTime('dd/mm/yyyy hh:nn', Now);
    11: begin
      CreateGUID(g);
      guid := GUIDToString(g);
      FEditor.SelText := guid;
    end;
    12: begin
      s := FEditor.SelText;
      if s = '' then s := FEditor.LineText;
      if s = UpperCase(s) then t := LowerCase(s) else t := UpperCase(s);
      if FEditor.SelText <> '' then FEditor.SelText := t
      else FEditor.Lines[FEditor.CaretY - 1] := t;
    end;
    13: begin
      LineasSeleccion(y1, y2);
      sl := TStringList.Create;
      try
        for y := y1 to y2 do sl.Add(FEditor.Lines[y - 1]);
        sl.Sort;
        for y := y1 to y2 do FEditor.Lines[y - 1] := sl[y - y1];
      finally
        sl.Free;
      end;
    end;
    14: begin
      LineasSeleccion(y1, y2);
      maxp := 0;
      for y := y1 to y2 do
      begin
        p := Pos(':=', FEditor.Lines[y - 1]);
        if p > maxp then maxp := p;
      end;
      if maxp > 0 then
        for y := y1 to y2 do
        begin
          s := FEditor.Lines[y - 1];
          p := Pos(':=', s);
          if p > 0 then
          begin
            t := TrimRight(Copy(s, 1, p - 1));
            n := maxp - Length(t);
            if n < 1 then n := 1;
            FEditor.Lines[y - 1] := t + StringOfChar(' ', n) + Copy(s, p, MaxInt);
          end;
        end;
    end;
    15: begin
      y1 := -1;
      for y := 0 to FEditor.Lines.Count - 1 do
        if LowerCase(Trim(FEditor.Lines[y])) = 'uses' then
        begin
          y1 := y;
          Break;
        end;
      if y1 >= 0 then
      begin
        y2 := y1 + 1;
        while (y2 < FEditor.Lines.Count) and (Pos(';', FEditor.Lines[y2]) = 0) do
          Inc(y2);
        if y2 >= FEditor.Lines.Count then y2 := FEditor.Lines.Count - 1;
        sl := TStringList.Create;
        try
          for y := y1 + 1 to y2 - 1 do sl.Add(Trim(FEditor.Lines[y]));
          sl.Sort;
          for y := 0 to sl.Count - 1 do
            FEditor.Lines[y1 + 1 + y] := '  ' + sl[y];
        finally
          sl.Free;
        end;
      end;
    end;
    16: begin
      y := FEditor.CaretY;
      FEditor.Lines.Insert(y - 1, 'try');
      FEditor.Lines.Insert(y, '  ');
      FEditor.Lines.Insert(y + 1, 'finally');
      FEditor.Lines.Insert(y + 2, 'end;');
    end;
    17: begin
      if FEditor.SelText <> '' then
        FEditor.SelText := '{$IFDEF WINDOWS}' + LineEnding + FEditor.SelText +
          LineEnding + '{$ENDIF}'
      else
      begin
        y := FEditor.CaretY;
        FEditor.Lines.Insert(y - 1, '{$IFDEF WINDOWS}');
        FEditor.Lines.Insert(y, '{$ENDIF}');
      end;
    end;
    18: Accion('Marcadores: pendiente de implementar');
    19: begin
      LineasSeleccion(y1, y2);
      for y := y1 to y2 do
        FEditor.Lines[y - 1] := TrimRight(FEditor.Lines[y - 1]);
    end;
    20: begin
      if OpcionBoolIDE('Editor.Comentarios', 'Autocomentarios', True) then
      begin
        t := ComentarFinal('begin', 'abre un bloque de instrucciones');
        s := ComentarFinal('end;', 'cierra el bloque abierto');
      end
      else
      begin
        t := 'begin';
        s := 'end;';
      end;
      if FEditor.SelText <> '' then
        FEditor.SelText := t + LineEnding + '  ' +
          StringReplace(FEditor.SelText, LineEnding, LineEnding + '  ',
            [rfReplaceAll]) + LineEnding + s
      else
      begin
        y := FEditor.CaretY;
        FEditor.Lines[y - 1] := t + LineEnding + '  ' +
          FEditor.Lines[y - 1] + LineEnding + s;
      end;
    end;
    21: begin
      LineasSeleccion(y1, y2);
      sl := TStringList.Create;
      try
        for y := y1 to y2 do sl.Add(FEditor.Lines[y - 1]);
        for i := sl.Count - 1 downto 0 do FEditor.Lines.Insert(y2, sl[i]);
      finally
        sl.Free;
      end;
    end;
  end;
end;

procedure TFormPrincipal.HerramientaFormulario(Idx: Integer);
var
  msg: string;
begin
  if FHoja = nil then Exit;
  if Idx = 20 then
  begin
    DoTabOrderDialog;
    Exit;
  end;
  if EjecutarFormTool(FHoja, Idx, msg) then
  begin
    if msg <> '' then Accion(msg);
    FHoja.Invalidate;
    DoHojaSelChange(nil);
  end
  else if msg <> '' then
    Accion(msg);
end;

procedure TFormPrincipal.HerramientaFormularioViejo(Idx: Integer);
var
  c: TDesComp;
  sel, fw, fh, w, h, i, j, n, k, x, y, gap, totalW, totalH, refW, refH,
    minL, maxR, minT, maxB, tmp: Integer;
  idxs: array of Integer;
  horizontal: Boolean;
  anyUnlocked: Boolean;

  function AnchoDe(ix: Integer): Integer;
  begin
    Result := FHoja.Comps[ix].R.Right - FHoja.Comps[ix].R.Left;
  end;

  function AltoDe(ix: Integer): Integer;
  begin
    Result := FHoja.Comps[ix].R.Bottom - FHoja.Comps[ix].R.Top;
  end;

  procedure Poner(ix, l, t, an, al: Integer);
  var
    cc: TDesComp;
  begin
    cc := FHoja.Comps[ix];
    cc.R := Rect(l, t, l + an, t + al);
    FHoja.Comps[ix] := cc;
    FHoja.SincronizarControl(ix);
  end;

begin
  if FHoja = nil then Exit;

  { alinear la seleccion entre si (izquierda, centro, derecha, arriba, etc.) }
  if (FHoja.SelCount > 1) and (Idx >= 0) and (Idx <= 16) then
  begin
    n := FHoja.SelCount;
    SetLength(idxs, n);
    for i := 0 to n - 1 do idxs[i] := FHoja.SelIndex(i);
    fw := FHoja.FormRect.Right - FHoja.FormRect.Left;
    fh := FHoja.FormRect.Bottom - FHoja.FormRect.Top;
    minL := FHoja.Comps[idxs[0]].R.Left;
    maxR := FHoja.Comps[idxs[0]].R.Right;
    minT := FHoja.Comps[idxs[0]].R.Top;
    maxB := FHoja.Comps[idxs[0]].R.Bottom;
    for i := 1 to n - 1 do
    begin
      if FHoja.Comps[idxs[i]].R.Left < minL then minL := FHoja.Comps[idxs[i]].R.Left;
      if FHoja.Comps[idxs[i]].R.Right > maxR then maxR := FHoja.Comps[idxs[i]].R.Right;
      if FHoja.Comps[idxs[i]].R.Top < minT then minT := FHoja.Comps[idxs[i]].R.Top;
      if FHoja.Comps[idxs[i]].R.Bottom > maxB then maxB := FHoja.Comps[idxs[i]].R.Bottom;
    end;
    for i := 0 to n - 1 do
    begin
      w := AnchoDe(idxs[i]);
      h := AltoDe(idxs[i]);
      case Idx of
        0: Poner(idxs[i], minL, FHoja.Comps[idxs[i]].R.Top, w, h);
        1: Poner(idxs[i], ((minL + maxR) div 2) - (w div 2),
                 FHoja.Comps[idxs[i]].R.Top, w, h);
        2: Poner(idxs[i], maxR - w, FHoja.Comps[idxs[i]].R.Top, w, h);
        3: Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left, minT, w, h);
        4: Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left,
                 ((minT + maxB) div 2) - (h div 2), w, h);
        5: Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left, maxB - h, w, h);
        15: Poner(idxs[i], (fw - w) div 2, FHoja.Comps[idxs[i]].R.Top, w, h);
        16: Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left,
                  ((fh - 22) - h) div 2, w, h);
      end;
    end;
    FHoja.Invalidate;
    DoHojaSelChange(nil);
    Exit;
  end;

  { operaciones con seleccion multiple }
  if (Idx >= 6) and (Idx <= 14) then
  begin
    n := FHoja.SelCount;
    if n < 2 then
    begin
      Accion('Selecciona al menos dos componentes (Ctrl o Shift)');
      Exit;
    end;
    SetLength(idxs, n);
    for i := 0 to n - 1 do idxs[i] := FHoja.SelIndex(i);

    horizontal := True;
    if Idx = 10 then horizontal := False;
    if (Idx = 11) or (Idx = 12) or (Idx = 13) or (Idx = 14) then
    begin
      minL := FHoja.Comps[idxs[0]].R.Left;
      maxR := FHoja.Comps[idxs[0]].R.Right;
      minT := FHoja.Comps[idxs[0]].R.Top;
      maxB := FHoja.Comps[idxs[0]].R.Bottom;
      for i := 1 to n - 1 do
      begin
        if FHoja.Comps[idxs[i]].R.Left < minL then minL := FHoja.Comps[idxs[i]].R.Left;
        if FHoja.Comps[idxs[i]].R.Right > maxR then maxR := FHoja.Comps[idxs[i]].R.Right;
        if FHoja.Comps[idxs[i]].R.Top < minT then minT := FHoja.Comps[idxs[i]].R.Top;
        if FHoja.Comps[idxs[i]].R.Bottom > maxB then maxB := FHoja.Comps[idxs[i]].R.Bottom;
      end;
      horizontal := (maxR - minL) >= (maxB - minT);
    end;

    for i := 0 to n - 2 do
      for j := 0 to n - 2 - i do
        if horizontal then
        begin
          if FHoja.Comps[idxs[j]].R.Left > FHoja.Comps[idxs[j + 1]].R.Left then
          begin tmp := idxs[j]; idxs[j] := idxs[j + 1]; idxs[j + 1] := tmp; end;
        end
        else
        begin
          if FHoja.Comps[idxs[j]].R.Top > FHoja.Comps[idxs[j + 1]].R.Top then
          begin tmp := idxs[j]; idxs[j] := idxs[j + 1]; idxs[j + 1] := tmp; end;
        end;

    case Idx of
      6: begin
        refW := AnchoDe(idxs[n - 1]);
        for i := 0 to n - 1 do
          Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left,
            FHoja.Comps[idxs[i]].R.Top, refW, AltoDe(idxs[i]));
      end;
      7: begin
        refH := AltoDe(idxs[n - 1]);
        for i := 0 to n - 1 do
          Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left,
            FHoja.Comps[idxs[i]].R.Top, AnchoDe(idxs[i]), refH);
      end;
      8: begin
        refW := AnchoDe(idxs[n - 1]);
        refH := AltoDe(idxs[n - 1]);
        for i := 0 to n - 1 do
          Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left,
            FHoja.Comps[idxs[i]].R.Top, refW, refH);
      end;
      9, 10, 11, 14: begin
        if horizontal then
        begin
          minL := FHoja.Comps[idxs[0]].R.Left;
          totalW := 0;
          for i := 0 to n - 1 do Inc(totalW, AnchoDe(idxs[i]));
          if Idx = 14 then gap := 0
          else gap := (FHoja.Comps[idxs[n - 1]].R.Right - minL - totalW) div (n - 1);
          x := minL;
          for i := 0 to n - 1 do
          begin
            Poner(idxs[i], x, FHoja.Comps[idxs[i]].R.Top,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
            x := x + AnchoDe(idxs[i]) + gap;
          end;
        end
        else
        begin
          minT := FHoja.Comps[idxs[0]].R.Top;
          totalH := 0;
          for i := 0 to n - 1 do Inc(totalH, AltoDe(idxs[i]));
          if Idx = 14 then gap := 0
          else gap := (FHoja.Comps[idxs[n - 1]].R.Bottom - minT - totalH) div (n - 1);
          y := minT;
          for i := 0 to n - 1 do
          begin
            Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left, y,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
            y := y + AltoDe(idxs[i]) + gap;
          end;
        end;
      end;
      12, 13: begin
        k := 4;
        if Idx = 13 then k := -4;
        for i := 1 to n - 1 do
          if horizontal then
          begin
            x := FHoja.Comps[idxs[i]].R.Left + k * i;
            if x < 0 then x := 0;
            Poner(idxs[i], x, FHoja.Comps[idxs[i]].R.Top,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
          end
          else
          begin
            y := FHoja.Comps[idxs[i]].R.Top + k * i;
            if y < 0 then y := 0;
            Poner(idxs[i], FHoja.Comps[idxs[i]].R.Left, y,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
          end;
      end;
    end;
    FHoja.Invalidate;
    DoHojaSelChange(nil);
    Exit;
  end;

  if FHoja.SelComp < 0 then
  begin
    Accion('Selecciona un componente en el formulario');
    Exit;
  end;
  sel := FHoja.SelComp;
  c := FHoja.Comps[sel];
  fw := FHoja.FormRect.Right - FHoja.FormRect.Left;
  fh := FHoja.FormRect.Bottom - FHoja.FormRect.Top;
  w := c.R.Right - c.R.Left;
  h := c.R.Bottom - c.R.Top;
  case Idx of
    0: begin c.R.Left := 0; c.R.Right := w; end;
    1: begin c.R.Left := (fw - w) div 2; c.R.Right := c.R.Left + w; end;
    2: begin c.R.Right := fw; c.R.Left := fw - w; end;
    3: begin c.R.Top := 0; c.R.Bottom := h; end;
    4: begin c.R.Top := ((fh - 22) - h) div 2; c.R.Bottom := c.R.Top + h; end;
    5: begin c.R.Bottom := fh - 22; c.R.Top := fh - 22 - h; end;
    15: begin c.R.Left := (fw - w) div 2; c.R.Right := c.R.Left + w; end;
    16: begin c.R.Top := ((fh - 22) - h) div 2; c.R.Bottom := c.R.Top + h; end;
    17: begin FHoja.Comps[sel] := c; FHoja.TraerAlFrente; DoHojaSelChange(nil); Exit; end;
    18: begin FHoja.Comps[sel] := c; FHoja.EnviarAlFondo; DoHojaSelChange(nil); Exit; end;
    19: begin
      if FHoja.SelCount > 1 then
      begin
        n := FHoja.SelCount;
        anyUnlocked := False;
        for i := 0 to n - 1 do
          if not FHoja.Comps[FHoja.SelIndex(i)].Locked then
            anyUnlocked := True;
        for i := 0 to n - 1 do
        begin
          j := FHoja.SelIndex(i);
          c := FHoja.Comps[j];
          c.Locked := anyUnlocked;
          FHoja.Comps[j] := c;
        end;
      end
      else
      begin
        c.Locked := not c.Locked;
        FHoja.Comps[sel] := c;
      end;
      FHoja.Invalidate;
      if anyUnlocked then Accion('Componentes bloqueados')
      else Accion('Componentes desbloqueados');
      DoHojaSelChange(nil);
      Exit;
    end;
    20: begin DoTabOrderDialog; Exit; end;
    21: begin Accion('Orden de creacion: pendiente'); Exit; end;
    22: begin Accion('Opciones de rejilla: pendiente'); Exit; end;
    23: begin Accion('Alinear: pendiente'); Exit; end;
  else
    Accion('Esta herramienta necesita seleccion multiple (pendiente)');
    Exit;
  end;
  FHoja.Comps[sel] := c;
  if c.Control <> nil then
    c.Control.SetBounds(c.R.Left, c.R.Top, c.R.Right - c.R.Left,
      c.R.Bottom - c.R.Top);
  FHoja.Invalidate;
  DoHojaSelChange(nil);
end;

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
  else if s = 'BitBtn' then tipo := 'BitBtn'
  else if s = 'SpeedButton' then tipo := 'SpeedButton'
  else if s = 'StaticText' then tipo := 'StaticText'
  else if s = 'Image' then tipo := 'Image'
  else if s = 'Shape' then tipo := 'Shape'
  else if s = 'Bevel' then tipo := 'Bevel'
  else if s = 'PaintBox' then tipo := 'PaintBox'
  else if s = 'LabeledEdit' then tipo := 'LabeledEdit'
  else if s = 'Splitter' then tipo := 'Splitter'
  else if s = 'TrayIcon' then tipo := 'TrayIcon'
  else if s = 'TrackBar' then tipo := 'TrackBar'
  else if s = 'ProgressBar' then tipo := 'ProgressBar'
  else if s = 'SpinEdit' then tipo := 'SpinEdit'
  else if s = 'FloatSpinEdit' then tipo := 'SpinEdit'
  else if s = 'Notebook' then tipo := 'Notebook'
  else if s = 'MaskEdit' then tipo := 'MaskEdit'
  else if s = 'ScrollBox' then tipo := 'ScrollBox'
  { Common controls }
  else if s = 'PageControl' then tipo := 'PageControl'
  else if s = 'TabControl' then tipo := 'TabControl'
  else if s = 'TreeView' then tipo := 'TreeView'
  else if s = 'ListView' then tipo := 'ListView'
  else if s = 'StatusBar' then tipo := 'StatusBar'
  else if s = 'ToolBar' then tipo := 'ToolBar'
  else if s = 'CoolBar' then tipo := 'ToolBar'
  else if s = 'UpDown' then tipo := 'UpDown'
  else if s = 'HeaderControl' then tipo := 'HeaderControl'
  else if s = 'CoolBar' then tipo := 'CoolBar'
  else if s = 'ControlBar' then tipo := 'ControlBar'
  else if s = 'TabSheet' then tipo := 'TabSheet'
  else if s = 'ToolButton' then tipo := 'ToolButton'
  else if s = 'ImageList' then tipo := 'ImageList'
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
  else if s = 'ColorBox' then tipo := 'ColorBox'
  else if s = 'ColorListBox' then tipo := 'ColorListBox'
  else if s = 'MaskEdit' then tipo := 'MaskEdit'
  else if s = 'ToggleBox' then tipo := 'ToggleBox'
  else if s = 'ScrollBox' then tipo := 'ScrollBox'
  else if s = 'CheckListBox' then tipo := 'CheckListBox'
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

function PaletaSoportada(const S: string): Boolean;
begin
  Result := (S = 'Label') or (S = 'Edit') or (S = 'Memo') or (S = 'Button') or
    (S = 'CheckBox') or (S = 'RadioButton') or (S = 'ListBox') or
    (S = 'ComboBox') or (S = 'ScrollBar') or (S = 'GroupBox') or
    (S = 'RadioGroup') or (S = 'CheckGroup') or (S = 'Panel') or
    (S = 'Frame') or (S = 'BitBtn') or (S = 'SpeedButton') or
    (S = 'StaticText') or (S = 'Image') or (S = 'Shape') or (S = 'Bevel') or
    (S = 'PaintBox') or (S = 'Notebook') or (S = 'LabeledEdit') or
    (S = 'Splitter') or (S = 'TrayIcon') or (S = 'TrackBar') or
    (S = 'ProgressBar') or (S = 'SpinEdit') or (S = 'FloatSpinEdit') or
    (S = 'PageControl') or (S = 'TabControl') or (S = 'TreeView') or
    (S = 'ListView') or (S = 'StatusBar') or (S = 'ToolBar') or
    (S = 'CoolBar') or (S = 'UpDown') or (S = 'HeaderControl') or
    (S = 'ControlBar') or (S = 'TabSheet') or (S = 'ToolButton') or
    (S = 'ImageList') or (S = 'DateTimePicker') or
    (S = 'Calendar') or (S = 'OpenDialog') or (S = 'SaveDialog') or
    (S = 'SelectDirectoryDialog') or (S = 'ColorDialog') or
    (S = 'FontDialog') or (S = 'FindDialog') or (S = 'ReplaceDialog') or
    (S = 'OpenPictureDialog') or (S = 'SavePictureDialog') or
    (S = 'Timer') or (S = 'IdleTimer') or (S = 'ActionList') or
    (S = 'MainMenu') or (S = 'PopupMenu') or (S = 'ValueListEditor') or
    (S = 'StringGrid') or (S = 'DrawGrid') or (S = 'PairSplitter') or
    (S = 'ColorBox') or (S = 'ColorListBox') or (S = 'MaskEdit') or
    (S = 'ToggleBox') or (S = 'ScrollBox') or (S = 'CheckListBox') or
    (S = 'ApplicationProperties') or
    (S = 'TaskDialog');
end;

procedure TFormPrincipal.ReflowPaleta;
var
  i, px: Integer;
begin
  px := 2;
  for i := 0 to High(FCompBtns) do
    if FCompBtns[i].Visible then
    begin
      FCompBtns[i].SetBounds(px, 30, 24, 24);
      Inc(px, 26);
    end;
end;

procedure TFormPrincipal.DoPaletaTab(Sender: TObject);
var
  i: Integer;
  carpeta, ruta, cls, hint: string;
  sl: TStringList;
  sr: TSearchRec;
begin
  for i := 0 to High(FCompBtns) do
  begin
    FCompBtns[i].Visible := False;
    FCompBtns[i].Enabled := False;
    FCompBtns[i].Glyph.Clear;
    FCompBtns[i].Hint := '';
  end;
  FPaletaN := 0;
  if (FPaletaTabs.Indice < 0) or (FPaletaTabs.Indice > High(PALETA_FOLDERS)) then Exit;

  carpeta := IncludeTrailingPathDelimiter(CarpetaIconos) + 'COMPONENTES' +
    PathDelim + PALETA_FOLDERS[FPaletaTabs.Indice];
  if not DirectoryExists(carpeta) then
  begin
    ReflowPaleta;
    Exit;
  end;

  sl := TStringList.Create;
  try
    if FindFirst(IncludeTrailingPathDelimiter(carpeta) + 'bmpT*.bmp',
      faAnyFile, sr) = 0 then
    begin
      repeat
        if (sr.Attr and faDirectory) = 0 then sl.Add(sr.Name);
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
    sl.Sort;
    for i := 0 to sl.Count - 1 do
    begin
      if i > High(FCompBtns) then Break;
      cls := sl[i];
      if LowerCase(Copy(cls, 1, 3)) = 'bmp' then Delete(cls, 1, 3);
      if (Length(cls) > 4) and
         (LowerCase(Copy(cls, Length(cls) - 3, 4)) = '.bmp') then
        SetLength(cls, Length(cls) - 4);
      hint := cls;
      if (hint <> '') and (hint[1] = 'T') then Delete(hint, 1, 1);
      ruta := IncludeTrailingPathDelimiter(carpeta) + sl[i];
      try
        AjustarGlyphTema(FCompBtns[i], ruta);
      except
        FCompBtns[i].Glyph.Clear;
      end;
      FCompBtns[i].Hint := hint;
      FCompBtns[i].ShowHint := True;
      FCompBtns[i].Enabled := PaletaSoportada(hint);
      FCompBtns[i].Visible := True;
      FPaletaN := i + 1;
    end;
  finally
    sl.Free;
  end;
  DoFiltroComp(nil);
  ReflowPaleta;
end;

procedure TFormPrincipal.DoFiltroComp(Sender: TObject);
var
  i: Integer;
  f: string;
begin
  if FFiltroComp = nil then Exit;
  f := LowerCase(Trim(FFiltroComp.Text));
  for i := 0 to FPaletaN - 1 do
    FCompBtns[i].Visible := (f = '') or
      (Pos(f, LowerCase(FCompBtns[i].Hint)) > 0);
  ReflowPaleta;
end;

procedure TFormPrincipal.LimpiarFiltroComp(Sender: TObject);
begin
  if FFiltroComp <> nil then
  begin
    FFiltroComp.Text := '';
    if FFiltroComp.CanFocus then FFiltroComp.SetFocus;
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

procedure TFormPrincipal.NuevoDocumentoDirecto(ConForm: Boolean);
var
  base, nombre, codigo: string;
  n, i, idx: Integer;
  d: TDocumento;
begin
  if ConForm then base := 'Formulario' else base := 'Unidad';
  n := 1;
  for i := 0 to FDocumentos.Count - 1 do
  begin
    d := TDocumento(FDocumentos[i]);
    if (d.Archivo = '') and (Pos(base, d.Nombre) = 1) then Inc(n);
  end;
  if n > 1 then nombre := base + IntToStr(n) else nombre := base;

  if ConForm then
    codigo :=
      'unit ' + nombre + ';' + LineEnding +
      '{$mode objfpc}{$H+}' + LineEnding + LineEnding +
      'interface' + LineEnding + LineEnding +
      'uses' + LineEnding +
      '  Classes, SysUtils, Forms, Controls, StdCtrls;' + LineEnding + LineEnding +
      'type' + LineEnding +
      '  TForm1 = class(TForm)' + LineEnding +
      '  private' + LineEnding +
      '  public' + LineEnding +
      '  end;' + LineEnding + LineEnding +
      'var' + LineEnding +
      '  Form1: TForm1;' + LineEnding + LineEnding +
      'implementation' + LineEnding + LineEnding +
      '{ *.lfm}' + LineEnding + LineEnding +
      'end.' + LineEnding
  else
    codigo :=
      'unit ' + nombre + ';' + LineEnding +
      '{$mode objfpc}{$H+}' + LineEnding + LineEnding +
      'interface' + LineEnding + LineEnding +
      'uses' + LineEnding +
      '  Classes, SysUtils;' + LineEnding + LineEnding +
      'implementation' + LineEnding + LineEnding +
      'end.' + LineEnding;

  idx := NuevoDocumento(ConForm, codigo, nombre, Rect(120, 80, 620, 430));
  if (idx >= 0) and (idx < FDocumentos.Count) then
  begin
    d := TDocumento(FDocumentos[idx]);
    if (d.Hoja <> nil) and ConForm then d.Hoja.Titulo := nombre;
    ActivarDocumento(idx);
    if ConForm then MostrarDocumento(1) else MostrarDocumento(0);
  end;
  if FEstado <> nil then
    FEstado.Poner(4, 'Detalles: ' + nombre + ' creado');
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
  main, lic: string;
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
    lic := Trim(ini.ReadString('Proyecto', 'Licencia', ''));
  finally
    ini.Free;
  end;
  if lic <> '' then
    GuardarOpcionIDE('Editor.Comentarios', 'Licencia del proyecto', lic);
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
  lblNombre, lblDir, lblTipo, lblLic: TLabel;
  edtNombre, edtDir: TEdit;
  cbTipo, cbLic: TComboBox;
  bOk, bCancel: TBotonTema;
  nombre, dirBase, dirProy, rutaProj, rutaMain, codigo, lic: string;
  conForm: Boolean;
  i, r: Integer;
  hayMod: Boolean;
  sl: TStringList;
begin
  f := TForm.CreateNew(Self);
  try
    f.Caption := 'Nuevo proyecto';
    f.BorderStyle := bsDialog;
    f.SetBounds(0, 0, 520, 312);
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

    lblLic := TLabel.Create(f); lblLic.Parent := f; lblLic.Caption := 'Licencia del proyecto:';
    lblLic.SetBounds(18, 182, 200, 20); lblLic.Font.Color := TemaActual.TextoSuave;
    cbLic := TComboBox.Create(f); cbLic.Parent := f; cbLic.SetBounds(18, 204, 240, 24);
    cbLic.Style := csDropDownList;
    cbLic.Items.Add('GPL v3');
    cbLic.Items.Add('LGPL v3');
    cbLic.Items.Add('MIT');
    cbLic.Items.Add('Apache 2.0');
    cbLic.Items.Add('BSD 3-Clause');
    cbLic.Items.Add('Propietaria');
    lic := OpcionIDE('Editor.Comentarios', 'Licencia del proyecto', 'GPL v3');
    i := cbLic.Items.IndexOf(lic);
    if i < 0 then
    begin
      cbLic.Items.Add(lic);
      i := cbLic.Items.Count - 1;
    end;
    cbLic.ItemIndex := i;
    cbLic.Color := TemaActual.PanelAlt; cbLic.Font.Color := TemaActual.Texto;

    bOk := TBotonTema.Create(f); bOk.Parent := f; bOk.Caption := 'Crear'; bOk.SetBounds(308, 238, 90, 30); bOk.OnClick := DoModalOk; bOk.Destacado := True; bOk.Tag := 1;
    bCancel := TBotonTema.Create(f); bCancel.Parent := f; bCancel.Caption := 'Cancelar'; bCancel.SetBounds(408, 238, 90, 30); bCancel.OnClick := DoModalOk; bCancel.Tag := 2;

    if f.ShowModal <> mrOk then Exit;

    lic := Trim(cbLic.Text);
    if lic <> '' then
      GuardarOpcionIDE('Editor.Comentarios', 'Licencia del proyecto', lic);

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
        sl.Add('{$mode objfpc}{$H+}');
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
        sl.Add('{$mode objfpc}{$H+}');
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
        sl.Add('{$mode objfpc}{$H+}');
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

procedure TFormPrincipal.DoCerrarResp(Sender: TObject);
begin
  if Sender is TControl then
    TForm(TControl(Sender).Parent).ModalResult :=
      TModalResult(TControl(Sender).Tag);
end;

function TFormPrincipal.PreguntarGuardarSalir: TModalResult;
var
  f: TForm;
  lbl: TLabel;
  bG, bN, bC: TBotonTema;
begin
  Result := mrCancel;
  f := TForm.CreateNew(nil);
  try
    f.Caption := 'Desart';
    f.BorderStyle := bsDialog;
    f.Position := poScreenCenter;
    f.ClientWidth := 470;
    f.ClientHeight := 150;
    f.Color := TemaActual.Panel;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;
    f.Font.Color := TemaActual.Texto;

    lbl := TLabel.Create(f);
    lbl.Parent := f;
    lbl.AutoSize := False;
    lbl.WordWrap := True;
    lbl.Transparent := True;
    lbl.SetBounds(18, 16, 434, 60);
    lbl.Caption := 'Hay archivos con cambios sin guardar.' + LineEnding +
      '¿Desea guardarlos antes de salir?';
    lbl.Font.Color := TemaActual.Texto;

    bG := TBotonTema.Create(f);
    bG.Parent := f;
    bG.Caption := 'Guardar';
    bG.Destacado := True;
    bG.SetBounds(140, 96, 100, 30);
    bG.Tag := Ord(mrYes);
    bG.OnClick := DoCerrarResp;

    bN := TBotonTema.Create(f);
    bN.Parent := f;
    bN.Caption := 'No guardar';
    bN.SetBounds(246, 96, 100, 30);
    bN.Tag := Ord(mrNo);
    bN.OnClick := DoCerrarResp;

    bC := TBotonTema.Create(f);
    bC.Parent := f;
    bC.Caption := 'Cancelar';
    bC.SetBounds(352, 96, 100, 30);
    bC.Tag := Ord(mrCancel);
    bC.OnClick := DoCerrarResp;

    f.ShowModal;
    Result := f.ModalResult;
  finally
    f.Free;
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
    resp := PreguntarGuardarSalir;
    if resp = mrCancel then
    begin
      Action := caNone;
      Exit;
    end;
    if resp = mrYes then
    begin
      GuardarTodos;
      { si aun quedan modificados no cerramos }
      for i := 0 to FDocumentos.Count - 1 do
        if TDocumento(FDocumentos[i]).Modificado then
        begin
          Action := caNone;
          Exit;
        end;
    end;
    { mrNo: se cierra sin guardar }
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
    ini.WriteString('Proyecto', 'Licencia',
      OpcionIDE('Editor.Comentarios', 'Licencia del proyecto', 'GPL v3'));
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
      if (c = FInspector) or (c = FEventosLista) or (c = FHerramientasPanel) then
        c.Visible := False;
    end;
    if nombre = 'Propiedades' then
    begin
      if FInspector <> nil then begin FInspector.Parent := Z.Contenido; FInspector.Visible := True; end;
    end
    else if nombre = 'Eventos' then
    begin
      if FEventosLista <> nil then begin FEventosLista.Parent := Z.Contenido; FEventosLista.Visible := True; end;
    end
    else if nombre = 'Herramientas' then
    begin
      if FHerramientasPanel <> nil then
      begin
        FHerramientasPanel.Parent := Z.Contenido;
        FHerramientasPanel.Visible := True;
      end;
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
  if (FEstado <> nil) and (FHoja <> nil) then
  begin
    if FHoja.SelCount > 1 then
      FEstado.Poner(4, IntToStr(FHoja.SelCount) + ' componentes seleccionados')
    else if (FHoja.SelComp >= 0) and (FHoja.SelComp < FHoja.CompCount) then
      FEstado.Poner(4, 'Componente: ' + FHoja.Comps[FHoja.SelComp].Nombre)
    else
      FEstado.Poner(4, 'Formulario: ' + FHoja.Titulo);
  end;
  FCtxLbl.Visible := (FDoc = 1) and (FHoja <> nil) and (FHoja.SelComp < 0);
  RefrescarInspectorLateral;
end;

const
  CURSORES: array[0..16] of string = (
    'crDefault', 'crArrow', 'crCross', 'crIBeam', 'crSize', 'crSizeNESW',
    'crSizeNS', 'crSizeNWSE', 'crSizeWE', 'crHandPoint', 'crHourGlass',
    'crDrag', 'crNo', 'crAppStart', 'crHelp', 'crMultiDrag', 'crSQLWait');

  MODALRESULTADOS: array[0..11] of string = (
    'mrNone', 'mrOk', 'mrCancel', 'mrAbort', 'mrRetry', 'mrIgnore', 'mrYes',
    'mrNo', 'mrAll', 'mrNoToAll', 'mrYesToAll', 'mrClose');

  EVENTOS_FORM: array[0..11] of string = (
    'OnActivate', 'OnClose', 'OnCloseQuery', 'OnCreate', 'OnDeactivate',
    'OnDestroy', 'OnHide', 'OnResize', 'OnShow', 'OnPaint', 'OnKeyDown',
    'OnKeyPress');

function CursorToString(C: TCursor): string;
begin
  if C = crDefault then Result := 'crDefault'
  else if C = crArrow then Result := 'crArrow'
  else if C = crCross then Result := 'crCross'
  else if C = crIBeam then Result := 'crIBeam'
  else if C = crSize then Result := 'crSize'
  else if C = crSizeNESW then Result := 'crSizeNESW'
  else if C = crSizeNS then Result := 'crSizeNS'
  else if C = crSizeNWSE then Result := 'crSizeNWSE'
  else if C = crSizeWE then Result := 'crSizeWE'
  else if C = crHandPoint then Result := 'crHandPoint'
  else if C = crHourGlass then Result := 'crHourGlass'
  else if C = crDrag then Result := 'crDrag'
  else if C = crNo then Result := 'crNo'
  else if C = crAppStart then Result := 'crAppStart'
  else if C = crHelp then Result := 'crHelp'
  else if C = crMultiDrag then Result := 'crMultiDrag'
  else if C = crSQLWait then Result := 'crSQLWait'
  else Result := IntToStr(C);
end;

function StringToCursor(const S: string): TCursor;
var
  i: Integer;
  t: string;
begin
  t := LowerCase(Trim(S));
  for i := 0 to High(CURSORES) do
    if LowerCase(CURSORES[i]) = t then
    begin
      case i of
        0: Result := crDefault;   1: Result := crArrow;
        2: Result := crCross;     3: Result := crIBeam;
        4: Result := crSize;      5: Result := crSizeNESW;
        6: Result := crSizeNS;    7: Result := crSizeNWSE;
        8: Result := crSizeWE;    9: Result := crHandPoint;
        10: Result := crHourGlass; 11: Result := crDrag;
        12: Result := crNo;       13: Result := crAppStart;
        14: Result := crHelp;     15: Result := crMultiDrag;
      else Result := crSQLWait;
      end;
      Exit;
    end;
  Result := TCursor(StrToIntDef(Trim(S), 0));
end;

function CompareTabOrder(List: TStringList; Index1, Index2: Integer): Integer;
begin
  Result := CompareText(List[Index1], List[Index2]);
end;

procedure TFormPrincipal.RefrescarInspectorLateral;

  function TieneEstilo(F: TFont; const Flag: string): Boolean;
  begin
    if Flag = 'fsBold' then Result := fsBold in F.Style
    else if Flag = 'fsItalic' then Result := fsItalic in F.Style
    else if Flag = 'fsStrikeOut' then Result := fsStrikeOut in F.Style
    else if Flag = 'fsUnderline' then Result := fsUnderline in F.Style
    else Result := False;
  end;

  function AddEstilo(const Nombre, Flag: string; F: TFont; PI: PPropInfo): TInspectorItem;
  begin
    Result := FInspector.AgregarPropiedad(Nombre, BoolToStr(TieneEstilo(F, Flag), True),
      ieBool, F, PI, DescripcionPropiedad('Font.' + Nombre), 3, False);
    Result.RTTINombre := 'Style';
    Result.Aux := Flag;
  end;

  procedure AgregarFuente(F: TFont);
  var
    p2: PPropInfo;
    sty: TInspectorItem;
  begin
    if F = nil then Exit;
    p2 := GetPropInfo(F, 'Color');
    if p2 <> nil then
    begin
      sty := FInspector.AgregarPropiedad('Color', ValorPropiedad(F, p2), ieColor, F, p2,
        DescripcionPropiedad('Font.Color'), 2, False);
      sty.ColorVal := F.Color;
    end;
    p2 := GetPropInfo(F, 'Name');
    if p2 <> nil then
    begin
      sty := FInspector.AgregarPropiedad('Name', ValorPropiedad(F, p2), ieEnum, F, p2,
        DescripcionPropiedad('Font.Name'), 2, False);
      LlenarOpciones(sty, F, p2);
    end;
    p2 := GetPropInfo(F, 'Pitch');
    if p2 <> nil then
    begin
      sty := FInspector.AgregarPropiedad('Pitch', ValorPropiedad(F, p2), ieEnum, F, p2,
        DescripcionPropiedad('Font.Pitch'), 2, False);
      LlenarOpciones(sty, F, p2);
    end;
    p2 := GetPropInfo(F, 'Quality');
    if p2 <> nil then
    begin
      sty := FInspector.AgregarPropiedad('Quality', ValorPropiedad(F, p2), ieEnum, F, p2,
        DescripcionPropiedad('Font.Quality'), 2, False);
      LlenarOpciones(sty, F, p2);
    end;
    p2 := GetPropInfo(F, 'Size');
    if p2 <> nil then
    begin
      sty := FInspector.AgregarPropiedad('Size', ValorPropiedad(F, p2), ieEntero, F, p2,
        DescripcionPropiedad('Font.Size'), 2, False);
      sty.Min := 1;
      sty.Max := 300;
    end;
    p2 := GetPropInfo(F, 'Style');
    if p2 <> nil then
    begin
      sty := FInspector.AgregarPropiedad('Style', ValorPropiedad(F, p2), ieSoloLectura, F, p2,
        DescripcionPropiedad('Font.Style'), 2, False);
      sty.RTTINombre := 'Style';
      AddEstilo('Bold', 'fsBold', F, p2);
      AddEstilo('Italic', 'fsItalic', F, p2);
      AddEstilo('StrikeOut', 'fsStrikeOut', F, p2);
      AddEstilo('Underline', 'fsUnderline', F, p2);
    end;
  end;

var
  c: TDesComp;
  obj: TObject;
  P: PPropInfo;
  pl: PPropList;
  n, i, j: Integer;
  lista: TStringList;
  key, g, grupoAct, nm, tn: string;
  it: TInspectorItem;
  handlers: TStringList;
  sel: Integer;
begin
  if FInspector = nil then Exit;
  FActualizandoInspector := True;
  try
    FInspector.Limpiar;
    if FEventosLista <> nil then FEventosLista.Limpiar;

    sel := -1;
    if FHoja <> nil then sel := FHoja.SelComp;

    if (FHoja <> nil) and (sel >= 0) and (sel < FHoja.CompCount) then
    begin
      c := FHoja.Comps[sel];
      obj := c.Control;

      if (obj <> nil) and (c.Tipo <> 'MainMenu') and (c.Tipo <> 'PopupMenu') then
      begin
        { ---- propiedades reales por RTTI, agrupadas y ordenadas ---- }
        lista := TStringList.Create;
        try
          lista.Sorted := True;
          lista.Duplicates := dupAccept;
          n := GetPropList(obj.ClassInfo, tkAny, nil);
          if n > 0 then
          begin
            GetMem(pl, n * SizeOf(PPropInfo));
            try
              GetPropList(obj.ClassInfo, tkAny, pl);
              for i := 0 to n - 1 do
              begin
                P := pl^[i];
                if P^.PropType^.Kind = tkMethod then Continue;
                nm := P^.Name;
                g := GrupoDePropiedad(nm);
                lista.AddObject(g + #1 + nm, TObject(P));
              end;
            finally
              FreeMem(pl);
            end;
          end;
          { metodos publicos utiles (informativos, solo lectura) }
          lista.AddObject('Metodos' + #1 + 'BringToFront', nil);
          lista.AddObject('Metodos' + #1 + 'Click', nil);
          lista.AddObject('Metodos' + #1 + 'Hide', nil);
          lista.AddObject('Metodos' + #1 + 'Invalidate', nil);
          lista.AddObject('Metodos' + #1 + 'Repaint', nil);
          lista.AddObject('Metodos' + #1 + 'SendToBack', nil);
          lista.AddObject('Metodos' + #1 + 'SetFocus', nil);
          lista.AddObject('Metodos' + #1 + 'Show', nil);

          grupoAct := '';
          for i := 0 to lista.Count - 1 do
          begin
            key := lista[i];
            g := Copy(key, 1, Pos(#1, key) - 1);
            nm := Copy(key, Pos(#1, key) + 1, MaxInt);
            if g <> grupoAct then
            begin
              grupoAct := g;
              FInspector.AgregarGrupo(g, 'Grupo de propiedades: ' + g, 1, True);
            end;
            if lista.Objects[i] = nil then
            begin
              FInspector.AgregarPropiedad(nm, '(metodo)', ieSoloLectura, nil, nil,
                DescripcionPropiedad(nm), 1, False);
              Continue;
            end;
            P := PPropInfo(lista.Objects[i]);
            it := FInspector.AgregarPropiedad(nm, ValorPropiedad(obj, P),
              EditorDePropiedad(obj, P), obj, P, DescripcionPropiedad(nm), 1, False);
            LlenarOpciones(it, obj, P);
            if nm = 'TabOrder' then it.Valor := IntToStr(c.TabOrder);
            tn := P^.PropType^.Name;
            if it.Editor in [ieFuente, ieObjeto, ieStrings, ieColor] then it.ConBoton := True;
            if (tn = 'TColor') or (tn = 'TGraphicsColor') then
              it.ColorVal := TColor(GetOrdProp(obj, P));
            if (nm = 'Font') and (it.Editor = ieFuente) then
            begin
              it.Obj := GetObjectProp(obj, P);
              if it.Obj is TFont then
              begin
                it.Valor := TFont(it.Obj).Name + ', ' + IntToStr(TFont(it.Obj).Size);
                AgregarFuente(TFont(it.Obj));
              end;
            end;
          end;
        finally
          lista.Free;
        end;
      end
      else if (c.Tipo = 'MainMenu') or (c.Tipo = 'PopupMenu') then
      begin
        FInspector.AgregarGrupo('Apariencia', 'Propiedades del menu', 1, True);
        FInspector.AgregarPropiedad('Name', c.Nombre, ieTexto, nil, nil,
          DescripcionPropiedad('Name'), 1, False);
        it := FInspector.AgregarPropiedad('Items', c.Items, ieStrings, nil, nil,
          DescripcionPropiedad('Items'), 1, False);
        it.ConBoton := True;
        FInspector.AgregarGrupo('Comportamiento', 'Comportamiento del menu', 1, True);
        if c.Tipo = 'PopupMenu' then
          FInspector.AgregarPropiedad('AutoPopup', BoolToStr(c.Enabled, True), ieBool, nil, nil,
            DescripcionPropiedad('AutoPopup'), 1, False);
        FInspector.AgregarGrupo('Varios', 'Otros datos', 1, True);
        FInspector.AgregarPropiedad('Tipo', c.Tipo, ieSoloLectura, nil, nil,
          'Tipo de componente del disenador.', 1, False);
      end
      else
      begin
        FInspector.AgregarGrupo('Varios', 'Propiedades del componente', 1, True);
        FInspector.AgregarPropiedad('Name', c.Nombre, ieTexto, nil, nil,
          DescripcionPropiedad('Name'), 1, False);
        FInspector.AgregarPropiedad('Tipo', c.Tipo, ieSoloLectura, nil, nil,
          'Tipo de componente del disenador.', 1, False);
        FInspector.AgregarPropiedad('Caption', c.Caption, ieStrings, nil, nil,
          DescripcionPropiedad('Caption'), 1, False);
        FInspector.AgregarPropiedad('Left', IntToStr(c.R.Left), ieEntero, nil, nil,
          DescripcionPropiedad('Left'), 1, False);
        FInspector.AgregarPropiedad('Top', IntToStr(c.R.Top), ieEntero, nil, nil,
          DescripcionPropiedad('Top'), 1, False);
        FInspector.AgregarPropiedad('Width', IntToStr(c.R.Right - c.R.Left), ieEntero, nil, nil,
          DescripcionPropiedad('Width'), 1, False);
        FInspector.AgregarPropiedad('Height', IntToStr(c.R.Bottom - c.R.Top), ieEntero, nil, nil,
          DescripcionPropiedad('Height'), 1, False);
      end;
    end
    else if FHoja <> nil then
    begin
      { formulario }
      FInspector.AgregarGrupo('Apariencia', 'Aspecto del formulario', 1, True);
      it := FInspector.AgregarPropiedad('Caption', FHoja.Titulo, ieTexto, nil, nil,
        DescripcionPropiedad('Form.Caption'), 1, False);
      it.RTTINombre := 'Caption';
      FInspector.AgregarGrupo('Diseno', 'Tamano y posicion del formulario', 1, True);
      it := FInspector.AgregarPropiedad('Left', IntToStr(FColocRect.Left), ieEntero, nil, nil,
        DescripcionPropiedad('Left'), 1, False); it.RTTINombre := 'Left';
      it := FInspector.AgregarPropiedad('Top', IntToStr(FColocRect.Top), ieEntero, nil, nil,
        DescripcionPropiedad('Top'), 1, False); it.RTTINombre := 'Top';
      it := FInspector.AgregarPropiedad('Width', IntToStr(FColocRect.Right - FColocRect.Left), ieEntero, nil, nil,
        DescripcionPropiedad('Width'), 1, False); it.RTTINombre := 'Width';
      it := FInspector.AgregarPropiedad('Height', IntToStr(FColocRect.Bottom - FColocRect.Top), ieEntero, nil, nil,
        DescripcionPropiedad('Height'), 1, False); it.RTTINombre := 'Height';
      FInspector.AgregarGrupo('Varios', 'Datos del formulario', 1, True);
      FInspector.AgregarPropiedad('Name', 'Form1', ieSoloLectura, nil, nil,
        'Nombre de la clase del formulario.', 1, False);
      FInspector.AgregarPropiedad('Type', 'TForm', ieSoloLectura, nil, nil,
        'Tipo del formulario.', 1, False);
      it := FInspector.AgregarPropiedad('Lado no visuales', FHoja.LadoNoVisualStr,
        ieTexto, nil, nil,
        'Posicion de los iconos no visuales: Abajo, Arriba, Izquierda o Derecha.', 1, False);
      it.RTTINombre := 'NoVisualSide';
    end
    else
    begin
      FInspector.AgregarGrupo('Varios', 'Sin seleccion', 1, True);
      FInspector.AgregarPropiedad('(sin seleccion)', '', ieSoloLectura, nil, nil,
        'Selecciona un componente en el disenador para ver sus propiedades.', 1, False);
    end;

    FInspector.Finalizar;

    { ---------------- pestana de eventos ---------------- }
    if FEventosLista <> nil then
    begin
      handlers := ListaHandlers;
      try
        if (FHoja <> nil) and (sel >= 0) and (sel < FHoja.CompCount) and
           (FHoja.Comps[sel].Control <> nil) then
        begin
          obj := FHoja.Comps[sel].Control;
          lista := TStringList.Create;
          try
            lista.Sorted := True;
            lista.Duplicates := dupAccept;
            n := GetPropList(obj.ClassInfo, tkAny, nil);
            if n > 0 then
            begin
              GetMem(pl, n * SizeOf(PPropInfo));
              try
                GetPropList(obj.ClassInfo, tkAny, pl);
                for i := 0 to n - 1 do
                begin
                  P := pl^[i];
                  if P^.PropType^.Kind <> tkMethod then Continue;
                  lista.AddObject(GrupoDeEvento(P^.Name) + #1 + P^.Name, TObject(P));
                end;
              finally
                FreeMem(pl);
              end;
            end;
            grupoAct := '';
            for i := 0 to lista.Count - 1 do
            begin
              key := lista[i];
              g := Copy(key, 1, Pos(#1, key) - 1);
              nm := Copy(key, Pos(#1, key) + 1, MaxInt);
              if g <> grupoAct then
              begin
                grupoAct := g;
                FEventosLista.AgregarGrupo(g, 'Grupo de eventos: ' + g, 1, True);
              end;
              it := FEventosLista.AgregarPropiedad(nm, '', ieEvento, obj,
                PPropInfo(lista.Objects[i]), DescripcionPropiedad(nm), 1, False);
              it.ConBoton := True;
              for j := 0 to handlers.Count - 1 do it.Opciones.Add(handlers[j]);
              key := FHoja.Comps[sel].Nombre + '.' + nm;
              it.Valor := FEventosAsignados.Values[key];
              if (it.Valor = '') and (Pos('On', nm) = 1) then
              begin
                key := FHoja.Comps[sel].Nombre + Copy(nm, 3, MaxInt);
                if handlers.IndexOf(key) >= 0 then it.Valor := key;
              end;
            end;
          finally
            lista.Free;
          end;
        end
        else if FHoja <> nil then
        begin
          FEventosLista.AgregarGrupo('Formulario', 'Eventos del formulario', 1, True);
          for j := 0 to High(EVENTOS_FORM) do
          begin
            nm := EVENTOS_FORM[j];
            it := FEventosLista.AgregarPropiedad(nm, '', ieEvento, nil, nil,
              DescripcionPropiedad(nm), 1, False);
            it.ConBoton := True;
            for i := 0 to handlers.Count - 1 do it.Opciones.Add(handlers[i]);
            it.Valor := FEventosAsignados.Values['Form.' + nm];
          end;
        end
        else
        begin
          FEventosLista.AgregarGrupo('Varios', 'Sin seleccion', 1, True);
          FEventosLista.AgregarPropiedad('(sin seleccion)', '', ieSoloLectura, nil, nil,
            'Selecciona un componente para ver sus eventos.', 1, False);
        end;
        FEventosLista.Finalizar;
      finally
        handlers.Free;
      end;
    end;
  finally
    FActualizandoInspector := False;
  end;
end;

function TFormPrincipal.GrupoDePropiedad(const N: string): string;
begin
  if N = 'Action' then Result := 'Accion'
  else if (N = 'Align') or (N = 'AutoSize') or (N = 'Anchors') or
    (Copy(N, 1, 10) = 'AnchorSide') or (N = 'BorderSpacing') or
    (N = 'Constraints') or (N = 'Height') or (N = 'Left') or (N = 'Top') or
    (N = 'Width') or (N = 'AlignWithMargins') then Result := 'Diseno'
  else if (N = 'Cancel') or (N = 'Default') or (N = 'Enabled') or
    (N = 'ModalResult') or (N = 'TabOrder') or (N = 'TabStop') or
    (N = 'Visible') or (N = 'ReadOnly') or (N = 'MaxLength') or
    (N = 'WordWrap') or (N = 'Transparent') or (N = 'Checked') or
    (N = 'AutoPopup') or (N = 'AutoSelect') then Result := 'Comportamiento'
  else if (N = 'Caption') or (N = 'Color') or (N = 'Font') or
    (N = 'ParentFont') or (N = 'Text') or (N = 'TextHint') or
    (N = 'Lines') or (N = 'Items') or (N = 'Alignment') then
    Result := 'Apariencia'
  else if (N = 'Cursor') or (N = 'HelpContext') or (N = 'HelpKeyword') or
    (N = 'HelpType') or (N = 'Hint') or (N = 'ParentShowHint') or
    (N = 'ShowHint') then Result := 'Ayuda'
  else if (N = 'DragCursor') or (N = 'DragKind') or (N = 'DragMode') then
    Result := 'Arrastrar y soltar'
  else Result := 'Varios';
end;

function TFormPrincipal.GrupoDeEvento(const N: string): string;
begin
  if (N = 'OnClick') or (N = 'OnContextPopup') or (N = 'OnDblClick') then
    Result := 'Accion'
  else if (N = 'OnDragDrop') or (N = 'OnDragOver') or (N = 'OnEndDrag') or
    (N = 'OnStartDrag') then Result := 'Arrastrar y soltar'
  else if (N = 'OnEnter') or (N = 'OnExit') then Result := 'Enfoque'
  else if (N = 'OnKeyDown') or (N = 'OnKeyPress') or (N = 'OnKeyUp') or
    (N = 'OnUTF8KeyPress') then Result := 'Teclado'
  else if (N = 'OnMouseDown') or (N = 'OnMouseEnter') or (N = 'OnMouseLeave') or
    (N = 'OnMouseMove') or (N = 'OnMouseUp') or (N = 'OnMouseWheel') or
    (N = 'OnMouseWheelDown') or (N = 'OnMouseWheelUp') then Result := 'Raton'
  else Result := 'Varios';
end;

function TFormPrincipal.DescripcionPropiedad(const N: string): string;
begin
  if N = 'Action' then Result := 'Accion asociada al componente.'
  else if N = 'Align' then Result := 'Alineacion del componente respecto a su contenedor.'
  else if N = 'Anchors' then Result := 'Lados del contenedor a los que se ancla el componente al cambiar de tamano.'
  else if N = 'AutoSize' then Result := 'Ajusta automaticamente el tamano al contenido.'
  else if N = 'BiDiMode' then Result := 'Modo de escritura de derecha a izquierda.'
  else if N = 'BorderSpacing' then Result := 'Margenes internos entre el borde y el contenido.'
  else if N = 'Cancel' then Result := 'Si es True, el boton se activa con la tecla Escape.'
  else if N = 'Caption' then Result := 'Texto que muestra el componente. Admite varias lineas.'
  else if N = 'Color' then Result := 'Color de fondo del componente. Se elige con el selector de color (Hex/RGB/HSV).'
  else if N = 'Constraints' then Result := 'Restricciones de tamano minimo y maximo.'
  else if N = 'Cursor' then Result := 'Forma del puntero del raton sobre el componente.'
  else if N = 'Default' then Result := 'Si es True, el boton se activa con Intro.'
  else if N = 'DoubleBuffered' then Result := 'Evita parpadeos al repintar.'
  else if N = 'DragCursor' then Result := 'Puntero que se muestra mientras se arrastra.'
  else if N = 'DragKind' then Result := 'Indica si el componente se arrastra o se acopla.'
  else if N = 'DragMode' then Result := 'Forma de iniciar el arrastre.'
  else if N = 'Enabled' then Result := 'Permite o bloquea la interaccion con el componente.'
  else if N = 'Font' then Result := 'Fuente del texto (nombre, tamano, estilo y color). Despliega para editar sus subpropiedades.'
  else if N = 'Font.Color' then Result := 'Color del texto de la fuente.'
  else if N = 'Font.Name' then Result := 'Nombre de la fuente.'
  else if N = 'Font.Size' then Result := 'Tamano de la fuente en puntos.'
  else if N = 'Font.Style' then Result := 'Estilo de la fuente. Despliega para marcar Negrita, Cursiva, etc.'
  else if N = 'Font.Bold' then Result := 'Activa o desactiva la negrita.'
  else if N = 'Font.Italic' then Result := 'Activa o desactiva la cursiva.'
  else if N = 'Font.StrikeOut' then Result := 'Activa o desactiva el texto tachado.'
  else if N = 'Font.Underline' then Result := 'Activa o desactiva el subrayado.'
  else if N = 'Height' then Result := 'Altura del componente en pixels.'
  else if N = 'HelpContext' then Result := 'Numero de contexto de la ayuda.'
  else if N = 'HelpKeyword' then Result := 'Palabra clave de la ayuda.'
  else if N = 'HelpType' then Result := 'Indica si la ayuda se busca por contexto o por palabra clave.'
  else if N = 'Hint' then Result := 'Texto de ayuda que aparece al pasar el raton. Admite varias lineas.'
  else if N = 'Left' then Result := 'Posicion horizontal respecto al contenedor.'
  else if N = 'ModalResult' then Result := 'Resultado que devuelve el formulario al pulsar el boton.'
  else if N = 'Name' then Result := 'Nombre del componente dentro del formulario.'
  else if N = 'ParentFont' then Result := 'Usa la fuente del contenedor.'
  else if N = 'ParentShowHint' then Result := 'Usa la visibilidad de ayuda del contenedor.'
  else if N = 'ParentBiDiMode' then Result := 'Usa el modo de escritura del contenedor.'
  else if N = 'ParentDoubleBuffered' then Result := 'Usa el doble buffer del contenedor.'
  else if N = 'PopupMenu' then Result := 'Menu contextual que se muestra con el boton derecho.'
  else if N = 'ShowHint' then Result := 'Muestra el Hint al pasar el raton.'
  else if N = 'TabOrder' then Result := 'Orden de tabulacion. Abre una ventana para reordenar los controles.'
  else if N = 'TabStop' then Result := 'Permite que el componente reciba el foco con Tab.'
  else if N = 'Tag' then Result := 'Valor entero libre para uso de la aplicacion.'
  else if N = 'Top' then Result := 'Posicion vertical respecto al contenedor.'
  else if N = 'Visible' then Result := 'Muestra u oculta el componente.'
  else if N = 'Width' then Result := 'Anchura del componente en pixels.'
  else if N = 'Text' then Result := 'Texto editable del control. Admite varias lineas.'
  else if N = 'TextHint' then Result := 'Texto de ayuda que se muestra cuando el campo esta vacio.'
  else if N = 'Items' then Result := 'Elementos del componente, uno por linea.'
  else if N = 'Form.Caption' then Result := 'Titulo del formulario.'
  else if N = 'OnClick' then Result := 'Ocurre al hacer clic sobre el componente.'
  else if N = 'OnDblClick' then Result := 'Ocurre al hacer doble clic.'
  else if N = 'OnContextPopup' then Result := 'Ocurre al solicitar el menu contextual.'
  else if N = 'OnEnter' then Result := 'Ocurre al recibir el foco.'
  else if N = 'OnExit' then Result := 'Ocurre al perder el foco.'
  else if N = 'OnCreate' then Result := 'Ocurre al crear el formulario.'
  else if N = 'OnDestroy' then Result := 'Ocurre al destruir el formulario.'
  else if N = 'OnClose' then Result := 'Ocurre al cerrar el formulario.'
  else if N = 'OnShow' then Result := 'Ocurre al mostrar el formulario.'
  else if N = 'OnHide' then Result := 'Ocurre al ocultar el formulario.'
  else if N = 'OnResize' then Result := 'Ocurre al cambiar de tamano.'
  else if N = 'OnKeyDown' then Result := 'Ocurre al pulsar una tecla.'
  else if N = 'OnKeyUp' then Result := 'Ocurre al soltar una tecla.'
  else if N = 'OnKeyPress' then Result := 'Ocurre al pulsar una tecla de caracter.'
  else if N = 'OnUTF8KeyPress' then Result := 'Ocurre al pulsar una tecla UTF-8.'
  else if N = 'OnMouseDown' then Result := 'Ocurre al pulsar un boton del raton.'
  else if N = 'OnMouseUp' then Result := 'Ocurre al soltar un boton del raton.'
  else if N = 'OnMouseMove' then Result := 'Ocurre al mover el raton.'
  else if N = 'OnMouseEnter' then Result := 'Ocurre al entrar el puntero en el componente.'
  else if N = 'OnMouseLeave' then Result := 'Ocurre al salir el puntero del componente.'
  else if N = 'OnMouseWheel' then Result := 'Ocurre al girar la rueda del raton.'
  else if N = 'OnMouseWheelUp' then Result := 'Ocurre al girar la rueda hacia arriba.'
  else if N = 'OnMouseWheelDown' then Result := 'Ocurre al girar la rueda hacia abajo.'
  else if N = 'OnDragDrop' then Result := 'Ocurre al soltar un objeto arrastrado.'
  else if N = 'OnDragOver' then Result := 'Ocurre mientras se arrastra sobre el componente.'
  else if N = 'OnEndDrag' then Result := 'Ocurre al terminar un arrastre.'
  else if N = 'OnStartDrag' then Result := 'Ocurre al iniciar un arrastre.'
  else if N = 'OnChangeBounds' then Result := 'Ocurre al cambiar posicion o tamano.'
  else if N = 'OnChange' then Result := 'Ocurre al cambiar el contenido.'
  else if N = 'Click' then Result := 'Metodo: simula una pulsacion del componente.'
  else if N = 'SetFocus' then Result := 'Metodo: da el foco al componente.'
  else if N = 'BringToFront' then Result := 'Metodo: coloca el componente delante del resto.'
  else if N = 'SendToBack' then Result := 'Metodo: coloca el componente detras del resto.'
  else if (N = 'Show') or (N = 'Hide') or (N = 'Invalidate') or (N = 'Repaint') then
    Result := 'Metodo del componente.'
  else if N = 'Tipo' then Result := 'Tipo de componente del disenador.'
  else Result := 'Propiedad ' + N + '.';
end;

function TFormPrincipal.EditorDePropiedad(Obj: TObject; P: PPropInfo): TInspectorEditor;
var
  tn: string;
begin
  Result := ieTexto;
  if P = nil then Exit;
  tn := P^.PropType^.Name;
  case P^.PropType^.Kind of
    tkBool: Result := ieBool;
    tkEnumeration: Result := ieEnum;
    tkInteger, tkInt64, tkQWord:
      begin
        if (tn = 'TColor') or (tn = 'TGraphicsColor') then Result := ieColor
        else if (tn = 'TCursor') or (tn = 'TModalResult') then Result := ieEnum
        else if P^.Name = 'TabOrder' then Result := ieObjeto
        else Result := ieEntero;
      end;
    tkFloat: Result := ieTexto;
    tkSet: Result := ieTexto;
    tkClass:
      if tn = 'TFont' then Result := ieFuente
      else Result := ieObjeto;
    tkSString, tkLString, tkAString, tkUString, tkWString:
      if (P^.Name = 'Name') and (Obj is TFont) then Result := ieEnum
      else if (P^.Name = 'Caption') or (P^.Name = 'Hint') or (P^.Name = 'Text') or
         (P^.Name = 'Lines') or (P^.Name = 'Items') then Result := ieStrings
      else Result := ieTexto;
    tkMethod: Result := ieEvento;
  end;
end;

function TFormPrincipal.ValorPropiedad(Obj: TObject; P: PPropInfo): string;
var
  v: Int64;
  o: TObject;
  tn: string;
begin
  Result := '';
  if (Obj = nil) or (P = nil) then Exit;
  tn := P^.PropType^.Name;
  case P^.PropType^.Kind of
    tkBool:
      Result := BoolToStr(GetOrdProp(Obj, P) <> 0, True);
    tkInteger, tkInt64, tkQWord:
      begin
        v := GetOrdProp(Obj, P);
        if (tn = 'TColor') or (tn = 'TGraphicsColor') then Result := NombreColor(TColor(v))
        else if tn = 'TCursor' then Result := CursorToString(TCursor(v))
        else if tn = 'TModalResult' then
        begin
          case v of
            1: Result := 'mrOk'; 2: Result := 'mrCancel'; 3: Result := 'mrAbort';
            4: Result := 'mrRetry'; 5: Result := 'mrIgnore'; 6: Result := 'mrYes';
            7: Result := 'mrNo'; 8: Result := 'mrAll'; 9: Result := 'mrNoToAll';
            10: Result := 'mrYesToAll'; 11: Result := 'mrClose';
          else Result := 'mrNone';
          end;
        end
        else Result := IntToStr(v);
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
        o := GetObjectProp(Obj, P);
        if o = nil then Result := '(ninguno)'
        else if o is TFont then
          Result := TFont(o).Name + ', ' + IntToStr(TFont(o).Size)
        else if o is TComponent then Result := TComponent(o).Name
        else Result := o.ClassName;
      end;
    tkMethod:
      if GetMethodProp(Obj, P).Code = nil then Result := '' else Result := '(asignado)';
  else
    Result := GetPropValue(Obj, P^.Name, True);
  end;
end;

procedure TFormPrincipal.LlenarOpciones(Item: TInspectorItem; Obj: TObject; P: PPropInfo);
var
  td: PTypeData;
  i: Integer;
begin
  if (Item = nil) or (P = nil) then Exit;
  if P^.PropType^.Kind = tkEnumeration then
  begin
    td := GetTypeData(P^.PropType);
    if td <> nil then
      for i := td^.MinValue to td^.MaxValue do
        Item.Opciones.Add(GetEnumName(P^.PropType, i));
  end
  else if P^.PropType^.Name = 'TCursor' then
  begin
    for i := 0 to High(CURSORES) do Item.Opciones.Add(CURSORES[i]);
  end
  else if P^.PropType^.Name = 'TModalResult' then
  begin
    for i := 0 to High(MODALRESULTADOS) do Item.Opciones.Add(MODALRESULTADOS[i]);
  end
  else if (P^.PropType^.Name = 'TColor') or (P^.PropType^.Name = 'TGraphicsColor') then
  begin
    LlenarColores(Item.Opciones);
  end
  else if (P^.Name = 'Name') and (Obj is TFont) then
  begin
    Item.Opciones.Assign(Screen.Fonts);
  end;
end;

procedure TFormPrincipal.SincronizarCompDesdeControl(var c: TDesComp; obj: TObject);
var
  old0, old1, oldT, oldM: TNotifyEvent;
begin
  if obj is TButton then
  begin
    c.Nombre := TButton(obj).Name;
    c.Caption := TButton(obj).Caption;
    c.R := Rect(TButton(obj).Left, TButton(obj).Top,
      TButton(obj).Left + TButton(obj).Width, TButton(obj).Top + TButton(obj).Height);
    c.Enabled := TButton(obj).Enabled;
    c.Visible := TButton(obj).Visible;
    c.Hint := TButton(obj).Hint;
    if TButton(obj).TabOrder >= 0 then c.TabOrder := TButton(obj).TabOrder;
    c.Color := TButton(obj).Color;
    c.DefaultC := TButton(obj).Default;
    c.CancelC := TButton(obj).Cancel;
    c.ModalResult := Integer(TButton(obj).ModalResult);
  end
  else if obj is TLabel then
  begin
    c.Nombre := TLabel(obj).Name;
    c.Caption := TLabel(obj).Caption;
    c.R := Rect(TLabel(obj).Left, TLabel(obj).Top,
      TLabel(obj).Left + TLabel(obj).Width, TLabel(obj).Top + TLabel(obj).Height);
    c.Enabled := TLabel(obj).Enabled;
    c.Visible := TLabel(obj).Visible;
    c.Hint := TLabel(obj).Hint;
    c.Color := TLabel(obj).Color;
    c.TransparentC := TLabel(obj).Transparent;
    c.WordWrapC := TLabel(obj).WordWrap;
  end
  else if obj is TEdit then
  begin
    c.Nombre := TEdit(obj).Name;
    c.Texto := TEdit(obj).Text;
    c.Caption := TEdit(obj).Text;
    c.R := Rect(TEdit(obj).Left, TEdit(obj).Top,
      TEdit(obj).Left + TEdit(obj).Width, TEdit(obj).Top + TEdit(obj).Height);
    c.Enabled := TEdit(obj).Enabled;
    c.Visible := TEdit(obj).Visible;
    c.Hint := TEdit(obj).Hint;
    if TEdit(obj).TabOrder >= 0 then c.TabOrder := TEdit(obj).TabOrder;
    c.Color := TEdit(obj).Color;
    c.ReadOnlyC := TEdit(obj).ReadOnly;
    c.TextHint := TEdit(obj).TextHint;
    c.MaxLength := TEdit(obj).MaxLength;
  end
  else if obj is TCheckBox then
  begin
    c.Nombre := TCheckBox(obj).Name;
    c.Caption := TCheckBox(obj).Caption;
    c.Marcado := TCheckBox(obj).Checked;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end
  else if obj is TRadioButton then
  begin
    c.Nombre := TRadioButton(obj).Name;
    c.Caption := TRadioButton(obj).Caption;
    c.Marcado := TRadioButton(obj).Checked;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end
  else if obj is TToggleBox then
  begin
    c.Nombre := TToggleBox(obj).Name;
    c.Caption := TToggleBox(obj).Caption;
    c.Marcado := TToggleBox(obj).Checked;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end
  else if obj is TMemo then
  begin
    c.Nombre := TMemo(obj).Name;
    c.Texto := TMemo(obj).Lines.Text;
    c.Caption := TMemo(obj).Lines.Text;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end
  else if obj is TComboBox then
  begin
    c.Nombre := TComboBox(obj).Name;
    c.Texto := TComboBox(obj).Text;
    c.Caption := TComboBox(obj).Text;
    c.Items := TComboBox(obj).Items.Text;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end
  else if obj is TListBox then
  begin
    c.Nombre := TListBox(obj).Name;
    c.Items := TListBox(obj).Items.Text;
    c.Texto := TListBox(obj).Items.Text;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end
  else if obj is TScrollBar then
  begin
    c.Nombre := TScrollBar(obj).Name;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end
  else if obj is TControl then
  begin
    c.Nombre := TControl(obj).Name;
    c.R := Rect(TControl(obj).Left, TControl(obj).Top,
      TControl(obj).Left + TControl(obj).Width, TControl(obj).Top + TControl(obj).Height);
    c.Enabled := TControl(obj).Enabled;
    c.Visible := TControl(obj).Visible;
    c.Hint := TControl(obj).Hint;
  end;
  if c.Control <> nil then
  begin
    try
      c.Control.Name := c.Nombre;
    except
    end;
  end;
  if (FHoja <> nil) and (FHoja.SelComp >= 0) then
    FHoja.Comps[FHoja.SelComp] := c;

  { mantener sincronizados los campos rapidos del panel superior }
  if (FHoja <> nil) and (FHoja.SelComp >= 0) and (FPropEdt[0] <> nil) then
  begin
    old0 := FPropEdt[0].OnChange; FPropEdt[0].OnChange := nil;
    old1 := FPropEdt[1].OnChange; FPropEdt[1].OnChange := nil;
    oldT := nil; oldM := nil;
    if FPropEdtTexto <> nil then begin oldT := FPropEdtTexto.OnChange; FPropEdtTexto.OnChange := nil; end;
    if FPropChkMarcado <> nil then begin oldM := FPropChkMarcado.OnClick; FPropChkMarcado.OnClick := nil; end;
    if FPropSpin[2] <> nil then
    begin
      FPropSpin[2].OnChange := nil; FPropSpin[3].OnChange := nil;
      FPropSpin[4].OnChange := nil; FPropSpin[5].OnChange := nil;
    end;
    try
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
    finally
      FPropEdt[0].OnChange := old0; FPropEdt[1].OnChange := old1;
      if FPropEdtTexto <> nil then FPropEdtTexto.OnChange := oldT;
      if FPropChkMarcado <> nil then FPropChkMarcado.OnClick := oldM;
      if FPropSpin[2] <> nil then
      begin
        FPropSpin[2].OnChange := DoPropChange; FPropSpin[3].OnChange := DoPropChange;
        FPropSpin[4].OnChange := DoPropChange; FPropSpin[5].OnChange := DoPropChange;
      end;
    end;
  end;
end;

procedure TFormPrincipal.DoInspectorSetValor(Item: TInspectorItem; const Nuevo: string);
var
  c: TDesComp;
  obj: TObject;
  P: PPropInfo;
  n: Int64;
  fs: TFontStyles;
  est: TFontStyle;
  tn: string;
  frmVal: Integer;
  key: string;
  col: TColor;
  k: Integer;

  function MRValor(const S: string): Integer;
  var k: string;
  begin
    k := LowerCase(Trim(S));
    if k = 'mrok' then Result := 1
    else if k = 'mrcancel' then Result := 2
    else if k = 'mrabort' then Result := 3
    else if k = 'mrretry' then Result := 4
    else if k = 'mrignore' then Result := 5
    else if k = 'mryes' then Result := 6
    else if k = 'mrno' then Result := 7
    else if k = 'mrall' then Result := 8
    else if k = 'mrnotoall' then Result := 9
    else if k = 'mryestoall' then Result := 10
    else if k = 'mrclose' then Result := 11
    else Result := 0;
  end;

  procedure PropagarAOtros(const Nombre: string; Kind: TTypeKind; const TN, Val: string);
  var
    kk: Integer;
    o: TObject;
    pp: PPropInfo;
    nn: Int64;
    cc: TColor;
    ctrl: TObject;
    cc2: TDesComp;
  begin
    if (Nombre = 'Name') or (Nombre = 'Left') or (Nombre = 'Top') or
       (Nombre = 'Width') or (Nombre = 'Height') or (Nombre = 'TabOrder') or
       (Nombre = 'Tag') then Exit;
    for kk := 0 to FHoja.CompCount - 1 do
      if (kk <> FHoja.SelComp) and FHoja.EstaSeleccionado(kk) and
         (FHoja.Comps[kk].Control <> nil) then
      begin
        ctrl := FHoja.Comps[kk].Control;
        if obj is TFont then o := TControl(ctrl).Font
        else o := ctrl;
        pp := GetPropInfo(o, Nombre);
        if pp = nil then Continue;
        try
          case Kind of
            tkBool:
              SetOrdProp(o, pp, Ord(LowerCase(Trim(Val)) = 'true'));
            tkInteger, tkInt64, tkQWord:
              begin
                if (TN = 'TColor') or (TN = 'TGraphicsColor') then
                begin
                  if TextoAColor(Val, cc) then
                    SetOrdProp(o, pp, Int64(Integer(cc)));
                end
                else if TN = 'TCursor' then
                  SetOrdProp(o, pp, Integer(StringToCursor(Val)))
                else if TN = 'TModalResult' then
                  SetOrdProp(o, pp, MRValor(Val))
                else if TryStrToInt64(Trim(Val), nn) then
                  SetOrdProp(o, pp, nn);
              end;
            tkEnumeration: SetEnumProp(o, pp, Val);
            tkSet: SetSetProp(o, pp, Val);
            tkFloat: SetFloatProp(o, pp, StrToFloatDef(
              StringReplace(Trim(Val), '.', DecimalSeparator, [rfReplaceAll]), 0));
            tkSString, tkLString, tkAString, tkUString, tkWString:
              SetStrProp(o, pp, Val);
          end;
        except
        end;
        cc2 := FHoja.Comps[kk];
        SincronizarCompDesdeControl(cc2, TControl(ctrl));
        FHoja.Comps[kk] := cc2;
        TControl(ctrl).Invalidate;
      end;
    FHoja.Invalidate;
  end;

begin
  if FActualizandoInspector or (Item = nil) or (FHoja = nil) then Exit;

  { propiedades del formulario }
  if (FHoja.SelComp < 0) or (Item.Obj = nil) then
  begin
    if Item.Editor = ieEvento then
    begin
      if Trim(Nuevo) = '' then FEventosAsignados.Delete(FEventosAsignados.IndexOfName('Form.' + Item.Nombre))
      else FEventosAsignados.Values['Form.' + Item.Nombre] := Trim(Nuevo);
      Item.Valor := Trim(Nuevo);
      Exit;
    end;
    if Item.RTTINombre = 'Caption' then
    begin
      FHoja.Titulo := Nuevo;
      if FPropEdt[1] <> nil then FPropEdt[1].Text := Nuevo;
      Item.Valor := Nuevo;
    end
    else if Item.RTTINombre = 'Left' then
    begin
      frmVal := StrToIntDef(Trim(Nuevo), FColocRect.Left);
      FColocRect.Right := FColocRect.Right + (frmVal - FColocRect.Left);
      FColocRect.Left := frmVal;
      Item.Valor := IntToStr(FColocRect.Left);
    end
    else if Item.RTTINombre = 'Top' then
    begin
      frmVal := StrToIntDef(Trim(Nuevo), FColocRect.Top);
      FColocRect.Bottom := FColocRect.Bottom + (frmVal - FColocRect.Top);
      FColocRect.Top := frmVal;
      Item.Valor := IntToStr(FColocRect.Top);
    end
    else if Item.RTTINombre = 'Width' then
    begin
      frmVal := StrToIntDef(Trim(Nuevo), FColocRect.Right - FColocRect.Left);
      FColocRect.Right := FColocRect.Left + frmVal;
      Item.Valor := IntToStr(frmVal);
    end
    else if Item.RTTINombre = 'Height' then
    begin
      frmVal := StrToIntDef(Trim(Nuevo), FColocRect.Bottom - FColocRect.Top);
      FColocRect.Bottom := FColocRect.Top + frmVal;
      Item.Valor := IntToStr(frmVal);
    end
    else if Item.RTTINombre = 'NoVisualSide' then
    begin
      FHoja.SetLadoNoVisualStr(Nuevo);
      Item.Valor := FHoja.LadoNoVisualStr;
      FHoja.Invalidate;
    end;
    FHoja.FormRect := FColocRect;
    FHoja.Invalidate;
    Exit;
  end;

  if (FHoja.SelComp < 0) or (FHoja.SelComp >= FHoja.CompCount) then Exit;
  c := FHoja.Comps[FHoja.SelComp];
  obj := Item.Obj;
  P := Item.P;
  if obj = nil then Exit;

  { estilos de fuente: Bold, Italic, StrikeOut, Underline }
  if (Item.Aux <> '') and (obj is TFont) then
  begin
    fs := TFont(obj).Style;
    if Item.Aux = 'fsBold' then est := fsBold
    else if Item.Aux = 'fsItalic' then est := fsItalic
    else if Item.Aux = 'fsStrikeOut' then est := fsStrikeOut
    else est := fsUnderline;
    if LowerCase(Trim(Nuevo)) = 'true' then Include(fs, est) else Exclude(fs, est);
    TFont(obj).Style := fs;
    if FHoja.SelCount > 1 then
      for k := 0 to FHoja.CompCount - 1 do
        if (k <> FHoja.SelComp) and FHoja.EstaSeleccionado(k) and
           (FHoja.Comps[k].Control <> nil) then
        begin
          fs := FHoja.Comps[k].Control.Font.Style;
          if LowerCase(Trim(Nuevo)) = 'true' then Include(fs, est)
          else Exclude(fs, est);
          FHoja.Comps[k].Control.Font.Style := fs;
          FHoja.Comps[k].Control.Invalidate;
        end;
    Item.Valor := BoolToStr(LowerCase(Trim(Nuevo)) = 'true', True);
    if c.Control <> nil then c.Control.Invalidate;
    FHoja.Invalidate;
    RefrescarInspectorLateral;
    Exit;
  end;

  if P = nil then Exit;

  { eventos: se guarda el handler elegido para el componente }
  if P^.PropType^.Kind = tkMethod then
  begin
    key := FHoja.Comps[FHoja.SelComp].Nombre + '.' + P^.Name;
    if Trim(Nuevo) = '' then
      FEventosAsignados.Delete(FEventosAsignados.IndexOfName(key))
    else
      FEventosAsignados.Values[key] := Trim(Nuevo);
    Item.Valor := Trim(Nuevo);
    Exit;
  end;

  tn := P^.PropType^.Name;
  try
    case P^.PropType^.Kind of
      tkBool:
        SetOrdProp(obj, P, Ord(LowerCase(Trim(Nuevo)) = 'true'));
      tkInteger, tkInt64, tkQWord:
        begin
          if (tn = 'TColor') or (tn = 'TGraphicsColor') then
          begin
            if TextoAColor(Nuevo, col) then
              SetOrdProp(obj, P, Int64(Integer(col)));
          end
          else if tn = 'TCursor' then
            SetOrdProp(obj, P, Integer(StringToCursor(Nuevo)))
          else if tn = 'TModalResult' then
            SetOrdProp(obj, P, MRValor(Nuevo))
          else if TryStrToInt64(Trim(Nuevo), n) then
            SetOrdProp(obj, P, n);
        end;
      tkEnumeration:
        SetEnumProp(obj, P, Nuevo);
      tkSet:
        SetSetProp(obj, P, Nuevo);
      tkFloat:
        SetFloatProp(obj, P, StrToFloatDef(StringReplace(Trim(Nuevo), '.', DecimalSeparator, [rfReplaceAll]), 0));
      tkSString, tkLString, tkAString, tkUString, tkWString:
        SetStrProp(obj, P, Nuevo);
    end;
  except
    { valor no valido: se ignora }
  end;

  Item.Valor := ValorPropiedad(obj, P);
  if (tn = 'TColor') or (tn = 'TGraphicsColor') then
    Item.ColorVal := TColor(GetOrdProp(obj, P));

  SincronizarCompDesdeControl(c, obj);
  if FHoja.SelCount > 1 then
    PropagarAOtros(P^.Name, P^.PropType^.Kind, tn, Nuevo);
  FHoja.Invalidate;
  ActualizarNavegacion;

  if obj is TFont then RefrescarInspectorLateral;
end;

procedure TFormPrincipal.DoTabOrderSubir(Sender: TObject);
var
  k: Integer;
begin
  if FTabOrderList = nil then Exit;
  k := FTabOrderList.ItemIndex;
  if k > 0 then
  begin
    FTabOrderList.Items.Exchange(k, k - 1);
    FTabOrderList.ItemIndex := k - 1;
  end;
end;

procedure TFormPrincipal.DoTabOrderBajar(Sender: TObject);
var
  k: Integer;
begin
  if FTabOrderList = nil then Exit;
  k := FTabOrderList.ItemIndex;
  if (k >= 0) and (k < FTabOrderList.Items.Count - 1) then
  begin
    FTabOrderList.Items.Exchange(k, k + 1);
    FTabOrderList.ItemIndex := k + 1;
  end;
end;

procedure TFormPrincipal.DoTabOrderDialog;
var
  f: TForm;
  lb: TListBox;
  bUp, bDown, bOk, bCancel: TButton;
  c: TDesComp;
  i, j: Integer;
  ctrl: TControl;
  item: string;
  sl: TStringList;
begin
  if (FHoja = nil) or (FHoja.SelComp < 0) then Exit;

  f := TForm.CreateNew(nil);
  try
    f.Caption := 'Orden de tabulacion (TabOrder)';
    f.BorderStyle := bsSizeable;
    f.Position := poScreenCenter;
    f.ClientWidth := 440;
    f.ClientHeight := 410;
    f.Font.Name := 'Segoe UI';
    f.Font.Size := 9;

    lb := TListBox.Create(f);
    lb.Parent := f;
    lb.SetBounds(12, 12, 416, 320);
    lb.Anchors := [akLeft, akTop, akRight, akBottom];
    lb.Sorted := False;
    FTabOrderList := lb;

    for i := 0 to FHoja.CompCount - 1 do
    begin
      ctrl := FHoja.Comps[i].Control;
      if ctrl = nil then Continue;
      if (GetPropInfo(ctrl, 'TabOrder') = nil) or (GetPropInfo(ctrl, 'TabStop') = nil) then Continue;
      item := Format('%.5d', [FHoja.Comps[i].TabOrder]) + #1 + FHoja.Comps[i].Nombre;
      lb.Items.Add(item);
    end;
    sl := TStringList.Create;
    try
      sl.Assign(lb.Items);
      sl.CustomSort(@CompareTabOrder);
      lb.Items.Assign(sl);
    finally
      sl.Free;
    end;
    for i := 0 to lb.Items.Count - 1 do
      lb.Items[i] := Copy(lb.Items[i], Pos(#1, lb.Items[i]) + 1, MaxInt);
    if (FHoja.SelComp >= 0) and (FHoja.SelComp < FHoja.CompCount) then
      lb.ItemIndex := lb.Items.IndexOf(FHoja.Comps[FHoja.SelComp].Nombre);

    bUp := TButton.Create(f);
    bUp.Parent := f;
    bUp.Caption := 'Subir';
    bUp.SetBounds(12, 344, 80, 30);
    bUp.Anchors := [akLeft, akBottom];
    bUp.OnClick := DoTabOrderSubir;

    bDown := TButton.Create(f);
    bDown.Parent := f;
    bDown.Caption := 'Bajar';
    bDown.SetBounds(100, 344, 80, 30);
    bDown.Anchors := [akLeft, akBottom];
    bDown.OnClick := DoTabOrderBajar;

    bOk := TButton.Create(f);
    bOk.Parent := f;
    bOk.Caption := 'Aceptar';
    bOk.ModalResult := mrOk;
    bOk.SetBounds(244, 344, 88, 30);
    bOk.Anchors := [akRight, akBottom];
    bOk.Default := True;

    bCancel := TButton.Create(f);
    bCancel.Parent := f;
    bCancel.Caption := 'Cancelar';
    bCancel.ModalResult := mrCancel;
    bCancel.SetBounds(340, 344, 88, 30);
    bCancel.Anchors := [akRight, akBottom];
    bCancel.Cancel := True;

    if f.ShowModal = mrOk then
    begin
      for i := 0 to lb.Items.Count - 1 do
      begin
        for j := 0 to FHoja.CompCount - 1 do
          if FHoja.Comps[j].Nombre = lb.Items[i] then
          begin
            ctrl := FHoja.Comps[j].Control;
            if ctrl <> nil then
            begin
              if GetPropInfo(ctrl, 'TabOrder') <> nil then
                SetOrdProp(ctrl, GetPropInfo(ctrl, 'TabOrder'), i);
              if GetPropInfo(ctrl, 'TabStop') <> nil then
                SetOrdProp(ctrl, GetPropInfo(ctrl, 'TabStop'), 1);
            end;
            c := FHoja.Comps[j];
            c.TabOrder := i;
            FHoja.Comps[j] := c;
            Break;
          end;
      end;
      FHoja.Invalidate;
      RefrescarInspectorLateral;
    end;
  finally
    FTabOrderList := nil;
    f.Free;
  end;
end;

procedure TFormPrincipal.DoInspectorAccion(Item: TInspectorItem);
var
  fd: TFontDialog;
  s: string;
  col: TColor;
  o: TObject;
  cc: TDesComp;
begin
  if Item = nil then Exit;
  if Item.Editor = ieFuente then
  begin
    if Item.Obj is TFont then
    begin
      fd := TFontDialog.Create(Self);
      try
        fd.Font.Assign(TFont(Item.Obj));
        if fd.Execute then
        begin
          TFont(Item.Obj).Assign(fd.Font);
          if FHoja <> nil then FHoja.Invalidate;
          RefrescarInspectorLateral;
        end;
      finally
        fd.Free;
      end;
    end;
    Exit;
  end;
  if Item.Editor = ieStrings then
  begin
    s := Item.Valor;
    if DialogoTexto('Editar ' + Item.Nombre, s, s) then
      DoInspectorSetValor(Item, s);
    Exit;
  end;
  if Item.Editor = ieColor then
  begin
    col := Item.ColorVal;
    if DialogoColor(col) then
      DoInspectorSetValor(Item, IntToStr(Integer(col)));
    Exit;
  end;
  if Item.RTTINombre = 'TabOrder' then
  begin
    DoTabOrderDialog;
    Exit;
  end;
  if Item.Editor = ieObjeto then
  begin
    if (Item.Obj <> nil) and (Item.P <> nil) then
    begin
      o := GetObjectProp(Item.Obj, Item.P);
      if o is TStrings then
      begin
        s := TStrings(o).Text;
        if DialogoTexto('Editar ' + Item.Nombre, s, s) then
        begin
          TStrings(o).Text := s;
          if (FHoja <> nil) and (FHoja.SelComp >= 0) then
          begin
            cc := FHoja.Comps[FHoja.SelComp];
            SincronizarCompDesdeControl(cc, cc.Control);
            FHoja.Invalidate;
          end;
          RefrescarInspectorLateral;
        end;
        Exit;
      end;
    end;
    ShowMessage('Editor de la propiedad ' + Item.Nombre + ': pendiente para este tipo de objeto.');
  end;
end;

function TFormPrincipal.FirmaEvento(const EvName: string): string;
begin
  if (EvName = 'OnKeyDown') or (EvName = 'OnKeyUp') then
    Result := '(Sender: TObject; var Key: Word; Shift: TShiftState)'
  else if EvName = 'OnKeyPress' then
    Result := '(Sender: TObject; var Key: Char)'
  else if EvName = 'OnUTF8KeyPress' then
    Result := '(Sender: TObject; var UTF8Key: TUTF8Char)'
  else if (EvName = 'OnMouseDown') or (EvName = 'OnMouseUp') then
    Result := '(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer)'
  else if EvName = 'OnMouseMove' then
    Result := '(Sender: TObject; Shift: TShiftState; X, Y: Integer)'
  else if EvName = 'OnMouseWheel' then
    Result := '(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean)'
  else if (EvName = 'OnMouseWheelUp') or (EvName = 'OnMouseWheelDown') then
    Result := '(Sender: TObject; Shift: TShiftState; MousePos: TPoint; var Handled: Boolean)'
  else if EvName = 'OnDragDrop' then
    Result := '(Sender, Source: TObject; X, Y: Integer)'
  else if EvName = 'OnDragOver' then
    Result := '(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean)'
  else if EvName = 'OnEndDrag' then
    Result := '(Sender, Target: TObject; X, Y: Integer)'
  else if EvName = 'OnStartDrag' then
    Result := '(Sender: TObject; var DragObject: TDragObject)'
  else if EvName = 'OnContextPopup' then
    Result := '(Sender: TObject; MousePos: TPoint; var Handled: Boolean)'
  else if EvName = 'OnCloseQuery' then
    Result := '(Sender: TObject; var CanClose: Boolean)'
  else
    Result := '(Sender: TObject)';
end;

function TFormPrincipal.ListaHandlers: TStringList;
var
  d: TDocumento;
  ed: TSynEdit;
  i, p: Integer;
  s, nm: string;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;
  d := DocumentoActual;
  if d = nil then Exit;
  ed := d.Editor;
  if ed = nil then Exit;
  for i := 0 to ed.Lines.Count - 1 do
  begin
    s := Trim(ed.Lines[i]);
    if Pos('procedure ', LowerCase(s)) = 1 then
    begin
      p := Pos('.', s);
      if (p > 0) and (Pos('(', s) > p) then
      begin
        nm := Trim(Copy(s, p + 1, Pos('(', s) - p - 1));
        if nm <> '' then Result.Add(nm);
      end;
    end;
  end;
end;

procedure TFormPrincipal.DoEventoCrear(Item: TInspectorItem);
var
  ev, compName, cls, handler, sig, decl, impl, key, s: string;
  d: TDocumento;
  ed: TSynEdit;
  i, p, ini, insertLine, j, idx: Integer;
  found, hayForm: Boolean;
  esForm: Boolean;
  sl: TStringList;
  tmp: TStringList;
begin
  if (Item = nil) or (FHoja = nil) then Exit;
  ev := Item.RTTINombre;
  if ev = '' then ev := Item.Nombre;
  esForm := FHoja.SelComp < 0;
  if esForm then compName := 'Form1'
  else
  begin
    compName := FHoja.Comps[FHoja.SelComp].Nombre;
    if compName = '' then compName := 'Component1';
  end;

  d := DocumentoActual;
  if d = nil then Exit;
  ed := d.Editor;
  if ed = nil then Exit;

  cls := 'TForm1';
  hayForm := False;
  for i := 0 to ed.Lines.Count - 1 do
  begin
    s := LowerCase(ed.Lines[i]);
    if (Pos('= class(', s) > 0) and (Pos('tform', s) > 0) then
    begin
      s := Trim(ed.Lines[i]);
      p := Pos('=', s);
      if p > 1 then cls := Trim(Copy(s, 1, p - 1));
      hayForm := True;
      Break;
    end;
  end;
  if not hayForm then
    for i := 0 to ed.Lines.Count - 1 do
      if Pos('= class', ed.Lines[i]) > 0 then
      begin
        s := Trim(ed.Lines[i]);
        p := Pos('=', s);
        if p > 1 then cls := Trim(Copy(s, 1, p - 1));
        Break;
      end;

  if not hayForm then
  begin
    MessageDlg('Este documento no es una unidad con formulario (TForm).' +
      LineEnding + 'Para usar eventos crea un proyecto con formulario.',
      mtWarning, [mbOK], 0);
    Exit;
  end;

  if esForm then compName := Copy(cls, 2, MaxInt);
  if Pos('On', ev) = 1 then handler := compName + Copy(ev, 3, MaxInt)
  else handler := compName + ev;

  sig := FirmaEvento(ev);
  decl := '    procedure ' + handler + sig + ';';
  if OpcionBoolIDE('Editor.Comentarios', 'Autocomentarios', True) then
    impl := 'procedure ' + cls + '.' + handler + sig + ';' + LineEnding +
            ComentarFinal('begin', 'comienza el cuerpo de ' + cls + '.' + handler) +
            LineEnding + LineEnding +
            ComentarFinal('end;', 'fin de ' + cls + '.' + handler) + LineEnding
  else
    impl := 'procedure ' + cls + '.' + handler + sig + ';' + LineEnding +
            'begin' + LineEnding + LineEnding + 'end;' + LineEnding;

  found := False;
  for i := 0 to ed.Lines.Count - 1 do
  begin
    if Pos(LowerCase('procedure ' + cls + '.' + handler + '('), LowerCase(ed.Lines[i])) > 0 then
    begin
      found := True;
      ed.CaretY := i + 2;
      ed.CaretX := 3;
      Break;
    end;
  end;

  if not found then
  begin
    ini := -1;
    for i := 0 to ed.Lines.Count - 1 do
      if Pos(LowerCase(cls + ' = class'), LowerCase(ed.Lines[i])) > 0 then
      begin
        ini := i;
        Break;
      end;
    if ini < 0 then
      for i := 0 to ed.Lines.Count - 1 do
        if Pos('= class', ed.Lines[i]) > 0 then
        begin
          ini := i;
          Break;
        end;
    insertLine := -1;
    if ini >= 0 then
      for i := ini + 1 to ed.Lines.Count - 1 do
      begin
        s := Trim(LowerCase(ed.Lines[i]));
        if (s = 'private') or (s = 'protected') or (s = 'public') or (s = 'published') or
           (s = 'end;') then
        begin
          insertLine := i;
          Break;
        end;
      end;

    { si ya existe la declaracion no se duplica }
    for i := 0 to ed.Lines.Count - 1 do
      if Pos(LowerCase('procedure ' + handler + '('), LowerCase(ed.Lines[i])) = 1 then
      begin
        insertLine := -1;
        Break;
      end;
    if insertLine >= 0 then
      ed.Lines.Insert(insertLine, decl);

    insertLine := -1;
    for i := ed.Lines.Count - 1 downto 0 do
      if Copy(Trim(LowerCase(ed.Lines[i])), 1, 4) = 'end.' then
      begin
        insertLine := i;
        Break;
      end;
    if insertLine < 0 then insertLine := ed.Lines.Count;
    tmp := TStringList.Create;
    try
      tmp.Text := impl;
      for j := tmp.Count - 1 downto 0 do
        ed.Lines.Insert(insertLine, tmp[j]);
      ed.CaretY := insertLine + 3;
      ed.CaretX := 3;
    finally
      tmp.Free;
    end;
    d.Modificado := True;
  end;

  key := compName + '.' + ev;
  if esForm then key := 'Form.' + ev;
  FEventosAsignados.Values[key] := handler;
  Item.Valor := handler;
  if FEventosLista <> nil then FEventosLista.Invalidate;

  idx := FDocumentos.IndexOf(d);
  if idx >= 0 then MostrarDocumento(idx);
  ed.SetFocus;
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
var
  c, cc: TDesComp;
  i: Integer;
  pi: PPropInfo;
begin
  if FHoja = nil then Exit;
  if FHoja.SelComp >= 0 then
  begin
    c := FHoja.Comps[FHoja.SelComp];
    if Sender = FPropEdt[0] then c.Nombre := FPropEdt[0].Text;
    if Sender = FPropEdt[1] then
    begin
      for i := 0 to FHoja.CompCount - 1 do
        if (i = FHoja.SelComp) or FHoja.EstaSeleccionado(i) then
        begin
          cc := FHoja.Comps[i];
          cc.Caption := FPropEdt[1].Text;
          FHoja.Comps[i] := cc;
          if cc.Control <> nil then
          begin
            pi := GetPropInfo(cc.Control, 'Caption');
            if pi <> nil then SetStrProp(cc.Control, pi, FPropEdt[1].Text);
            cc.Control.Invalidate;
          end;
        end;
    end;
    if (FPropEdtTexto <> nil) and (Sender = FPropEdtTexto) then
    begin
      for i := 0 to FHoja.CompCount - 1 do
        if (i = FHoja.SelComp) or FHoja.EstaSeleccionado(i) then
        begin
          cc := FHoja.Comps[i];
          if (cc.Tipo = 'ListBox') or (cc.Tipo = 'ComboBox') then
            cc.Items := FPropEdtTexto.Text
          else
            cc.Texto := FPropEdtTexto.Text;
          FHoja.Comps[i] := cc;
        end;
    end;
    if (FPropChkMarcado <> nil) and (Sender = FPropChkMarcado) then
    begin
      for i := 0 to FHoja.CompCount - 1 do
        if (i = FHoja.SelComp) or FHoja.EstaSeleccionado(i) then
        begin
          cc := FHoja.Comps[i];
          cc.Marcado := FPropChkMarcado.Checked;
          FHoja.Comps[i] := cc;
        end;
    end;
    if (Sender = FPropSpin[2]) or (Sender = FPropSpin[3]) or (Sender = FPropSpin[4]) or (Sender = FPropSpin[5]) then
      c.R := Rect(FPropSpin[2].Value, FPropSpin[3].Value,
        FPropSpin[2].Value + FPropSpin[4].Value,
        FPropSpin[3].Value + FPropSpin[5].Value);
    c := FHoja.Comps[FHoja.SelComp];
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
