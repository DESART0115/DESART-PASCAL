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

{ Dialogo de opciones del IDE basado en la guia de configuracion de Lazarus. }
unit UOpciones;
{$mode delphi}{$H+}{$CODEPAGE UTF8}

interface

procedure MostrarOpcionesIDE;
function OpcionIDE(const Seccion, Nombre, Def: string): string;
function OpcionBoolIDE(const Seccion, Nombre: string; Def: Boolean): Boolean;
function AnchoComentarioIDE: Integer;
function ColumnaComentarioIDE: Integer;
procedure GuardarOpcionIDE(const Seccion, Nombre, Valor: string);

implementation

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, Graphics, Dialogs,
  IniFiles, UTema;

const
  OPCIONES: array[0..43] of string = (
    'Entorno|Archivos|Máx. archivos recientes;Máx. proyectos recientes;Abrir último proyecto al iniciar;Mostrar diálogo de compilación;Directorio de Lazarus;Ruta del compilador;Directorio de fuentes de FPC;Ruta de make;Directorio de pruebas',
    'Entorno|General|Idioma;Preferir doble clic;Autoguardado (preguntar antes de guardar sesión);Archivos de escritorio;Comprobar cambios en disco al cargar;Hints de la paleta de componentes;Hints de los botones principales',
    'Entorno|Ventana|Ocultar ventanas al ejecutar;Ocultar iconos de mensajes;Título del IDE empieza por nombre del proyecto;Posiciones de ventana',
    'Entorno|IDE CoolBar|Coolbar visible;Ancho de la coolbar;Estilo de agarre;Ancho de agarre;Estilo de borde;Añadir / Configurar / Eliminar;Restaurar valores',
    'Entorno|Barra del editor y Paleta|Barra del editor;Paleta de componentes',
    'Entorno|Editor de formularios|Color de cuadrícula;Color de tiradores;Guías izquierda/arriba y derecha/abajo;Color de marcadores;Rubberband selección / creación;Mostrar cuadrícula;Mostrar espaciado de borde;Ajustar a cuadrícula;Tamaño de cuadrícula X / Y;Mostrar líneas guía / Ajustar a guías;Seleccionar nietos;Mostrar nombres de no visuales;Mostrar hints del diseñador;Abrir diseñador al abrir unidad;Clic derecho selecciona;Reducir repintado;Preguntar nombre al crear;Cambiar a Favoritos del Inspector;Comprobar paquetes al crear formulario',
    'Entorno|Inspector de objetos|Colores;Altura de elemento;Mostrar automáticamente;Mostrar árbol de componentes;Mostrar caja de información;Mostrar barra de estado;Mostrar hints;Negrita en valores no predeterminados;Mostrar margen (gutter);Dibujar líneas de cuadrícula',
    'Entorno|Editor FPDoc|Ruta de archivos FPDoc',
    'Entorno|Copia de seguridad|Tipo de copia',
    'Entorno|Nombres|Extensión Pascal por defecto;Acción con archivo ambiguo;Guardar como: renombrar a minúsculas;Al renombrar unidad actualizar referencias',
    'Entorno|Filtros de archivo|Tabla de filtros',
    'Editor|General|Deshacer / Rehacer;Desplazamiento (Scrolling);Sangría y tabuladores;Selección;Varios (Misc);Mostrar espacios en blanco;Recortar espacios;Copiar/pegar sin selección / plegado',
    'Editor|Comentarios|Autocomentarios;Ancho de comentarios;Autor;Licencia del proyecto;Proyecto;CE;Clase;Version',
    'Editor|Búsqueda|Opciones de búsqueda',
    'Editor|Pantalla|Margen / Gutter;Fuente;Interlineado;Margen derecho',
    'Editor|Colores|Esquema de lenguaje;Elementos específicos del lenguaje;Resaltado general;Marcado y coincidencias;Paréntesis coincidentes;Palabras clave Pascal extendidas;Marcado definido por el usuario',
    'Editor|Asignación de teclas y ratón|Teclado;Ratón',
    'Editor|Completado y ayudas|Eliminación automática de eventos vacíos;Completado de bloques Pascal;Completado de identificadores;Ayudas en el editor',
    'Editor|Plegado de código|Plegado de código/texto;Líneas divisorias',
    'Editor|Páginas y ventanas|Cuaderno y pestañas;Selección automática de ventana',
    'Herramientas|Code Tools|Ruta de fuentes adicionales;Definiciones;Creación de código;Estilo de código / mayúsculas;Salto de línea y ancho de línea;Completado de clases',
    'Herramientas|Depurador|Tipo de depurador;Ruta del depurador;Eventos;Lenguaje de excepciones;Opciones generales',
    'Proyecto|Aplicación|Título;Icono;Usar manifiesto para temas (Windows);DPI Awareness;Nivel de ejecución;UI Access;Campos de texto;Application Bundle (macOS)',
    'Proyecto|Formularios|Lista de formularios',
    'Proyecto|Editor FPDoc|Ruta de archivos FPDoc',
    'Proyecto|Sesión|Guardar info de archivos cerrados;Solo para archivos del proyecto;Guardar sesión en',
    'Proyecto|Información de versión|Incluir información de versión',
    'Proyecto|Recursos|Añadir / Eliminar / Eliminar todo',
    'Proyecto|i18n|Activar i18n;Crear/actualizar .po al guardar lfm;Excluidos',
    'Proyecto|Varios|Unidad principal es fuente Pascal;Uses de la unidad principal con todas las unidades;Actualizar CreateForm / Title / Scaled;Proyecto ejecutable;Usar paquetes de diseño;Compilar siempre;Maximizar compatibilidad (LPI y LPS);Guardar .lrs en directorio de salida;Tipo de recurso',
    'Compilador|Rutas|Otros archivos de unidades;Archivos include;Otras fuentes;Bibliotecas;Directorio de salida de unidades;Nombre del archivo destino;Aplicar convenciones;Ruta adicional del depurador',
    'Compilador|Configuración y destino|Escribir config en lugar de línea de comandos (@);Modos de compilación',
    'Compilador|Análisis|Modo de sintaxis;Operadores estilo C;Código de aserciones;LABEL y GOTO;INLINE estilo C++;Macros estilo C;Constructor llamado init;Palabra static en objetos;Usar AnsiStrings;Estilo ensamblador',
    'Compilador|Código|Opciones de generación',
    'Compilador|Compilación y enlace|Opciones de enlace',
    'Compilador|Depuración|Opciones de depuración',
    'Compilador|Verbosidad|Nivel de verbosidad',
    'Compilador|Mensajes|Notas, hints y warnings;Archivo de traducción',
    'Compilador|Opciones personalizadas|Texto libre',
    'Compilador|Adiciones y sobrescrituras|Tipos;Destinos;Almacén;Colores',
    'Compilador|Comandos de compilación|Crear Makefile;Ejecutar antes;Compilador;Ejecutar después',
    'Compilador|Heredadas|Árbol heredado',
    'Compilador|Macros del IDE|Macros y condicionales',
    'Compilador|Botones inferiores|Usar como predeterminado;Probar;Mostrar opciones;Cargar / Guardar'
  );

