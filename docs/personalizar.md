# Personalizar el juego

Todo lo que se lee o se ajusta del juego está en `content/`, sin tocar
código. El repo trae un contenido genérico; lo de la familia va en
`content/private/`, que git ignora (el repo es público).

## Dónde está cada cosa

| Qué | Archivo | Formato |
|---|---|---|
| Tarjetas de los casilleros (suerte, desgracia, paradas, baño) | `content/tarjetas.csv` | CSV |
| Cartas de la mano | `content/cartas.csv` | CSV |
| Por qué no se pudo pagar un peaje | `content/peaje.csv` | CSV |
| Carteles de obra del ripio | `content/ripio.csv` | CSV |
| Tarjetas de salida (día y hora) | `content/salidas.csv` | CSV |
| Paradas inventadas | `content/paradas/*.csv` | CSV |
| Personajes | `content/personajes.json` | JSON |
| Caras | `content/private/caras/<id>.png` o `.jpg` | imagen |
| El mes, el tráfico, sus efectos y las chances de que cambie en el viaje | `content/salidas.json` | JSON |
| Casilleros, peajes, relleno, suerte y desgracia por tramo, dónde cambia el tráfico | `content/boards/tablero.json` | JSON |
| Remontada, ripio, baño en la nafta, ganas de hacer pis | `content/reglas.json` | JSON |

Las listas de texto son CSV: se abren con Excel, LibreOffice o Google
Sheets. Los JSON son la estructura del juego y cada uno trae una nota
(`note` o `_nota`) que explica sus claves.

## Lo privado reemplaza a lo genérico

- Un CSV con el mismo nombre en `content/private/` reemplaza al genérico
  entero: por ejemplo `content/private/tarjetas.csv`. Conviene copiar el
  genérico y cambiarlo.
- `content/private/personajes.json` reemplaza a la lista genérica.
- Las paradas inventadas se suman: las de `content/private/paradas/` van
  además de las de `content/paradas/`.
- Cada CSV nuevo lleva al lado su `.csv.import` (copiá
  `content/peaje.csv.import` con el nombre nuevo). Sin él, Godot lo toma por
  una traducción y avisa.

## Editar un CSV

- La primera fila son los nombres de las columnas: no se cambian.
- El separador puede ser `,` o `;` (el Excel en castellano usa `;`). El
  juego lee UTF-8 y también lo que guarda Excel (Windows-1252).
- Un texto con comas va entre comillas; la planilla lo hace sola.
- Mayúsculas y espacios en las palabras clave dan igual: "Perder turno"
  vale como `perder_turno`. Las tildes sí cuentan (`baño`, no `bano`).
- Una fila con un error se saltea y el juego sigue; el aviso queda en la
  salida de Godot.
- `peso` es la chance relativa: 2 sale el doble que 1; vacío es 1.

En los textos, `{jugador}` es el nombre del que juega y `{acompañante}` el
de alguien que viaja con él (el mismo en toda la tarjeta; si viaja solo, el
jugador).

Una palabra que cambia según quién es `{acompañante}` se escribe con sus
dos formas entre llaves, primero la masculina: "vuelve como
`{nuevo|nueva}`". Sale la que corresponde al `genero` de esa persona, aunque
el nombre esté en la consigna y la palabra en el resultado. Sirve para
cualquier par: `{lo|la}`, `{el primero|la primera}`.

## Tarjetas de los casilleros: `tarjetas.csv`

Columnas: `lista`, `texto`, `tipo`, `efecto`, `valor`, `causa`, `carta`,
`peso`, `consigna`, `una_vez`.

- `una_vez`: `si` para una tarjeta que sale como mucho una vez en toda la
  partida (las cosas raras o inquietantes); vacío o `no`, sale siempre que
  toque. La columna puede faltar.

