# Desart — Documento de decisiones (borrador)

> Estado: **especificación en curso**. Este documento se edita a medida que se
> cierran detalles. No es código; es el contrato del proyecto.

---

## 1. Qué es Desart

Un entorno de desarrollo visual para Windows, con lenguaje **Pascal** (FPC, modo
Delphi) y muy pocas variaciones. El IDE es propio, en español, **un único
ejecutable portable, sin instalación**.

No es un clon de Delphi, Lazarus ni Godot: toma lo que funciona de cada uno y
elimina la complejidad que no se usa.

Principios:

1. **Visual antes que textual.** Lo que se pueda generar, se genera.
2. **Pocos componentes, bien pensados.** Sin explosión de variantes.
3. **Todo dentro del IDE**, incluida la documentación. Nada de carpetas de ayuda.
4. **Un exe, sin instalación.** Sin registro, sin PATH obligatorio, sin admin.
5. **Idempotencia.** Toda operación automática, ejecutada dos veces, no cambia nada.

---

## 2. Decisiones cerradas

| # | Decisión | Motivo |
|---|---|---|
| D01 | Compilador: **FPC 3.2.2+**, modo Delphi, **sin fork** | Ya instalado; semántica conocida |
| D02 | IDE escrito en **Pascal/LCL**, widgetset **win32** | Un juego de componentes; exe único |
| D03 | Un solo exe: `-WG -CX -XX -Xs` (Release) | Verificado: 2,5 MB, solo DLLs del sistema |
| D04 | Sin instalación ni registro. Config en `%APPDATA%` o `.\data` si hay marcador | Portabilidad tipo Godot |
| D05 | Tipado **estático por defecto**, dinámico **por variable** vía `dyn = Variant` | Verificado; cero cambios de compilador |
| D06 | Editor: **SynEdit** (MPL 1.1) + realce Pascal | Licencia compatible; se dibuja solo → tematizable |
| D07 | Semántica de código: **codetools** | Parser, scopes, ir a declaración, completado |
| D08 | Depurador: **fpdebug + lazdebuggerintf** con UI propia | GPL aceptable; ahorra meses |
| D09 | Compilación **Debug** (`-g -gl -gw`) y **Release** desde el día 1 | Sin esto, el depurador se construye sobre arena |
| D10 | i18n por ficheros de recursos desde el día 1 (solo español al principio) | Evita reescritura |
| D11 | Formato de proyecto y de formulario en **texto** (JSON), versionado | Git-friendly y generable |

> **Nota sobre GPL:** el IDE puede ser GPL (fpdebug, codetools). Eso **no afecta a
> los programas que genera**: la LCL es LGPL modificada (permite enlazar en
> cerrado) y fpdebug no se enlaza en las apps.

---

## 3. Lenguaje

Base: Pascal en `{$MODE DELPHI}`. Sin dialecto propietario.

### 3.1 Tipado

- Estático: Pascal normal.
- Dinámico, **por variable**: `var x: dyn;` con `type dyn = Variant;`
- `dyn` es una **costura de abstracción**: hoy `Variant`, mañana un `IValue`
  propio, **sin tocar código de usuario**.
- Fuera de alcance hoy: `var x := 5` (inferencia). Requiere parche de FPC; se
  evalúa como parche aislado sobre upstream en una fase posterior.

### 3.2 Lo que NO se toca

Gramática, tipos, unidades, generics, records, method pointers. Los componentes
funcionan con `published` + RTTI, como en Delphi.

---

## 4. Arquitectura del IDE

```
Desart.exe
├─ core/     app, config portable, i18n, tipos compartidos
├─ dock/     3 zonas, pestañas, tamaño, plegado overlay, flotante/modal
├─ theme/    temas shell+sintaxis, modo oscuro de controles nativos
├─ project/  formato .des, árbol, watcher
├─ build/    localizar FPC, modos, parser de errores, ejecución
├─ editor/   SynEdit + modelo de documento + codetools
├─ diag/     diagnóstico unificado + traducción de mensajes
├─ ui/       consola, árbol, inspector, paleta, mensajes, ayuda
└─ designer/ diseñador visual (fase 1)
```

### 4.1 Capas del editor

```
SynEdit (vista)
   ↑
Desart.Editor.Doc (modelo: insertar, alinear, renombrar, undo agrupado)
   ↑
codetools (semántica: scopes, declaraciones, tipos)
```

### 4.2 Costura de cromo por documento

```pascal
IEditorContext = interface
  function  Acciones: TArray<TPanelAccion>;
  function  Estado: TEstadoDocumento;
  procedure Ejecutar(const IdAccion: string);
end;
```

Implementada por el editor de código y por el diseñador. Las barras son genéricas.

---

## 5. Layout

```
┌──────────────────────────────────────────────────────────┐
│ menú · compilar/ejecutar · barra de componentes           │  fija
├──────┬────────────────────────────────────────────┬──────┤
│      │ barra del documento: botones + combos       │      │
│ panel├───────────────────────────────────┬─────────┤panel │
│ izq  │                                   │ speed   │ der  │
│      │       EDITOR / DISEÑADOR          │ buttons │      │
│      ├───────────────────────────────────┴─────────┤      │
│      │ estado: Fila · Columna · rutina · líneas    │      │
├──────┴────────────────────────────────────────────┴──────┤
│ panel abajo                                               │
└──────────────────────────────────────────────────────────┘
```

