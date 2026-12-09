# Diseño

## Idea

Un juego de tablero digital, competitivo, para jugar en familia en un mismo
celular. Cada jugador viaja de Zona Norte (Buenos Aires) a Pinamar en auto.
Gana el primero que llega a la casa. No hace falta la tirada justa: si le
sobran pasos, llega igual. La partida termina al cerrar esa ronda: si otro
llega en la misma ronda, empatan.

### Apuesta contra el GPS

**Primero, la carrera de caballos:** después del cartel de la salida,
el celular vuelve a pasar de mano y cada jugador, en secreto, toca el
auto que cree que llega primero (puede ser el suyo). Puede cambiarla
hasta tocar "Listo". Los demás ven quién ya apostó, nunca a quién; el
mapa arranca con "A jugar", cuando apostaron todos. Con un solo jugador
no hay apuesta. Acertar
es una victoria secundaria: el cartel final muestra quién llegó primero
y, abajo, quiénes acertaron ("Ana y Beto acertaron la apuesta." o
"Nadie acertó la apuesta."). Si hay empate, acierta quien apostó por
cualquiera de los que empataron.

**Más adelante, contra el GPS:** el GPS le da a cada familia una hora
estimada de llegada según la ruta, la hora de salida y el tráfico, y
cada jugador apuesta si llega antes, a horario o tarde. El reloj sería
simple: el viaje promedio en horas dividido por los turnos promedio en
que el auto avanza con el dado, y cada turno vale esos minutos (perder un
turno suma tiempo, avanzar casilleros de más lo ahorra). Para que tenga
sentido, la partida espera a que lleguen todos: festeja al ganador en su
turno y sigue hasta que llega el último.

Mecánicas inspiradas en juegos de tablero de carrera clásicos: tablero por
regiones, dos caminos con riesgos distintos, paradas con tarjetas, cartas que se
guardan y se juegan contra otros. Arte, nombres y textos propios.

**Alcance:** una versión que se pueda hacer en 1 o 2 días de trabajo. Lo que
no entra está en "Más adelante".

## Partida

- **Jugadores:** de 1 a 4, por turnos, pasándose el celular. Cada uno elige
  quién es de la lista de personajes (de ahí salen su nombre y su cara),
  con quiénes viaja y desde dónde sale. Al empezar se elige,
  para todos, el modo: "Viaje completo" o "Juego rápido". Antes de cada
  turno un cartel dice a quién le toca, para que el celular llegue a las
  manos correctas.
- **Salida:** desde San Isidro o desde Martínez.
- **Rutas:** no se eligen al empezar. Cada auto frena en la bifurcación de
  Hudson y ahí su jugador elige, viendo el viaje entero, cuántos casilleros
  le faltan por cada una y cómo es.
  - **Ruta 2:** más corta y más cargada: se atasca más fácil. Atalaya
    (Chascomús) es parada obligatoria.
  - **Ruta 11:** más larga (más casilleros) pero se atasca menos. Pipinas es
    parada obligatoria. Tiene un tramo de ripio que "pronto se va a
    pavimentar": el cartel aparece (un cartel de obra distinto en cada
    turno sobre el ripio, de `content/ripio.csv`), pero el ripio nunca
    cambia.
  - **Tren Constitución - Pinamar:** aparece en la elección, grisado, con un
    sello de cancelado y sus fechas. No se puede elegir.
- **Llegada:** la rotonda de Pinamar, Av. Bunge, De las Artes, De las
  Gaviotas y la casa, cada uno con su casillero.

## Personajes

- **Cada jugador elige quién es** de una lista de personajes, con un
  desplegable. Cualquiera puede elegir a cualquiera.
- **La lista son datos:** nombre, rol y relaciones (pareja, padres, orden
  entre hermanos, o una relación libre), con claves en castellano. La de la
  familia vive en `content/private/personajes.json` y, si existe, reemplaza
  a la genérica de `content/personajes.json`. La cara de cada uno es
  `content/private/caras/<id>.png` (o .jpg); sin foto, el color del
  jugador con la inicial.