type
  TDlgOpciones = class(TForm)
  private
    FLista: TListBox;
    FScroll: TScrollBox;
    FValores: TStringList;
    FIni: string;
    FCategoria: string;
    procedure CambioCategoria(Sender: TObject);
    procedure ConstruirCategoria(const Cat: string);
    procedure Reubicar(Sender: TObject);
    procedure Aplicar(Sender: TObject);
    procedure Aceptar(Sender: TObject);
    procedure Cancelar(Sender: TObject);
    procedure ValorCambio(Sender: TObject);
    procedure BotonPendiente(Sender: TObject);
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
    destructor Destroy; override;
  end;

function EsBoton(const N: string): Boolean;
begin
  Result := (N = 'Añadir / Configurar / Eliminar') or (N = 'Restaurar valores') or
    (N = 'Barra del editor') or (N = 'Paleta de componentes') or
    (N = 'Colores') or (N = 'Tabla de filtros') or
    (N = 'Deshacer / Rehacer') or (N = 'Desplazamiento (Scrolling)') or
    (N = 'Sangría y tabuladores') or (N = 'Selección') or (N = 'Varios (Misc)') or
    (N = 'Fuente') or (N = 'Esquema de lenguaje') or
    (N = 'Elementos específicos del lenguaje') or (N = 'Resaltado general') or
    (N = 'Marcado y coincidencias') or (N = 'Teclado') or (N = 'Ratón') or
    (N = 'Definiciones') or (N = 'Creación de código') or
    (N = 'Estilo de código / mayúsculas') or (N = 'Completado de clases') or
    (N = 'Eventos') or (N = 'Lenguaje de excepciones') or
    (N = 'Opciones generales') or (N = 'Lista de formularios') or
    (N = 'Añadir / Eliminar / Eliminar todo') or (N = 'Tipos') or
    (N = 'Destinos') or (N = 'Almacén') or (N = 'Árbol heredado') or
    (N = 'Macros y condicionales') or (N = 'Cargar / Guardar') or
    (N = 'Probar') or (N = 'Mostrar opciones') or
    (N = 'Posiciones de ventana') or (N = 'Modos de compilación') or
    (N = 'Opciones de generación') or (N = 'Opciones de enlace') or
    (N = 'Opciones de depuración');