- **Centro fijo.** Nunca es zona de acople.
- **Tres zonas**: izquierda, derecha, abajo. Solo pestañas, **sin splits anidados**.
- **Tamaño**: ancho en los laterales, alto en el inferior. Doble clic restablece.
- Todos los paneles pueden ir al mismo lado.
- **Plegado**: barra colapsada; al pasar por encima se despliega **como overlay**
  (no empuja el centro); al salir se pliega. Persiste hasta volver a "modo normal".
- **Modo Enfoque**: oculta zonas y barra; deja solo el centro.
- Estados de panel: `acoplado`, `flotante`, `modal`.
- Las ventanas flotantes del IDE pueden ser **modales** (abrir, hacer, cerrar).

> MDI real (`fsMDIForm`) no se usa en el IDE: se lleva mal con el shell propio.
> Los flotantes son ventanas **confinadas al marco**. En las apps generadas sí es
> MDI real.

### 5.1 Spike del dock (cerrado)

`spike/dock` implementa y verifica el shell completo. Comprobado en pantalla:

| Punto | Resultado |
|---|---|
| Un solo exe | 2,6 MB Release (`-CX -XX -Xs`), sin DLLs adyacentes |
| Layout manual (sin `Align`) | 3 zonas + centro fijo + tiradores de 5 px |
| Plegado | barra de 28 px con el título en vertical |
| Despliegue al pasar el ratón | overlay encima del centro, **sin reflow** |
| Pestañas | activas, también dentro del flyout |
| Redimensionado | tiradores izq/der/abajo; centro con mínimo de 200 px |
| Persistencia | `layout.ini`: ventana, anchos, plegado, tema, pestaña activa |
| Temas en vivo | Oscuro, Claro, Delphi |
| Panel modal | abre, se rellena, se cierra y se sigue trabajando |
| Enfoque F11 | oculta las zonas y deja solo el centro |

Lo que el spike fijó por las malas:

- **Hover por sondeo** (`TTimer` de 120 ms sobre `Mouse.CursorPos`), no por
  `OnMouseEnter`: `TCustomControl` no expone ese evento y el `MouseEnter` virtual
  no se dispara de forma fiable.
- **Arrastre por sondeo** de `GetKeyState(VK_LBUTTON)`, no por `MouseMove`: el
  tirador puede perder el ratón a mitad de arrastre y el sondeo no se pierde.
- Los eventos de los controles propios se exponen a mano (`OnDown`, `OnHover`):
  en LCL sin `.lfm` no existen las propiedades publicadas de la clase base.
- Datos de usuario: `%APPDATA%\Desart`; si hay un fichero `_sc_` junto al exe,
  se usa `.\data` (portable).

---

## 6. Temas

Un tema = **un fichero, dos paletas**: `shell` y `syntax`. Cambio en vivo.

- **La paleta `shell` es solo para el cromo del IDE**: dock, pestañas, botones,
  desplegables, tiradores, barra de estado, barra de documento. **No** incluye los
  menús (menú nativo de Windows) ni el color del código.
- La paleta `syntax` es independiente: el código tiene sus colores (estilo Delphi),
  aunque en la práctica cada tema trae su pareja.
- Incluidos: **Oscuro** (por defecto), **Claro**, **Godot**, **Pastel** y
  **USUARIO**. Los cinco salen de datos; `USUARIO` es una copia editable que se
  guarda en `tema_usuario.ini`.
- Cambio con un desplegable propio (muestra de color + nombre), no `TComboBox`.
- Controles nativos (árbol, grid, combos): solo claro/oscuro vía API de Windows.
  Si el tema no pega, esos dos se pintan propios.
- Atajos: esquema **"Delphi clásico"** desde el día 1 (`F5/F7/F8/F9`, `Ctrl+F7`,
  `Ctrl+F2`).

---

## 7. Diagnóstico y depuración automática

### 7.1 Un solo tipo para todo

```pascal
TDiagnostico = record
  Mensaje : string;   // traducido al español
  Unidad  : string;
  Lugar   : string;   // función, procedimiento, cláusula
  Linea   : Integer;
end;
```

Formato de presentación:

```
Error: ...................................................
Unidad: ...................................................
Lugar: ..........................  -  Línea: .......
```

Se usa igual para errores de compilación, errores en ejecución y excepciones
capturadas. Todo clicable → lleva a unidad + línea.

### 7.2 Traducción

- Tabla de patrones `(patrón, texto español)` para mensajes del **sistema**
  (RTE del RTL y compilador). Lo no traducido se muestra marcado `(sin traducir)`.
- Ampliable por JSON.
- Los mensajes escritos por el usuario (`raise Exception.Create('...')`) **no** se
  traducen.

### 7.3 Depuración automática

> **"Ejecutar" = "ejecutar vigilando".** Se compila con info de depuración, se
> lanza bajo el depurador **sin UI**, y solo si algo falla aparece el informe.

