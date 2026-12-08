# Diseño

## Idea

Un juego de tablero digital, competitivo, para jugar en familia en un mismo
celular. Cada jugador viaja entre Zona Norte (Buenos Aires) y Pinamar en su
vehículo. Cada uno sale cuando puede, no cuando quiere, y lleva su propio
reloj. Gana quien tarda menos en llegar.

El juego nace de una tradición navideña de la familia, el amigo invisible: cada
viajero lleva un regalo y los cruces en la ruta lo ponen en juego.

Mecánicas inspiradas en juegos de tablero de carrera clásicos: un tablero por
regiones con un perseguidor, refugios, trivia y cartas que se guardan; bifurcaciones
con riesgo distinto; obstáculos y remedios que se juegan contra otros. Arte,
nombres y textos propios.

## Partida

- **Jugadores:** de 1 a 4, por turnos, pasándose el celular.
- **Antes de empezar:** ida (Zona Norte a Pinamar) o vuelta; punto de partida en
  Zona Norte (San Isidro, Martínez u otros); y para cada jugador, su cara, su
  vehículo y su ruta.
- **Rutas:**
  - **Ruta 2:** más corta, con obstáculos más fuertes. Atalaya (Chascomús) es
    un refugio y parada obligatoria.
  - **Ruta 11:** más larga, con más boosts. Su parada gastronómica
    obligatoria es Pipinas (la pastelería del pueblo), 9 km adentro desde el
    cruce con la RP 36. Tiene 73 km de ripio entre Magdalena y el cruce con la
    RP 36 que "pronto se van a pavimentar": el cartel de la obra aparece en el
    tablero, pero el ripio nunca cambia.
  - **Tren Constitución - Pinamar:** aparece en la elección, grisado, con un
    sello de cancelado y sus fechas. No se puede elegir. Su vía se ve en el mapa
    como una línea fantasma.
- **Regiones (5):** Zona Norte y General Paz; autopista y conurbano; la ruta
  elegida; Interbalnearia o Madariaga; Pinamar, cuadra por cuadra hasta la casa.
  La rotonda de Pinamar es un casillero especial de esperanza.
- **Todos a la vez, cada uno en su tiempo:** los jugadores juegan por turnos
  en el mismo tablero, pero cada uno con su día, su hora de salida y su reloj.
  Como gana el que tarda menos, llegar primero al casillero final equivale a
  ganar.

## Tablero

- **Un mapa propio**, dibujado desde los datos de OpenStreetMap de
  `content/routes/`: las rutas con su forma real, girado para la pantalla
  vertical (Zona Norte arriba, Pinamar abajo). Sin Google Maps, sin
  internet.
- **La forma es real, la distancia es de juego.** Los casilleros caen sobre
  el camino real, anclados a sus paradas, pero cuántos hay en cada región se
  elige para el juego y el equilibrio.
- **Partidas de 30 a 45 minutos:** unos 50 casilleros por ruta para
  arrancar, a ajustar con el simulador.
- **Paradas inventadas:** se agregan como datos (nombre, tipo, ruta, km) sin
  tocar código; las de la familia, en `content/private/`.
- Zona Norte y Pinamar son chicas a escala del viaje: la cámara se acerca.

## Salida

Salir es todo un tema.

1. **El plan:** cada jugador elige en secreto el día del mes y la hora a la
   que quiere salir.
2. **El día:** una primera tirada decide el día real de partida contra el
   planeado: el mismo día, antes o después. Con las demoras y adelantos se
   puede terminar saliendo en cualquier momento del mes.
3. **La hora:** justo antes de que el auto se ponga en movimiento, una segunda
   tirada decide la hora real contra la planeada.
4. **Las tarjetas:** cada resultado viene con una situación cotidiana que
   demora o adelanta: "Se quedaron dormidos" (más probable si el plan era
   salir muy temprano), "Se olvidaron las llaves y tuvieron que volver", y
   también salidas anticipadas.
5. **El resultado:** la hora y el día en que realmente sale definen su
   tránsito. Cada jugador hace lo que puede con lo que le tocó.

Salir el día planeado y a la hora planeada siempre es posible, y no es raro:
en las dos tiradas, "a horario" tiene una probabilidad alta (a calibrar en el
simulador).

### El mes

Un mes genérico, sin nombre, con sus días de la semana, feriados puente y
fiestas. El tránsito depende del día y la hora de cada jugador:

- **Mucho tránsito:** viernes a la tarde, lunes temprano, los días alrededor
  de un feriado largo y de las fiestas, sobre todo entre el mediodía y las
  17 h.