end;

function EsTexto(const N: string): Boolean;
begin
  Result := (Pos('Máx.', N) > 0) or (Pos('Directorio', N) > 0) or
    (Pos('Ruta', N) > 0) or (Pos('Ancho', N) > 0) or (Pos('Tamaño', N) > 0) or
    (Pos('Altura', N) > 0) or (Pos('Idioma', N) > 0) or (Pos('Color', N) > 0) or
    (Pos('Tipo', N) > 0) or (Pos('Nivel', N) > 0) or
    (Pos('Extensión', N) > 0) or (Pos('Nombre', N) > 0) or
    (Pos('Estilo', N) > 0) or (Pos('Acción', N) > 0) or
    (Pos('Archivo', N) > 0) or (Pos('Columna', N) > 0) or
    (Pos('Separación', N) > 0) or (Pos('Interlineado', N) > 0) or
    (Pos('DPI', N) > 0) or (Pos('Título', N) > 0) or
    (Pos('Texto libre', N) > 0) or (Pos('Campos de texto', N) > 0) or
    (Pos('Guardar sesión en', N) > 0) or (Pos('Icono', N) > 0) or
    (Pos('Excluidos', N) > 0) or (Pos('Autor', N) > 0) or
    (Pos('Licencia', N) > 0) or (N = 'Proyecto') or (N = 'CE') or
    (N = 'Clase') or (N = 'Version');
end;

constructor TDlgOpciones.CreateNew(AOwner: TComponent; Num: Integer);
var
  i, p1, p2: Integer;
  s, cat: string;
  cats: TStringList;
  bOk, bCancel, bApply: TButton;
  ini: TIniFile;
begin
  inherited CreateNew(AOwner, Num);
  Caption := 'Opciones del IDE';
  BorderStyle := bsSingle;
  Position := poScreenCenter;
  ClientWidth := 960;
  ClientHeight := 640;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  Color := TemaActual.Panel;
  Font.Color := TemaActual.Texto;

  FValores := TStringList.Create;
  FIni := IncludeTrailingPathDelimiter(GetAppConfigDir(False)) + 'opciones.ini';
  ForceDirectories(ExtractFileDir(FIni));
  if FileExists(FIni) then
  begin
    ini := TIniFile.Create(FIni);
    try
      ini.ReadSectionValues('Opciones', FValores);
    finally
      ini.Free;
    end;
  end;

  bOk := TButton.Create(Self);
  bOk.Parent := Self;
  bOk.Caption := 'Aceptar';
  bOk.Default := True;
  bOk.SetBounds(ClientWidth - 290, ClientHeight - 38, 84, 30);
  bOk.OnClick := Aceptar;

  bCancel := TButton.Create(Self);
  bCancel.Parent := Self;
  bCancel.Caption := 'Cancelar';
  bCancel.Cancel := True;
  bCancel.SetBounds(ClientWidth - 200, ClientHeight - 38, 84, 30);
  bCancel.OnClick := Cancelar;

  bApply := TButton.Create(Self);
  bApply.Parent := Self;
  bApply.Caption := 'Aplicar';
  bApply.SetBounds(ClientWidth - 110, ClientHeight - 38, 84, 30);
  bApply.OnClick := Aplicar;

  FLista := TListBox.Create(Self);
  FLista.Parent := Self;
  FLista.Align := alLeft;
  FLista.Width := 190;
  FLista.Color := TemaActual.PanelAlt;
  FLista.Font.Color := TemaActual.Texto;
  FLista.ItemHeight := 24;
  FLista.OnClick := CambioCategoria;

  FScroll := TScrollBox.Create(Self);
  FScroll.Parent := Self;
  FScroll.Align := alNone;
  FScroll.Anchors := [];
  FScroll.BorderStyle := bsNone;
  FScroll.Color := TemaActual.Panel;
  FScroll.HorzScrollBar.Visible := False;

  OnResize := Reubicar;
  Reubicar(nil);
  bOk.BringToFront;
  bCancel.BringToFront;
  bApply.BringToFront;

  cats := TStringList.Create;
  try
    cats.Sorted := True;
    cats.Duplicates := dupIgnore;
    for i := 0 to High(OPCIONES) do
    begin
      s := OPCIONES[i];
      p1 := Pos('|', s);
      if p1 > 1 then cats.Add(Copy(s, 1, p1 - 1));
    end;
    for i := 0 to cats.Count - 1 do FLista.Items.Add(cats[i]);
  finally
    cats.Free;
  end;

  if FLista.Items.Count > 0 then
  begin
    FLista.ItemIndex := 0;
    FCategoria := FLista.Items[0];
    ConstruirCategoria(FCategoria);
  end;