- **Género:** cada personaje dice si es femenino o masculino (`genero`,
  `f` o `m`; sin él, masculino). Los textos que nombran a alguien traen
  las dos formas de las palabras que cambian, `{nuevo|nueva}`, y se usa la
  del nombre: en las tarjetas y cartas, la del `{acompañante}` (el jugador
  si viaja solo), también en un resultado que sigue a su consigna. Una
  palabra concuerda siempre con una sola persona: ningún texto junta
  varios nombres con algo que cambie.
- **Acompañantes:** cada auto lleva hasta 4, de la misma lista ("+
  Acompañante"; "Nadie" lo saca). Nadie va en dos autos, ni como jugador
  ni como acompañante: lo que eligió otro auto aparece gris. No cambian
  ninguna regla: se ven sus caras en el cartel del turno, y las tarjetas de
  los casilleros los van a nombrar.
- **El auto:** cada jugador elige su ficha entre 4 autos (rojo, azul,
  amarillo y verde) al anotarse. El que ya eligió otro aparece gris; al
  que se suma le toca el primero libre. El color del auto es el del
  jugador (el aro de su cara). En el mapa el auto mira hacia donde avanza.
  Provisorio: "9" alterna entre el auto y la burbuja con la cara, hasta
  decidir cuál queda.
- **"Nuevo"** (planeado): al final del desplegable, para sumar a un
  invitado con nombre y foto opcional, guardado para las próximas partidas.

## Tablero

- **Un mapa propio**, dibujado desde los datos de OpenStreetMap de
  `content/routes/`: las rutas con su forma real, con el norte arriba (Zona
  Norte arriba a la izquierda, Pinamar abajo a la derecha). Sin internet y
  con la atribución de OpenStreetMap. No se gira: solo se acerca, se aleja
  y se desplaza (pellizco o rueda, arrastre, tocar un casillero). El tren no
  se dibuja. Un botón arriba a la derecha alterna entre ver el viaje
  entero (muestra <->) y volver a seguir al auto del turno (muestra >-<):
  el dibujo dice qué hace el próximo toque.
- **Casilleros:** círculos con color por tipo. Las paradas inventadas se ven
  igual que las reales. Los tramos que comparten las dos rutas (el tronco y
  el final) son una sola línea gris con una sola fila de casilleros; cada
  ruta tiene su color en su propio tramo. Colores y tamaños provisorios en
  `game/map/map_style.tres`, editables en Godot.
- **Nombres según el zoom:** de lejos, la salida, las paradas obligatorias,
  Pinamar y las rutas; más cerca, todos los casilleros con nombre; muy
  cerca, también los pueblos sin casillero, en gris. Si dos nombres se
  pisan, queda el más importante.
- **Un tablero con dos caminos.** Un tronco desde Zona Norte hasta la
  bifurcación de Hudson (la salida a la Autovía 2, después del peaje), la
  Ruta 2 y la Ruta 11 hasta Esquina de Crotto, y un final compartido hasta
  la casa.
- **La forma es real, la distancia es de juego.** Los casilleros caen sobre
  el camino real, anclados a sus paradas, pero cuántos hay se elige para el
  juego (`content/boards/tablero.json`): qué paradas reales tienen casillero
  propio y cuántos casilleros de relleno (camino sin nombre, de menor
  importancia) van antes de cada una. El relleno hace que ir de un punto al
  otro lleve su tiempo y que una tirada no se saltee varios pueblos; va en
  cantidades distintas en cada tramo, para que haya variedad.
- **Relleno con nombre:** cada casillero de relleno toma el nombre de un
  lugar real cercano (pueblo, paraje, arroyo, cruce), si hay uno, y va en su
  km real; si no, sigue sin nombre. Nada inventado. Los lugares están en
  `places` de cada `content/routes/<ruta>.json` (de dónde salen: "Nombres
  reales para el relleno" en `docs/research.md`). Si un tramo tiene más
  lugares que casilleros (en el juego rápido, casi siempre), se usa una parte
  pareja de la lista. Las paradas inventadas tienen prioridad y un lugar a
  menos de 1 km de una no se usa. El casillero sigue siendo relleno: puede
  ser ripio, suerte o desgracia. En el mapa su nombre se ve de cerca, en
  gris.
- **Más uniones y desvíos** (para decidir): caminos reales que podrían
  sumar bifurcaciones, como la RP 36 de El Pato a Pipinas (pasa de la Ruta 2
  a la Ruta 11 sin ripio), la RP 20 y la RP 58 desde Chascomús, o la Av.
  Calchaquí hasta la rotonda de Alpargatas sin pasar por el peaje Hudson.
  Ver "Caminos secundarios" en `docs/research.md`.
- **Dos modos:** "Viaje completo" (unos 80 casilleros por la Ruta 2 y 92 por
  la Ruta 11) y "Juego rápido" (40 y 46: un tercio del relleno). Los mismos
  puntos importantes en los dos.
- **Salida:** un solo casillero, "Zona Norte". San Isidro o Martínez cambia
  solo dónde se dibuja.
- **Paradas inventadas:** se agregan como datos (nombre, ruta, km, tipo y
  lista de tarjetas), una por fila de un CSV, en `content/paradas/` o
  `content/private/paradas/`, sin tocar código. Toman el lugar del casillero de relleno más cercano entre las dos
  paradas que la rodean; si no queda ninguno libre o la parada tiene un
  error, se avisa y no se suma. En el tronco o el final aparecen en los dos
  caminos.

## Salida y tráfico

Entre la pantalla de inicio y el mapa, el celular pasa de mano en mano y
cada jugador planea en secreto su salida: un día de un diciembre genérico
(empieza un lunes; feriado largo del 6 al 8, fiestas el 24, el 25 y el 31) y
una hora. Mientras elige, ve qué tráfico encontraría. Después, con todos
mirando, cada uno tira dos veces: primero el día real, después la hora real,
cada una con su tarjeta ("Se quedaron dormidos", "Se olvidaron las llaves y
tuvieron que volver", salidas anticipadas). Un cartel final muestra cuándo
salió cada familia y con qué tráfico, y después cada uno apuesta en
secreto qué auto llega primero (ver "Apuesta contra el GPS").

- **El día** se corre uno como mucho: el mismo día 60 %, uno después 30 %,
  uno antes 10 %.
- **La hora:** a horario 40 %, de 1 a 3 horas tarde 41 %, 4 o 5 horas
  tarde 4 %, 1 o 2 horas antes 15 %. La hora puede pasar de un día al
  otro.

**El tiempo es la excusa temática; en la práctica todos juegan a la vez, por
turnos, en el mismo tablero.** El día y la hora reales solo definen el
**tráfico** con el que sale cada jugador, que le cambia el dado mientras
está cerca de Buenos Aires:

| Tráfico | Cuándo | Efecto |
|---|---|---|
| Atascado | Feriado largo o fiestas, de 12 a 17 h | −1 al dado en Zona Norte, la autopista y la ruta; la carta "Tráfico atascado" (pierde un turno) entra en su mazo |
| Cargado | Viernes de 14 a 20 h, lunes de 6 a 10 h, feriado largo o fiestas a otra hora | −1 al dado en Zona Norte, la autopista y la ruta |
| Liviano | De 0 a 6 h, en un día que no es feriado ni fiesta | +1 al dado en Zona Norte y la autopista |
| Normal | El resto | Sin efecto |

Si dos filas coinciden, gana la de más arriba.

**El tráfico cambia en el viaje.** Cada jugador lleva su propio nivel, que
arranca con el de su salida. Al pasar por algunos casilleros importantes (la
bifurcación de Hudson, Atalaya o Pipinas y Esquina de Crotto, marcados con
`traffic` en `content/boards/tablero.json`) se vuelve a sortear: un nivel
más liviano 30 %, igual 50 %, un nivel más cargado 20 % (`resort` en
`content/salidas.json`). No depende de la hora ni de la remontada. El
cartel después de moverse dice cómo quedó ("El tráfico se largó: ahora
liviano", "Se cargó el tráfico: ahora cargado", "El tráfico sigue
normal") y el diario de viaje cuenta dónde cambió. También lo mueven
algunas tarjetas (efecto `tráfico`): "Tramo despejado" lo baja un nivel,
"Ruta vacía" lo deja liviano y un camión volcado lo sube uno.

La Ruta 11 baja un nivel el
tráfico en la región de la ruta (se atasca menos). Desde General Madariaga
hasta la casa el tráfico ya no cuenta. El dado modificado nunca baja de 1, y
el cartel del turno dice el tráfico de cada uno y cuánto le cambia el dado.
Las tarjetas están en `content/salidas.csv`; el mes, la tabla y los
efectos, en `content/salidas.json`.
Los números son de arranque y se ajustan jugando.

## Turno

1. Antes de tirar, puede jugar una carta de su mano (una por turno).
2. Tira el dado: gira y para en la tirada, y después suma de a uno cada
   cambio (tráfico, ripio, ganas de hacer pis), con su motivo debajo, en
   rojo si resta y en azul si suma, hasta el número final.
3. Avanza: la ficha salta casillero por casillero con la cámara detrás
   (un toque termina el movimiento). Donde los casilleros quedan casi
   encima (Retiro, la llegada a Pinamar) la cámara se acerca para que
   cada salto se vea, y después vuelve.
4. Resuelve el casillero: si saca tarjeta, la ve y "Seguir".
5. El auto queda a la vista 2 segundos (un toque los saltea), la cámara
   va despacio al auto del que sigue y su cartel entra con un fundido.

Tocar la cara del jugador en el cartel lleva la cámara a su auto.

## Casilleros

| Tipo | Efecto |
|---|---|
| Camino | Nada |
| Suerte | Saca una tarjeta de suerte: casi siempre buena (avanzar, tirar de nuevo, ganar una carta) |
| Desgracia | Saca una tarjeta de desgracia: casi siempre mala (volver, perder un turno) |
| Parada | Saca una tarjeta de esa parada (baño, nafta, foto, parrilla) |
| Parada obligatoria | Se detiene aunque le sobren pasos y saca su tarjeta (Atalaya, Pipinas) |
| Bifurcación | Hudson: se detiene aunque le sobren pasos y elige ruta antes de pasar el turno; al turno siguiente sigue por la elegida |
| Ripio | Ruta 11: −1 al dado del que tira parado en él (`reglas.json`), y el cartel del turno muestra un cartel de obra que promete pavimentar |
| Peaje | Hudson, Samborombón y La Huella: se detiene aunque le sobren pasos. Al turno siguiente tira para pagar (con la remontada, sin tráfico): con el valor del peaje o más (`tablero.json`) vuelve a tirar y avanza; si no, se queda y pasa el turno |

**La tarjeta del casillero:** donde frena el auto (suerte, desgracia, parada
o parada obligatoria; no en camino, ripio, peaje ni bifurcación) sale una
tarjeta. No está sorteada de antemano: se elige en el momento para quien cae,
de la lista de ese casillero, con resultados buenos, neutros y malos: "Las
medialunas salieron calentitas: tirá de nuevo", "Cola para el baño: pierde un
turno", "Sacaron la foto y nada más". El texto puede nombrar a uno de los
acompañantes. Lo que hace: nada, avanzar o volver (nunca detrás de un peaje o
la bifurcación; un número fijo o uno al azar de un rango, "avanzan de 1 a
3"), perder un turno (por quedarse sin nafta, ninguna carta lo salva),
tirar de nuevo, ganar una carta o darle
ganas de hacer pis a alguien del auto (ver "Ganas de hacer pis"). Al que
salió con tráfico atascado, cerca de Buenos Aires, la desgracia le puede
traer "Tráfico atascado: pierde un turno". Todo en `content/tarjetas.csv`.
**Suspenso:** una tarjeta puede tener consigna (columna `consigna`), una
situación que puede salir bien, neutra o mal ("Se viene una nube negra.").
Sale primero sola, con el botón "Cruzar los dedos y ver qué pasa", y al
tocarlo aparece el resultado con lo que hace. Varias tarjetas comparten la
misma consigna con resultados distintos. El resultado ya está sorteado al
caer; solo se muestra después. El diario de viaje cuenta las dos juntas.
**Una vez por partida:** una tarjeta marcada así (columna `una_vez`, con
`si`), como las cosas raras o inquietantes, sale como mucho una vez en
toda la partida, para cualquiera de los jugadores.
Para que no se repitan, una tarjeta que sale descansa 4 sacadas de su lista
antes de poder salir de nuevo (en una lista chica, una menos que las que
tiene; si todas descansan, sale cualquiera). Lo mismo las cartas de la
mano. El número es `decks.rest` en `reglas.json`.
En las paradas de nafta, a veces (30 %, `extra_decks` en `reglas.json`)
sale además una tarjeta de baño, que no mueve el auto: con las dos puede
perder dos turnos, uno por la nafta y otro por el baño.
Suerte y desgracia se reparten sobre el relleno, con cantidades por tramo en
`tablero.json`.

### Ganas de hacer pis

La parada técnica. Pasa poco: hay viajes en los que ni aparece.

- **Cómo llegan:** una tarjeta de desgracia con poco peso ("... se tomó
  medio termo de mate y ya pide parar"), o la carta "Hay que parar a hacer
  pis", jugada contra otro auto.
- **La carta:** "Ganas de hacer pis de Tomi", con el nombre de un
  acompañante (o del jugador, si viaja solo). Se ve primera en la fila de la
  mano, de otro color. No cuenta entre las 3 y no se puede dejar.
- **Resta al dado para avanzar** (no al del peaje), sumada al tráfico y al
  ripio: −1 en sus primeros 3 turnos, −2 en los 3 siguientes y −3 desde ahí.
  Cuentan también los turnos que pierde. El dado nunca baja de 1.
- **Parada técnica:** se juega la carta en lugar de tirar ("Parada
  técnica"): el auto se queda donde está ese turno y se van las ganas. Es la
  carta del turno; el termo no la salva.
- **El baño:** sacar una tarjeta de baño (en las estaciones de nafta, ver
  arriba) saca las ganas sin perder nada más, y por 8 turnos de ese jugador
  no vuelven: ni la tarjeta ni la carta pueden dárselas.
- Nadie tiene dos a la vez. Números en `urge` de `reglas.json`.

### Pagar

**Hoy:** el peaje se paga tirando (ver "Peaje"), o sin tirar con una carta
de plata ("Pagar con la plata de ..."). Cuando no alcanza, el juego dice por
qué, distinto cada vez (`content/peaje.csv`). Lo de abajo está
planeado, para sumar. No solo se pagan los peajes: muchas paradas también
cobran. Nafta, comida, souvenirs, puestos de quesos ruteros; el baño, a
veces (50 % de chance de que haya que pagarlo). Varios de estos puestos
están sueltos en los casilleros de relleno.

- **El dado de pagar:** cuando hay que pagar, cada número del dado vale uno
  menos, así que el 1 vale 0. Un 0 es que no se pudo pagar, y el juego dice
  por qué, distinto cada vez: no pasa la tarjeta, no hay efectivo, tarjeta
  sin fondos (probá otro medio), etc.
- **Segundo intento:** con un 0 se tira de nuevo. Si vuelve a fallar, pierde
  lo que le queda del turno.
- **Salir del atolladero:** en el turno siguiente se resuelve, con una
  explicación graciosa: los acompañantes rompen el chanchito o revisan los
  bolsillos y juntan justo el monto, piden un giro, lavan los platos en el
  restaurante y pierden un turno, etc.
- **Por decidir:** cómo se cruza con el peaje de hoy (el dado contra el
  valor del peaje), qué hace el número una vez que paga (monto o pasos) y
  qué salidas del atolladero cuestan un turno. Los motivos y las salidas son
  listas de texto en `content/`, como las tarjetas de los casilleros.

## Cartas

Máximo 3 en la mano. Se ganan con las tarjetas de los casilleros (suerte y
algunas paradas). Con una cuarta, el jugador elige cuál deja. Se ven en el
panel del turno, las iguales juntas con la cantidad ("×2"): las que se
pueden jugar ahora como botones grandes, las demás chicas y planas.
Tocando cualquiera se ve grande, con "Jugar" (si se puede) o "Volver". Se
juega una por turno, antes de tirar, y después se tira igual.
Todas están en `content/cartas.csv`.

- **Para uno:** "Conozco un atajo" (avanza 3; lo frenan los mismos
  casilleros que al dado, no saca tarjeta donde cae, y en un peaje no se
  puede jugar: primero hay que pagar).
- **Contra otro** (se elige a quién por su cara; el que ya llegó no está):
  "Pinchadura" y "Tráfico atascado" (pierde un turno), "Hay que parar a
  hacer pis" (a alguien de ese auto le dan ganas de hacer pis; el que ya las
  tiene, o pasó por el baño hace poco, sale en gris). El efecto de antes,
  mandar al otro a la parada más cercana, sigue en el juego como
  `a_la_parada` en `cartas.csv`, sin ninguna carta que lo use.
- **Se usan solas:** "Termo lleno" (evita perder un turno por una espera),
  "Rueda de auxilio" (evita perder un turno por una pinchadura), "Plata de
  ..." (paga un peaje sin tirar, desde el botón del peaje). La plata lleva el
  nombre del acompañante que la tiene.

## Situaciones de la familia

Planeado, sin contenido todavía. Son patrones que salen de viajes reales;
cada uno se llena después con casos concretos, como datos.

- **El encargo:** alguien de la familia pide que le traigan algo de un lugar
  puntual del camino (aire embotellado, arena de cierta playa). Para
  cumplirlo hay que frenar ahí: una parada más, que cuesta pasos o turnos.
  Qué se gana al cumplirlo o qué pasa si no, queda por decidir.
- **"¿Me llevás esto?":** cada viaje se aprovecha para llevar y traer
  cosas, y se ha llevado de todo (ropa, bolsos de libros, regalos, un
  gimnasio con pesas). Alguien le pide al conductor que le lleve algo hasta
  el destino, a veces ridículo. Aceptarlo ocupa lugar en el auto y trae
  consecuencias, buenas o malas, según lo que sea.

## Contenido editable

Las tarjetas de salida, las cartas, las tarjetas de los casilleros, los
motivos del peaje, los carteles del ripio y las paradas inventadas son
listas de texto en CSV de `content/`, que se editan a mano o desde una
planilla. La estructura (tablero, reglas, el mes y el tráfico, los
personajes) es JSON. El juego trae un contenido genérico, escrito desde la
investigación del recorrido (las medialunas de Atalaya, la pastelería de
Pipinas, los camiones jaula, el baño de la estación), para reemplazar
después. Lo personal va en `content/private/`: un CSV con el mismo nombre
reemplaza al genérico, y las paradas inventadas se suman. Las tarjetas y
cartas de la familia, además, se bajan de su planilla al abrir el juego
(ver "Ideas de la familia"). Cómo editar cada
cosa: `docs/personalizar.md`.

## Remontada

Las carreras tienen que ser parejas hasta el final: el primer puesto cambia
seguido e ir último no significa haber perdido. Para eso el juego favorece en
secreto a los de atrás y complica un poco al de adelante, como hacen los
juegos de karts con los objetos que reparten según el puesto.

- **Se mide la distancia al primero**, en casilleros (no el puesto): estar
  último pegado al resto no ayuda; estar muy atrás, sí. Cuenta la parte del
  viaje que falta, pasada a casilleros de la ruta más corta de la partida:
  la Ruta 11, más larga, no arranca atrás. Antes de elegir ruta, cuenta el camino más corto. El primero empeora según lo que
  le saca al segundo (con todos empatados, nadie es primero).
- **El dado:** sigue mostrando de 1 a 6, pero las chances cambian. El
  primero saca números bajos un poco más seguido (promedio cerca de 3,2); el
  que va muy atrás, números altos (promedio cerca de 3,9). En el medio, dado
  parejo.
- **Las tarjetas de los casilleros:** las buenas pesan más para los de atrás
  y las malas para el primero (`cards` en `reglas.json`).
- **Las cartas:** el primero recibe cartas más flojas; los de atrás, más
  atajos y cartas contra el primero.
- **Invisible:** no se muestra en ningún lado. La fuerza y las distancias
  están en `content/reglas.json` (fuerza 0 la apaga) y solo actúa con 2
  jugadores o más.

## Victoria

Gana el primero que llega a la casa. Los que le siguen en esa ronda juegan
su turno igual, y si alguno también llega, empata. La partida termina al
cerrar la ronda y el cartel final muestra a todos los ganadores, con fuegos
artificiales de sus colores, y quiénes acertaron la apuesta. Abajo dice
cuánto duró, cuántas rondas hubo y cuántas veces cambió el primero (contado
al final de cada ronda; un empate adelante no cuenta), para anotarlo y
ajustar el equilibrio.

### Diario de viaje

El cartel final tiene "Diario de viaje": una pestaña por auto, primero los
que llegaron, y en cada una lo que le pasó, renglón por renglón, con el km
y el lugar:

- La salida: de dónde, qué día y a qué hora, con quiénes, qué se torció
  del plan y con qué tráfico.
- Los peajes (cada intento que no alcanzó, con su motivo, y con qué pasó),
  la ruta elegida en la bifurcación y las paradas obligatorias.
- Cada tarjeta tal como se leyó, más lo que su texto no dice (la carta que
  ganó, a quién le dieron ganas, quién lo salvó), y lo del baño.
- Las cartas que jugó y las que le jugaron, con lo que hicieron.
- La llegada, con su ronda; el que no llegó, dónde se quedó.
- Al final, por quién apostó y si acertó.

Las tiradas sin nada que contar no entran.

## Ideas de la familia

En la partida, "Tengo una idea" (arriba a la derecha, al lado del botón del viaje) abre
una ventana arriba de la pantalla, para que el teclado del celular no la
tape: un campo grande para escribir la idea, el autor en un desplegable
con los personajes (viene elegido el jugador del turno; si no tiene
personaje, "¿Quién sos?" hasta que se elija), "Enviar" (apagado sin idea
o sin autor) y "Cancelar", que borra la idea y cierra. "Atrás" hace lo
mismo que Cancelar. Nada más: ni ruta, ni casillero, ni fecha.

La idea va a un Google Form que el juego llena por detrás, y de ahí a una
planilla donde Claude la convierte en una tarjeta o una carta. El form
está en `content/private/ideas.json`: sin ese archivo el botón no
aparece.

La planilla es la fuente de las tarjetas y cartas de la familia. Cuando
Fran marca las ideas y pide "procesá las ideas", Claude escribe las
tarjetas, las baja a `content/private/` y las valida (la rutina y sus
criterios están en `.claude/skills/ideas/`). Cómo se edita:
`docs/personalizar.md`.

Las pestañas Tarjetas y Cartas están publicadas en la web como CSV, y el
juego las baja solas cada vez que se abre, por detrás y sin hacer
esperar (10 segundos como mucho por pestaña; no se muestra nada). Así
el contenido se itera de partida a partida sin exportar un APK. Lo que
llega se valida: una fila rota se saltea, y si no queda ninguna buena o
lo que llega no es la pestaña, no se usa. Lo bueno se guarda en el
celular (`user://contenido/`) y vale desde la próxima partida, o desde la
que todavía no empezó. Sin señal, la última copia guardada; sin ninguna,
lo que trae el APK.

Al tocar "Enviar", la idea se guarda en el celular en ese instante y sale
el cartel "Enviado" por 3 segundos; el envío sigue por detrás, con el
nombre del personaje como autor. Sin señal, la idea espera y se manda
sola al abrir el juego o con la próxima idea. Si Google contesta mal (el
form se borró o se cerró), sale "Error de envío" y la idea también
queda guardada para más adelante. Ninguna idea se descarta.

## Equilibrio

Elegir ruta no decide la partida: más casilleros en la Ruta 11 contra menos
atascos. La remontada se ajusta jugando: que el primero cambie seguido, sin
que ir adelante dé lo mismo. Se ajusta jugando; el simulador queda para más adelante.

## Pantalla y plataforma

Vertical (720x1280), para un celular que se pasa de mano en mano. Exportación
a Android; más adelante también en PC.

El botón "atrás" de Android (Escape en la PC) hace lo mismo que "Volver" de
cada pantalla. En la partida pregunta antes de salir ("¿Salir de la
partida?"), y en el título cierra el juego. En la salida, una vez que alguien
eligió, no hace nada, para no perder lo elegido.

## Más adelante

Ideas que quedaron fuera de la versión de 1 o 2 días: el perseguidor (el
embotellamiento), la banquina con grúa, la trivia, el clima de varios turnos,
el candado de la casa, las ciudades con taller, el reloj con minutos por
casillero, un editor de cartas dentro del juego, el simulador de equilibrio,
el arte del mapa, el minijuego de esquivar pozos y la vuelta (Pinamar a Zona
Norte). El amigo invisible quedó descartado.

### Camino fantasma

Un camino de tierra que no se ve hasta caer en él, hecho de misterio y
leyendas. Ya está en el juego (falta probarlo jugando). Es un easter egg:
un atajo enorme y raro, con su propia atmósfera.

- **Dónde:** al empezar la partida se sortea qué dos casilleros une. Une
  dos casilleros de la misma ruta o de la Ruta 2 y la 11, en la parte
  central del mapa y antes de General Madariaga. Los dos son casilleros
  de relleno, nunca uno importante (peaje, parada, bifurcación).
- **Cómo se encuentra:** cayendo justo en la entrada. Lo usa solo el
  primero que lo encuentra, si alguien lo encuentra.
- **Cómo aparece:** con un fundido que crece desde la entrada hasta la
  salida, y solo en el turno de ese jugador.
- **Adentro:** 3 casilleros (uno, el del medio, uno). En la niebla el
  auto avanza de a un casillero por turno, sin dado. En el del medio el
  motor se apaga y espera un turno. Cuando arranca, sigue hasta la
  salida.
- **Al salir** desaparece, también del mapa.
- **Sus propias tarjetas:** niebla, formas que se mueven, algo que falta
  o algo que sobra, un terror cósmico apenas sugerido. Se cuenta en el
  diario de viaje, y las fotos siempre salen borrosas, corridas o no se
  entienden.

**La cuenta** (el dado de 6 avanza 3,5 en promedio):
- Con n casilleros adentro, el camino fantasma lleva n + 2 turnos: n + 1
  para moverse hasta la salida y 1 de espera. Con 3 casilleros, 5 turnos.
- Por la ruta, D casilleros llevan unos D ÷ 3,5 turnos. Para llegar en la
  mitad de tiempo, n = D ÷ 7 − 2: con 3 casilleros, la entrada y la
  salida están a 30 o 35 casilleros por la ruta (de 8,5 a 10 turnos), y
  ahorra unos 30.
- Cada vez que un auto pasa por la entrada cae justo ahí en 2 de cada 7
  veces. Con 4 autos por la misma ruta, alguien lo encuentra en 3 de cada
  4 partidas. Para que sea más raro, puede no existir en todas las
  partidas (por ejemplo, en la mitad, con la chance en `reglas.json`).