Verificado: con `-gl`, FPC ya emite en un fallo no capturado:

```
An unhandled exception occurred at $...:
Exception: <mensaje>
  $...  RUTINA,  line N of unidad.pas
  $...  RUTINA,  line N of unidad.pas
```

| Necesidad | Con `-gl` | Con FpDebug |
|---|---|---|
| Unidad / rutina / línea | Sí | Sí |
| Cadena de llamadas | Sí | Sí |
| Variables por marco | No | Sí |
| Excepciones capturadas (`try/except`) | No | Sí |
| Parar con el fuente resaltado | No | Sí |

- `Lugar` se normaliza desde el fuente (el binario da `RUTINAENMAYUSCULAS`).
- **Aviso de excepciones capturadas**: toda excepción que el programa se trague
  se muestra con su pila, sin detener la ejecución. Es la función diferencial.
- Traza completa de líneas ejecutadas: **descartada por defecto** (100–1000×).
  Modo "traza" opcional en el futuro.
- **Informe de fallo en exe distribuido**: el programa genera un `.txt` que el IDE
  abre con enlaces clicables.

---

## 8. Editor: modelo y generación

### 8.1 Columna de comentarios

Código a la izquierda, comentario alineado a una **guía vertical** fija, en la
columna **60**.

```pascal
//Esto es un comentario                          ← línea propia: no se toca

a := 20;                                             //Cambio al máximo
b := 30;                                             //Otro
```

Reglas:

1. El comentario de cola empieza en la **columna 60**; si el código llega o la
   pasa, se dejan **8 espacios** tras el código.
2. **Nunca a un espacio.** El mínimo son **8 espacios**, siempre.
3. La línea no se parte: si el código pasa de la guía, el comentario va detrás
   con sus 8 espacios.
4. Solo comentarios **de cola**; los de línea propia no se tocan.
5. **No** en vivo mientras se escribe: al guardar o por comando.
6. Ignora `{ }`, `(* *)` y `//` dentro de cadenas.
7. Idempotente (realinear dos veces no mueve nada) y un solo paso de deshacer.

### 8.2 Notación Desart

Generador, no formateador. Solo actúa sobre lo que crea el IDE.

```
(rol, tipo, texto libre) → identificador + comentario
"tamaño de texto" + integer → VITamanoDeTexto: integer;  //Definición de variable
```

Prefijos: `V` variable, `I` integer, … (perfil pendiente de definir, en JSON).
Normalización: sin acentos, espacios a CamelCase, sin empezar por dígito,
palabras reservadas con sufijo. **No re-aplicar prefijo si ya existe.**

### 8.3 Creador de clases

Formulario modal con apartados → genera la clase en la sección correcta del
`interface`/`implementation`, sin duplicar y respetando el orden.

---

## 9. Componentes

- Inspector generado por **RTTI** (`published` + `{$M+}`), no por fichero de
  metadatos.
- JSON por componente solo para lo que RTTI no sabe: icono, categoría, ayuda, y
  **qué propiedades son básicas y cuáles avanzadas**.
- Inspector con perfil **Básico / Avanzado**: 5 propiedades visibles por defecto.
- Pocos componentes, por composición más que por herencia.

---

## 10. Fases

| Fase | Contenido | Estimación |
|---|---|---|
| **0** | Esqueleto: exe, dock 3 zonas + plegado, temas, proyecto, build Debug/Release, consola, informe de fallo | 3 semanas |
| **0.1a** | Editor SynEdit + modelo + realce, diseñador, inspector, paleta, árbol | 2–3 meses |
| **0.1b** | Depurador: breakpoints, step, pila, variables, excepciones capturadas | 4–6 semanas |
| **0.2** | Notación, creador de clases, columna de comentarios, ayuda embebida | — |

> El spike `spike/dock` ya cubre la parte de shell de la fase 0: dock de tres
> zonas, plegado con flyout, tiradores, temas, panel modal, enfoque y
> persistencia. Lo que queda de la fase 0 es el ciclo de proyecto: `.des`,
> compilar/ejecutar, consola de salida y el informe de fallo.

---

## 11. Decisiones abiertas

| Tema | Estado |
|---|---|
| Nombre del **lenguaje** (el IDE ya es Desart) | Pendiente |
| Perfil de prefijos de notación | Pendiente ("otro capítulo") |
| Componentes de la paleta v1 | Pendiente |
| Extensión del fichero de proyecto (`.des` es provisional) | Pendiente |
| Aviso de excepciones capturadas: ¿por defecto activo? | Pendiente |
| Qué paneles son modales frente a flotantes | Pendiente |

---

## 12. Riesgos conocidos

1. **Round-trip del diseñador.** El diseñador nunca lee código de usuario. Estado
   declarativo + clase parcial generada.
2. **Idempotencia.** Toda generación/realineado que se aplique dos veces debe ser
   estable.
3. **Ruido en git** por el realineado de comentarios.
4. **Alcance.** Cada fase debe cerrarse antes de abrir la siguiente.
5. **Cromo por documento cableado.** Debe pasar por `IEditorContext` desde el día 1.