end;

destructor TDlgOpciones.Destroy;
begin
  FValores.Free;
  inherited Destroy;
end;

procedure TDlgOpciones.CambioCategoria(Sender: TObject);
begin
  if FLista.ItemIndex < 0 then Exit;
  FCategoria := FLista.Items[FLista.ItemIndex];
  ConstruirCategoria(FCategoria);
end;

procedure TDlgOpciones.Reubicar(Sender: TObject);
begin
  if (FLista = nil) or (FScroll = nil) then Exit;
  FLista.SetBounds(0, 0, 190, ClientHeight);
  FScroll.SetBounds(190, 0, ClientWidth - 190, ClientHeight - 46);
  FLista.BringToFront;
end;

procedure TDlgOpciones.ConstruirCategoria(const Cat: string);
var
  i, j, p1, p2, y, yy: Integer;
  s, sec, opts, n: string;
  gb: TGroupBox;
  cb: TCheckBox;
  ed: TEdit;
  lb: TLabel;
  bt: TButton;
  parts, items: TStringList;
  key, def: string;
  gbW: Integer;

  function ValorDe(const K, Def: string): string;
  begin
    Result := FValores.Values[K];
    if Result = '' then Result := Def;
  end;

begin
  while FScroll.ControlCount > 0 do
    FScroll.Controls[0].Free;
  gbW := Self.ClientWidth - FLista.Width - 40;
  if gbW < 300 then gbW := 300;

  y := 8;
  for i := 0 to High(OPCIONES) do
  begin
    s := OPCIONES[i];
    p1 := Pos('|', s);
    if p1 = 0 then Continue;
    if Copy(s, 1, p1 - 1) <> Cat then Continue;

    parts := TStringList.Create;
    try
      parts.StrictDelimiter := True;
      parts.Delimiter := '|';
      parts.DelimitedText := s;
      if parts.Count < 3 then Continue;
      sec := parts[1];
      opts := parts[2];
    finally
      parts.Free;
    end;

    gb := TGroupBox.Create(FScroll);
    gb.Parent := FScroll;
    gb.Left := 8;
    gb.Top := y;
    gb.Width := gbW;
    gb.Caption := ' ' + sec + ' ';
    gb.Font.Color := TemaActual.Texto;
    gb.Color := TemaActual.Panel;
    yy := 24;

    items := TStringList.Create;
    try
      items.StrictDelimiter := True;
      items.Delimiter := ';';
      items.DelimitedText := opts;
      for j := 0 to items.Count - 1 do
      begin
        n := Trim(items[j]);
        if n = '' then Continue;
        key := Cat + '.' + sec + '.' + n;
        if EsBoton(n) then
        begin
          bt := TButton.Create(gb);
          bt.Parent := gb;
          bt.Caption := n + '...';
          bt.SetBounds(12, yy, 220, 26);
          bt.Hint := key;
          bt.OnClick := BotonPendiente;
          Inc(yy, 32);
        end
        else if EsTexto(n) then
        begin
          lb := TLabel.Create(gb);
          lb.Parent := gb;
          lb.Caption := n;
          lb.Font.Color := TemaActual.Texto;
          lb.SetBounds(12, yy + 4, 220, 18);
          ed := TEdit.Create(gb);
          ed.Parent := gb;
          ed.SetBounds(238, yy, gb.Width - 252, 24);
          ed.Color := TemaActual.Editor;
          ed.Font.Color := TemaActual.Texto;
          def := '';
          if n = 'Ancho de comentarios' then def := '80'
          else if n = 'Autor' then def := 'Desart'
          else if n = 'Licencia del proyecto' then def := 'GPL v3'
          else if n = 'Version' then def := '1.0.0';
          ed.Text := ValorDe(key, def);
          ed.Hint := key;
          ed.OnChange := ValorCambio;
          Inc(yy, 28);
        end
        else
        begin
          cb := TCheckBox.Create(gb);
          cb.Parent := gb;
          cb.Caption := n;
          cb.Font.Color := TemaActual.Texto;
          cb.SetBounds(12, yy, gb.Width - 24, 22);
          def := 'False';
          if n = 'Autocomentarios' then def := 'True';
          cb.Checked := LowerCase(ValorDe(key, def)) = 'true';
          cb.Hint := key;
          cb.OnClick := ValorCambio;
          Inc(yy, 26);
        end;
      end;
    finally
      items.Free;
    end;

    gb.Height := yy + 8;
    Inc(y, gb.Height + 8);
  end;
  if FScroll.VertScrollBar <> nil then
    FScroll.VertScrollBar.Position := 0;
