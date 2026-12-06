# Desart IDE — Arquitectura base

## Objetivo

Tener una **base estable y modular** sobre la que ir mejorando funcionalidad a funcionalidad,
sin que cada cambio rompa otras zonas del IDE.

La prioridad no es añadir botones, sino:

1. Que el modelo documento/formulario sea coherente.
2. Que el diseñador y el inspector sean predecibles.
3. Que guardar, cerrar, compilar y depurar funcionen siempre.
4. Que el código esté separado por responsabilidades.

## Estado actual

Ahora mismo `UPrincipal.pas` concentra demasiado: menús, docking, paleta, inspector,
herramientas de código, herramientas de formulario, diálogos, proyecto, compilador,
depurador y persistencia. Eso provoca regresiones cruzadas.

## Mapa objetivo de unidades

| Unidad | Responsabilidad |
|---|---|
| `UNucleo.pas` | Tipos comunes, tema, utilidades, funciones pequeñas compartidas. |
| `UDocumento.pas` | Modelo de documento: código, formulario, `.pt`, modificado/guardado. |
| `UEditor.pas` | Editor SynEdit: tema, plegado, marcas, alineación de comentarios. |
| `UWidgets.pas` | Diseñador: hoja, componentes, guías, selección, anclajes, dibujo. |
| `UInspector.pas` | Inspector RTTI, editores de propiedades, color/fuente/texto. |
| `UFormTools.pas` | Herramientas de formulario: alinear, tamaño, distribuir, espaciado, z-order, bloqueo. |
| `UCodigoTools.pas` | Herramientas de código: comentarios, cabeceras, plantillas, ordenar, GUID, etc. |
| `UEventos.pas` | Generación y gestión de manejadores de eventos. |
| `UProyecto.pas` | Proyecto, archivos, compilación y ejecución. |
| `UDepurador.pas` | Depuración, breakpoints y trazas. |
| `UDialogos.pas` | Diálogos propios: nuevo archivo, nuevo proyecto, opciones, confirmaciones. |
| `UPrincipal.pas` | Solo composición de la ventana principal y unión de módulos. |

Regla: **ninguna unidad de modelo debe depender de la ventana principal**.
Las herramientas reciben el editor/hoja/documento como parámetro.

## Reglas de trabajo

1. Un cambio = un módulo. No mezclar inspector con diseñador ni guardado con cierre.
2. Antes de decir “arreglado”, ejecutar el checklist de humo.
3. Commits pequeños y con un objetivo claro.
4. Nada de lógica de UI dentro del modelo de documento.
5. Las opciones del IDE se leen siempre por un único punto (`UOpciones`).
6. Los textos visibles, en español; el código y los identificadores, consistentes.

## Fases

### Fase 0 — Estabilizar (sin features nuevas)
- Cerrar sin guardar.
- Guardar y guardar como.
- Crear unidad / formulario / proyecto.
- Multiselección, alinear, mismo tamaño, distribuir.
- Inspector: cambiar propiedades y que persistan.
- Compilar y ejecutar un proyecto simple.

### Fase 1 — Diálogos
Extraer a `UDialogos.pas`:
- Nuevo archivo.
- Nuevo proyecto.
- Confirmación de salida.
- Opciones.

### Fase 2 — Herramientas
Extraer a `UFormTools.pas` y `UCodigoTools.pas` toda la lógica de los botones,
dejando en `UPrincipal` solo el despacho.

### Fase 3 — Eventos y proyecto
Extraer `UEventos.pas` y `UProyecto.pas`.

### Fase 4 — Inspector y diseñador
Separar editores de propiedades y el dibujo/gestión de la hoja si sigue creciendo.

### Fase 5 — Features nuevas
Añadir propiedades, opciones, controles y mejoras **sobre la base estable**.

## Checklist de humo

Tras cada cambio relevante:

- [ ] Abrir la app sin errores.
- [ ] Crear una unidad.
- [ ] Crear un formulario.
- [ ] Añadir 3 componentes.
- [ ] Seleccionar 2 con Ctrl/Shift y con rectángulo.
- [ ] Alinear izquierda/derecha/arriba/abajo.
- [ ] Mismo ancho/alto/tamaño.
- [ ] Cambiar Caption/Color y comprobar que cambia en todos los seleccionados.
- [ ] Mover y redimensionar el formulario; la barra inferior sigue dentro.
- [ ] Bloquear un componente: aparece el candado.
- [ ] Plegar un procedimiento en el editor.
- [ ] Guardar.
- [ ] Cerrar con cambios y elegir “No guardar”: la app se cierra.
- [ ] Compilar y ejecutar un proyecto simple.

## Nota

Este documento es la referencia. Si una funcionalidad no encaja en el mapa,
primero se decide dónde va y después se implementa.
