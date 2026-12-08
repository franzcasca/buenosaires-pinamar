# Diseño

## Idea

Un juego de tablero digital, competitivo, para jugar en familia en un mismo
celular. Cada jugador viaja entre Zona Norte (Buenos Aires) y Pinamar en su
vehículo. Gana quien llega primero con el código del candado de la casa
completo.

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
    cruce con la RP 36. Tiene un tramo de ripio cerca de Punta del Indio que
    "pronto se va a pavimentar": el cartel de la obra aparece en el tablero,
    pero el ripio nunca cambia.
  - **Tren Constitución - Pinamar:** aparece en la elección, grisado, con un
    sello de cancelado y sus fechas. No se puede elegir. Su vía se ve en el mapa
    como una línea fantasma.
- **Regiones (5):** Zona Norte y General Paz; autopista y conurbano; la ruta
  elegida; Interbalnearia o Madariaga; Pinamar, cuadra por cuadra hasta la casa.
  La rotonda de Pinamar es un casillero especial de esperanza.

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
| Ripio | Tramo sin asfalto (Ruta 11, Punta del Indio): se avanza más lento y es más fácil pinchar |
| Ciudad con taller | Ciudades grandes del camino (Dolores, Chascomús, La Plata, Madariaga). Cerca de un taller es más fácil salir de la banquina |
| Evento | Situaciones de viaje: lluvia por varios turnos, parada para hacer pis, control policial |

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

Gana quien llega primero al destino con los 5 números del candado. Quien llega
sin todos los números se queda buscando la llave: cada turno tira para encontrar
uno de los que le faltan.

## Equilibrio

La regla: elegir ruta no decide la partida. Distancia, obstáculos y boosts se
reparten distinto en cada ruta, pero un simulador debe mostrar que Ruta 2 y
Ruta 11 ganan 50 % +- 3 % de las veces, de ida y de vuelta.

## Personalización

Todo lo que dice el juego es dato editable: casilleros, cartas, trivia,
eventos, personajes (cara desde una foto, nombre) y vehículos (autos,
camionetas, micros). El contenido versionado es genérico; el personal va en
`content/private/` mientras el repo sea público.

## Pantalla y plataforma

Vertical (720x1280), para un celular que se pasa de mano en mano. Exportación a
Android y/o web.
