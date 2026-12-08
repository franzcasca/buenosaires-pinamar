# buenosaires-pinamar

Juego de tablero digital en Godot 4.7 (solo GDScript), competitivo, de 1 a 4
jugadores por turnos en un mismo celular. Cada familia viaja entre Zona Norte
(San Isidro, Martínez) y Pinamar, de ida o de vuelta, por la Ruta 2 o por la
Ruta 11, con el recorrido real y sus pueblos. Mecánicas inspiradas en juegos de
tablero clásicos de carrera (perseguidor, refugios, trivia, cartas guardables;
ver `docs/GDD.md`), con identidad, arte y textos propios. Escena principal:
`game/main.tscn`.

Este archivo es la versión corta. El diseño está en [`docs/GDD.md`](docs/GDD.md),
el plan por fases en [`docs/PLAN.md`](docs/PLAN.md) y los datos reales con sus
fuentes en [`docs/research.md`](docs/research.md). Cuando una fase o una tarea
termina, marcala en el plan en el mismo cambio. Cuando cambia una regla, cambiá
el GDD en el mismo cambio.

## Comandos

Godot 4.7.2 está instalado por Steam en
`D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe`
(el CI fija 4.7.2). Es un programa sin consola: PowerShell no lo espera ni ve
su salida si se lo llama con `&`. Usá `Start-Process -Wait -NoNewWindow` y
`--log-file`, como hace `tools/verify.ps1`. Otra instalación: definí `GODOT_BIN`.

```powershell
# Todo: importa, corre el smoke test (falla con cualquier ERROR en el log) y los
# tests de gdUnit4. Correlo después de cada cambio.
powershell -ExecutionPolicy Bypass -File tools\verify.ps1

# Abrir el juego en ventana
& $env:GODOT_BIN --path .

# APK de Android en build/ (lo instala si hay un celular con depuración USB).
# Lleva content/private/: no se publica.
powershell -ExecutionPolicy Bypass -File tools\export_android.ps1
```

El smoke test **sale con 0 aunque un script falle**: `verify.ps1` busca `ERROR`
en el log y exige la línea `SMOKE OK`. Los logs y los reportes de tests quedan
en `reports/` (ignorado por git).

Tests: suites de gdUnit4 (`test/*_test.gd`). Corren en cada push y PR con
`.github/workflows/tests.yml`, junto con el smoke test en un contenedor Linux.

## Estructura

- `game/`: el juego (escenas, scripts).
- `content/`: los datos editables sin tocar código (casilleros, cartas, trivia,
  personajes, vehículos), a partir de la Fase 3. `content/private/` está en
  `.gitignore`: ahí va lo personal mientras el repo sea público.
- `tools/`: scripts de desarrollo que corren como escenas (`smoke`, y más
  adelante el simulador de equilibrio). No se exportan.
- `addons/gdUnit4/` (v6.2.2) es de terceros: no se modifica; se actualiza
  reemplazando la carpeta.

## Guías y registro de tareas

- `docs/PLAN.md` es el plan por fases. Cada fase grande se lleva con una guía
  paso a paso en `reports/guia_*.md` (ignorada por git): la rutina, el
  prompt para abrir cada conversación, los pasos con su estado (`[ ]`,
  `[~]`, `[x]`), "Para decidir", "Probar jugando", lo decidido y los cambios
  al plan. Esa guía es el registro de tareas: leela al empezar un paso y
  ponela al día al cerrarlo. No se usa Linear.
- Un paso por conversación. Al cerrar un paso (o si la conversación se
  alarga), dejá el prompt de la guía para abrir la siguiente.

## Sesiones en paralelo

Puede haber otras sesiones trabajando a la vez en esta carpeta, en main.
Tocá, stageá y commiteá solo lo tuyo, por nombre de archivo. Lo que no
cambiaste vos no se revierte, no se restaura ni se pisa, aunque parezca
basura. Antes de commitear, mirá si HEAD se movió. Si un test falla por
código ajeno a medio hacer, avisá y no lo arregles.

## Convenciones

- Tabs para indentar, finales de línea LF (`.editorconfig`, `.gitattributes`).
- Tipado estático en todo: variables tipadas, inferencia con `:=`, arrays
  tipados, tipos de retorno. Todo script reutilizable declara `class_name`.
- Los warnings de GDScript son errores (`debug/gdscript/warnings/*` en
  `project.godot`, salvo `addons/`). Arreglá el warning: un parámetro que tapa
  un miembro lleva prefijo `p_`, uno sin usar prefijo `_`.
- Comentarios `##` en miembros exportados y públicos; prefijo `_` en privados.
- Nodos accedidos desde código con nombre único (`%Title`).
- Commitear cada `.gd.uid` y `.import`. Al mover un archivo, mover su `.uid`.
- **Las reglas son datos.** Casilleros, cartas, rutas y textos viven en
  `content/` y en recursos, no en código, para que se puedan personalizar.
- Código, nombres e identificadores en inglés. Textos del juego y documentación
  en castellano rioplatense.
- Lo escrito para personas (commits, docs, comentarios) es corto y directo,
  sin guiones largos.
- Commits: asunto de 50 caracteres o menos en imperativo, línea en blanco,
  cuerpo a 72 columnas con qué cambió y por qué.

## Contenido personal y privacidad

El repo `franzcasca/buenosaires-pinamar` es **público**. No subir la dirección
exacta de destino, fotos ni datos de la familia: van en `content/private/`
(ignorado) hasta que el repo pase a privado. El contenido versionado es genérico.

## Propiedad intelectual

Las mecánicas se inspiran en otros juegos de tablero, pero no se copian
nombres, personajes, arte, música ni textos de ningún juego o marca existente.