- **Poco tránsito:** la madrugada y los días comunes de semana.

El tránsito cambia lo que cuesta avanzar y qué tan agresivo es el
embotellamiento (el perseguidor) de ese jugador. El calendario y las tarjetas
de salida son datos editables en `content/`.

### El reloj

Cada jugador lleva su reloj, que arranca en su hora real de salida: la
demora no suma tiempo de viaje, pero lo hace salir en otro momento, con otro
tránsito. Avanzar
por los casilleros, las paradas obligatorias, el ripio, la banquina y los
eventos le suman minutos según el tránsito de su momento. El reloj puede pasar
de un día al siguiente.

## Turno

1. El jugador tira el dado y avanza.
2. Resuelve el casillero.
3. Puede jugar una carta de su mano.
4. Su perseguidor (el embotellamiento) tira su dado y avanza. Si lo alcanza,
   queda varado en la banquina.

## Casilleros

| Tipo | Efecto |
|---|---|
| Suerte | Avanza, gana un número del candado o una carta |
| Desgracia | Retrocede, pierde turnos o queda varado |
| Trivia | El siguiente jugador le lee una pregunta. Si acierta, vuelve a tirar; si falla, pierde el turno y el perseguidor se acerca |
| Refugio | Estaciones de servicio, paradores y parrillas al costado del camino. Ahí el perseguidor no lo alcanza |
| Parada obligatoria | Hay que detenerse aunque sobren pasos (Atalaya en la Ruta 2, Pipinas en la Ruta 11) |
| Ripio | Tramo sin asfalto (Ruta 11, de Magdalena al cruce de Pipinas): se avanza más lento y es más fácil pinchar |
| Ciudad con taller | Ciudades grandes del camino (Dolores, Chascomús, La Plata, Madariaga). Cerca de un taller es más fácil salir de la banquina |
| Evento | Situaciones de viaje: lluvia por varios turnos, parada para hacer pis, control policial |

## Cruces y amigo invisible (borrador)

Cada viajero lleva un regalo del amigo invisible, sin que nadie sepa para
quién es. Cuando un jugador cae en un casillero donde ya hay otro, el que
estaba antes ve un espejismo del recién llegado (o piensa en él) y tiene que
hacer algo. Ideas en estudio, sin decidir:

- **Nombres:** cada jugador tiene tarjetas con los nombres de toda la familia.
  Al ser cruzado entrega uno, que se hace público. No puede entregar el nombre
  del destinatario de su regalo mientras le queden otros.
- **Prenda:** contar una anécdota del recién llegado.
- **Invisibilidad:** cada jugador tiene 3 tarjetas de invisibilidad. Puede
  entregarle una al recién llegado o usarla para evitar una prenda.

Los nombres y las caras de la familia van en `content/private/`.

## Cartas

Máximo 3 en la mano.

- **Remedios:** rueda de auxilio (anula una pinchadura), termo lleno, paraguas.
- **Escapes:** salir de la banquina, ir al refugio más cercano, "conozco un atajo".
- **Contra otros:** pinchadura, lluvia, "hay que parar a hacer pis".

## Banquina

Quien queda varado sale de una de tres maneras: esperando (pierde turnos),
llamando a un pariente (otro jugador decide si lo ayuda) o girando la ruleta
del auxilio mecánico. Cada vez suma una marca. Con 3 marcas, la grúa lo lleva
al principio de la región. Nadie queda eliminado.

## Victoria

Gana quien tarda menos desde que sale hasta que llega a la casa, medido en su
propio reloj. Quien llega sin los 5 números del candado se queda buscando la
llave: cada turno tira para encontrar uno de los que le faltan, y el reloj
sigue corriendo.

## Equilibrio

La regla: elegir ruta no decide la partida. Distancia, obstáculos y boosts se
reparten distinto en cada ruta, pero un simulador debe mostrar que Ruta 2 y
Ruta 11 ganan 50 % +- 3 % de las veces, de ida y de vuelta.

## Personalización

Todo lo que dice el juego es dato editable: casilleros, cartas, trivia,
eventos, tarjetas de salida, el calendario del mes, personajes (cara desde una foto, nombre) y vehículos (autos,
camionetas, micros). El contenido versionado es genérico; el personal va en
`content/private/` mientras el repo sea público.

## Pantalla y plataforma

Vertical (720x1280), para un celular que se pasa de mano en mano. Exportación a
Android y/o web.