- `lista`: de qué casillero sale. `suerte`, `desgracia`, `atascado` (se
  suma a desgracia para el que salió con tráfico atascado, cerca de Buenos
  Aires), `baño` (sale a veces además de la de `nafta`), `nafta`, `foto`,
  `parrilla`, `atalaya`, `pipinas`, `fantasma` (una en cada casillero del
  camino fantasma; las que mueven el auto no salen ahí). Por ahora no se
  pueden sumar listas
  nuevas: las paradas solo aceptan estas.
- `tipo`: `buena`, `neutra` o `mala`. La remontada hace pesar las buenas
  para los de atrás y las malas para el primero.
- `efecto`:
  - `nada`
  - `avanzar` o `volver`, con `valor` (cuántos casilleros). Un rango
    como `1-3` mueve un número al azar entre los dos, distinto cada vez
    que sale
  - `perder_turno`, con `causa`: `espera` (la salva el "Termo lleno") o
    `pinchadura` (la salva la "Rueda de auxilio")
  - `tirar_de_nuevo`
  - `carta`: gana una carta; `carta` dice cuál (el `id` de `cartas.csv`),
    o vacío para una al azar
  - `ganas`: a `{acompañante}` le dan ganas de hacer pis
  - `tráfico`, con `valor`: cuántos niveles cambia el tráfico del que la
    saca; negativo lo larga (−1 de cargado a normal, −3 siempre deja
    liviano), positivo lo carga
- Las de `baño` nunca mueven el auto: si dicen avanzar o volver, no salen.

## Cartas de la mano: `cartas.csv`

Columnas: `id`, `nombre`, `texto`, `para`, `tipo`, `efecto`, `valor`,
`causa`, `peso`.

- `id`: único. El juego usa `ganas` (en `reglas.json`) y `tarjetas.csv`
  usa `plata`, `termo` y `auxilio`: si se cambian, cambiarlos ahí también.
- `para`: `uno` (para el que la juega), `otro` (se elige contra quién) o
  `sola` (no se juega: actúa sola cuando hace falta).
- `efecto`: `avanzar` (con `valor`), `perder_turno` (con `causa`),
  `dar_ganas`, `a_la_parada` (manda al otro a la parada más cercana),
  `salva` (con la `causa` que evita), `pagar_peaje`, `ganas` (la carta de
  las ganas, que no se reparte: peso 0).
- `nombre` puede llevar `{acompañante}`: "Plata de Tomi".

## Peaje y ripio: `peaje.csv` y `ripio.csv`

Una columna cada uno, `motivo` y `frase`: una por fila. El juego elige una
distinta cada vez. Los carteles del ripio se ven en el cartel del turno
mientras el auto está en el ripio.

## Tarjetas de salida: `salidas.csv`

Columnas: `tirada` (`día` u `hora`), `texto`, `corre` (cuántos días u horas
corre la salida; negativo es antes) y `peso`. Para mantener las chances del
GDD, los pesos genéricos suman 100 en cada tirada: el día, 70 el mismo, 20
uno después y 10 uno antes; la hora, 55 a horario, 30 tarde y 15 antes.

## Paradas inventadas: `content/paradas/*.csv`

Columnas: `nombre`, `ruta`, `km`, `tipo` y `lista` (y `id`, opcional).

- `ruta`: `ruta2`, `ruta11` o `las dos` (también "Ruta 2" u "11").
- `km`: desde Martínez, por esa ruta (con coma o punto). Las tablas de
  `docs/research.md` dicen el km de cada lugar. Ojo: después de Hudson la
  Ruta 11 va unos 45 km más larga, así que con `las dos` el mismo km cae
  en lugares distintos.
- `tipo`: `parada` (vacío también), `camino` u `obligatoria`.
- `lista`: de qué lista de `tarjetas.csv` saca tarjeta (`nafta`,
  `parrilla`...). Una parada de `nafta` trae también, a veces, el baño.
- Toma el casillero de relleno más cercano entre las dos paradas que la
  rodean. Si no queda ninguno libre (pasa más en el juego rápido), se
  avisa y no se suma.