end;

procedure TDlgOpciones.ValorCambio(Sender: TObject);
var
  key: string;
begin
  if not (Sender is TControl) then Exit;
  key := TControl(Sender).Hint;
  if key = '' then Exit;
  if Sender is TCheckBox then
    FValores.Values[key] := BoolToStr(TCheckBox(Sender).Checked, True)
  else if Sender is TEdit then
    FValores.Values[key] := TEdit(Sender).Text;
end;

procedure TDlgOpciones.BotonPendiente(Sender: TObject);
begin
  if Sender is TButton then
    MessageDlg('Opcion pendiente de implementar:'#13#10 + TButton(Sender).Caption,
      mtInformation, [mbOK], 0);
end;

procedure TDlgOpciones.Aplicar(Sender: TObject);
var
  ini: TIniFile;
  i: Integer;
  key: string;
begin
  ini := TIniFile.Create(FIni);
  try
    for i := 0 to FValores.Count - 1 do
    begin
      key := StringReplace(FValores.Names[i], '|', '.', [rfReplaceAll]);
      ini.WriteString('Opciones', key, FValores.ValueFromIndex[i]);
    end;
  finally
    ini.Free;
  end;
end;

procedure TDlgOpciones.Aceptar(Sender: TObject);
begin
  Aplicar(nil);
  ModalResult := mrOk;
end;

procedure TDlgOpciones.Cancelar(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure MostrarOpcionesIDE;
var
  f: TDlgOpciones;
begin
  f := TDlgOpciones.CreateNew(nil);
  try
    f.ShowModal;
  finally
    f.Free;
  end;
end;

function RutaOpciones: string;
begin
  Result := IncludeTrailingPathDelimiter(GetAppConfigDir(False)) + 'opciones.ini';
end;

function OpcionIDE(const Seccion, Nombre, Def: string): string;
var
  ini: TIniFile;
  ruta: string;
begin
  Result := Def;
  ruta := RutaOpciones;
  if not FileExists(ruta) then Exit;
  ini := TIniFile.Create(ruta);
  try
    Result := ini.ReadString('Opciones', Seccion + '.' + Nombre, Def);
  finally
    ini.Free;
  end;
end;

function OpcionBoolIDE(const Seccion, Nombre: string; Def: Boolean): Boolean;
var
  s: string;
begin
  s := LowerCase(Trim(OpcionIDE(Seccion, Nombre, BoolToStr(Def, True))));
  Result := (s = 'true') or (s = '1');
end;

function AnchoComentarioIDE: Integer;
begin
  Result := StrToIntDef(Trim(OpcionIDE('Editor.Comentarios',
    'Ancho de comentarios', '80')), 80);
  if Result < 20 then Result := 20;
  if Result > 200 then Result := 200;
end;

function ColumnaComentarioIDE: Integer;
begin
  Result := AnchoComentarioIDE - 20;
  if Result < 40 then Result := 40;
end;

procedure GuardarOpcionIDE(const Seccion, Nombre, Valor: string);
var
  ini: TIniFile;
  ruta: string;
begin
  ruta := RutaOpciones;
  ForceDirectories(ExtractFileDir(ruta));
  ini := TIniFile.Create(ruta);
  try
    ini.WriteString('Opciones', Seccion + '.' + Nombre, Valor);
  finally
    ini.Free;
  end;
end;

end.