Ejemplo, en `content/private/paradas/mias.csv`:

```
nombre,ruta,km,tipo,lista
Lo de la tía,ruta2,150,,parrilla
```

## Personajes y caras

- `content/private/personajes.json`, con las mismas claves que
  `content/personajes.json` (la nota de ese archivo las explica). Cada uno
  lleva `"genero": "f"` o `"m"`, para que los textos concuerden con su
  nombre; sin él, se usa el masculino.
- La cara de cada uno es `content/private/caras/<id>.png` (o `.jpg`), con
  el `id` de su personaje. Conviene cuadrada. Después de sumar fotos, abrí
  el proyecto en Godot para que las importe. Sin foto, un color con la
  inicial.

## Ideas de la familia: la planilla

Las tarjetas y cartas de la familia salen de una planilla de Google, no
de editar los CSV a mano. La dirección del form, la de la planilla y los
links de sus pestañas publicadas van en `content/private/ideas.json`.

La planilla tiene tres pestañas:

- **Ideas**: las que llegan desde "Tengo una idea" (fecha, idea, autor),
  y tres columnas para trabajarlas: Pedido, Tarjeta y Notas.
- **Tarjetas** y **Cartas**: las mismas columnas que `tarjetas.csv` y
  `cartas.csv`, más `id` (en Tarjetas, `lista-NNN`, como `suerte-028`) e
  `idea`, la fila de Ideas de donde salió. El juego no usa esas dos.

Cómo se suman ideas:

1. En Ideas, Pedido de cada idea: **Generar** para que la procese.
2. En una conversación con Claude, en este proyecto: "procesá las ideas".
3. Claude escribe las tarjetas al final de Tarjetas o Cartas, pone en
   la columna Tarjeta los ids con link a su fila, en Notas qué hizo, y
   Pedido pasa a **Hecha**. Las que no dan para tarjeta quedan en
   **Descartar**, con el motivo en Notas.
4. Baja Tarjetas y Cartas a `content/private/` y corre
   `tools\verify.ps1`, que avisa de cualquier fila rota.
5. Llegan al celular solas: ver abajo.

Para cambiar lo que salió:

- **Editá la planilla directo:** el texto, el efecto, el peso, lo que
  sea, o borrá la fila. Vale para cualquier tarjeta, también las
  genéricas. Una fila nueva puede ir sin id: se lo pone Claude.
- **O pedile otra versión:** Pedido **Regenerar** y en Notas qué querés
  distinto ("más corta", "que sea mala"). Claude reescribe esas filas con
  los mismos ids.

**Cómo llegan al celular.** Cada vez que el juego se abre con señal, baja
Tarjetas y Cartas por detrás, sin hacer esperar (10 segundos como mucho
por pestaña), y las guarda en el celular. Valen desde la próxima partida,
o desde la que todavía no empezó. Google tarda unos minutos en publicar
lo último: cambiá la planilla, esperá unos 5 minutos y abrí el juego.

- Sin señal, el juego usa la última copia bajada; sin ninguna, lo que
  trae el APK.
- Una fila rota (efecto desconocido, valor que no es número, `{a|b}` mal
  cerrado, una carta que no existe) se saltea. Si no queda ninguna fila
  buena, o lo que llega no es la pestaña (se despublicó, por ejemplo), se
  queda la copia anterior.

El APK lleva lo que haya en `content/private/` al exportarlo. Para
actualizarlo, pedile a Claude que baje las pestañas, o corré
`powershell -ExecutionPolicy Bypass -File tools\pull_cards.ps1` y después
`tools\verify.ps1`, que avisa de cualquier fila rota. No edites los CSV
de `content/private/`: la próxima bajada los pisa.

## Después de editar

Abrí el juego (`& $env:GODOT_BIN --path .`) y probá. Si algo no aparece,
buscá el aviso en la salida de Godot. Si cambiaste reglas, corré
`tools\verify.ps1`: algunos tests leen el contenido genérico.
