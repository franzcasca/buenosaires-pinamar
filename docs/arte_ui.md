# Arte de la interfaz: pedido para ChatGPT

Todo lo que hoy son botones dibujados por Godot (rectángulos con borde) e
íconos de trazo se reemplaza por arte en el estilo de la caja
(`game/ui/box_cover.webp`). Este documento es el pedido: qué piezas hacen
falta, de qué forma y con qué reglas, para que salgan listas para cortar y
usar.

No entran acá: la caja, el ícono de la app, los autos (`game/play/cars/`)
ni las caras. Ya existen.

## Cómo usarlo

1. Abrí un chat nuevo en ChatGPT con generación de imágenes.
2. Adjuntá `game/ui/box_cover.webp` (la referencia de estilo) y, si querés,
   `game/play/cars/blue.png` (la escala de "pieza de juego").
3. Pegá el **bloque común** y abajo el bloque de **una** lámina. Una lámina
   por mensaje: con más de 30 piezas por imagen salen chicas, se repiten o
   se mezclan.
4. Para las láminas siguientes, en el mismo chat: "Misma serie, mismo
   estilo. Ahora la lámina N:" y el bloque de esa lámina. Así se mantiene el
   estilo.
5. Bajá cada lámina como PNG. Revisá que el fondo sea transparente de
   verdad (que no haya un damero dibujado) y que ninguna pieza toque a otra.
6. Dejalas en `content/private/arte/` o pasámelas: se cortan por las zonas
   transparentes, así que el orden exacto no importa, pero ayuda.

Si alguna pieza sale mal, pedila sola: "Rehacé solo la pieza I09, mismo
estilo, mismo tamaño, fondo transparente."

## Bloque común (pegar siempre)

```text
Vas a diseñar el arte de la interfaz de un juego de tablero digital para
celular (pantalla vertical, 720x1280). La imagen adjunta es la caja del
juego: definí vos el estilo a partir de ella (ilustración cálida, de caja
de juego de mesa de los 70 y 80, colores de ruta argentina en verano:
cielo celeste, crema, rojo, verde de campo, madera, papel). Todas las
piezas de todas las láminas tienen que verse de la misma serie.

Reglas técnicas, todas obligatorias:
- Fondo 100 % transparente (PNG con canal alfa). No dibujes un damero ni
  un color de fondo: el fondo no existe.
- Ninguna pieza lleva texto, letras ni números, salvo que la pieza lo pida
  (los números del escudo de ruta y los puntos del dado). El juego escribe
  los textos encima.
- Cada pieza aislada, con un margen transparente amplio alrededor (al
  menos 5 % del ancho de la imagen). Ninguna pieza toca ni se superpone a
  otra. Sin rótulos, sin numeración, sin flechas de referencia.
- Ordenalas en grilla, fila por fila, en el orden de la lista.
- Vista frontal y plana, sin perspectiva ni rotación. Sombra solo si
  queda dentro de la pieza y es igual en todas.
- Siluetas claras: se ven chicas en un celular.

Reglas de los fondos estirables (botones, paneles, campos): el juego los
estira a cualquier ancho y alto cortándolos en 9 partes. Por eso:
- Toda la decoración va en las 4 esquinas y en el borde. El centro es liso
  y parejo (color plano o textura muy suave y uniforme), sin dibujos, sin
  degradés de un lado al otro, sin brillo en un solo lugar.
- Los 4 bordes son iguales en todo su largo (sin un detalle en la mitad
  de un lado).
- Las variantes de una misma pieza (normal, presionado, apagado) tienen
  exactamente la misma forma y tamaño; cambian el color y la profundidad.
```

## Lámina 1: botones y campos

Fondos estirables, sin texto. El texto lo pone el juego con el color que
dice la columna "Texto encima", así que el centro tiene que contrastar con
ese color.

| Id | Pieza | Proporción | Texto encima | Dónde se usa |
| --- | --- | --- | --- | --- |
| B01 | Botón principal, normal | 4:1 | blanco | Jugar, Arrancar, Seguir, Tirar el dado, Enviar, Listo, Al mapa |
| B02 | Botón principal, presionado | 4:1 | blanco | el mismo al tocarlo: más hundido |
| B03 | Botón principal, apagado | 4:1 | azul oscuro tenue | el mismo cuando no se puede tocar: gastado, sin color |
| B04 | Botón secundario, normal | 4:1 | azul oscuro | Volver, Cancelar, Menú, Salir al menú, Pagar con la plata |
| B05 | Botón secundario, presionado | 4:1 | blanco | al tocarlo |
| B06 | Botón secundario, apagado | 4:1 | azul oscuro tenue | cuando no se puede tocar |
| B07 | Opción sin elegir | 3:1 | azul oscuro | modo de juego, desde dónde sale, pestañas del diario, cartas para dejar, rutas en la bifurcación |
| B08 | Opción elegida | 3:1 | blanco | la misma opción marcada: claramente distinta de B07 |
| B09 | Opción apagada | 3:1 | azul oscuro tenue | opción que no se puede elegir |
| B10 | Botón redondo de ícono, normal | 1:1 | (lleva un ícono de la lámina 3) | mapa, más, menos, todo el viaje |
| B11 | Botón redondo de ícono, presionado | 1:1 | (ícono) | al tocarlo |
| B12 | Día del calendario, normal | 7:5 | azul oscuro o rojo (feriados) | grilla del mes en la salida |
| B13 | Día del calendario, elegido | 7:5 | blanco | el día marcado |
| B14 | Carta guardada, normal | 2:1 | azul oscuro, letra chica | las cartas en la mano del que juega, abajo del cartel del turno |
| B15 | Carta guardada, urgente | 2:1 | azul oscuro | la carta "Ganas de hacer pis", que tiene que resaltar (amarillo) |
| B16 | Campo para escribir o elegir | 6:1 | azul oscuro | listas de personajes, autor de la idea, texto de la idea (estirado alto) |

Notas para la lámina 1:

- B01 a B09 son la familia de botones: mismo radio de esquina, mismo tipo
  de borde. El principal llama la atención más que el secundario.
- B10 y B11 son redondos (o cuadrados muy redondeados) y no se estiran: se
  ven a 72x72 en el juego.
- B14 y B15 parecen una carta de juego chiquita acostada, pero el centro
  queda liso para el nombre de la carta.
- B16 parece un campo de formulario en papel: claro, con línea o borde
  abajo.

## Lámina 2: paneles, carteles y sellos

| Id | Pieza | Proporción | Texto encima | Dónde se usa |
| --- | --- | --- | --- | --- |
| P01 | Cartel general | 4:3 | azul oscuro | cartel del turno ("Le toca a ..."), bifurcación, salir de la partida, "Tengo una idea", cada auto en "¿Quiénes viajan?" |
| P02 | Tarjeta buena | 5:4 | azul oscuro | la tarjeta que sale al caer en un casillero, si es buena: detalle verde |
| P03 | Tarjeta neutra | 5:4 | azul oscuro | la misma, neutra: detalle celeste o crema |
| P04 | Tarjeta mala | 5:4 | azul oscuro | la misma, mala: detalle rojo |
| P05 | Panel del dado | 1:1 | número grande | recuadro donde cae el dado (lleva una cara de la lámina 4) |
| P06 | Cartel de obra | 4:1 | negro | cartel del ripio ("Pronto se pavimenta."): chapa amarilla o naranja de obra vial, sin patas |
| P07 | Sello de goma | 5:2 | rojo | sello "CANCELADO" sobre el tren: solo el marco del sello, tinta roja gastada, sin letras |
| P08 | Cinta de ganador | 5:1 | azul oscuro o blanco | cartel final "¡Ganó ...!": cinta como la de "The Cascas' Edition" de la caja, con el centro liso |
| P09 | Pestaña | 3:1 | azul oscuro | pestañas del diario de viaje (abierta arriba, pegada al panel) |

Notas para la lámina 2:

- P01 a P04 se estiran a cualquier tamaño (de 260 a 640 de ancho, alto
  según el texto). Papel o cartón crema con borde ilustrado; nada de
  dibujos en el medio.
- P02 a P04 son la misma tarjeta, solo cambia el color del borde o de una
  franja en el borde.
- P08 se estira solo a lo ancho: las puntas de la cinta van a los costados.

## Lámina 3: íconos de la interfaz

Íconos sueltos, cuadrados (1:1), que se ven entre 40 y 56 px en el
celular. Un solo color fuerte con detalle mínimo, o ilustrados pero con
silueta muy clara. Todos con el mismo grosor de línea y el mismo estilo.

| Id | Ícono | Dónde se usa |
| --- | --- | --- |
| I01 | Mapa plegado | botón "Ver el mapa" en la portada |
| I02 | Ver todo (cuatro flechas hacia afuera o marco que se abre) | ver el viaje entero en el mapa |
| I03 | Seguir al auto (auto chico con mira o con flecha) | volver a seguir al auto del turno |
| I04 | Avanzar (triángulo de play) | recorrer el mapa solo |
| I05 | Parar (dos barras de pausa) | frenar el recorrido |
| I06 | Más | sumar jugador, sumar hora |
| I07 | Menos | restar jugador, restar hora |
| I08 | Volver (flecha a la izquierda) | todos los "Volver" |
| I09 | Tengo una idea (lamparita) | botón de ideas en el mapa |
| I10 | Sumar acompañante (persona con un más) | "+ Acompañante" |
| I11 | Dado | "Tirar el dado" |
| I12 | Plata (billete argentino genérico, sin cara ni texto) | "Pagar con la plata" |
| I13 | Diario de viaje (libreta con elástico) | "Diario de viaje" |
| I14 | Jugar de nuevo (flecha circular) | "Jugar de nuevo" |
| I15 | Menú (tres líneas o lista) | "Menú", "Salir al menú" |
| I16 | Enviar (sobre o avión de papel) | "Enviar" la idea |
| I17 | Cancelar (cruz) | "Cancelar" |
| I18 | Desplegar (flecha en V hacia abajo) | listas desplegables |
| I19 | Reloj | la hora de salida |
| I20 | Calendario de hoja | el día de salida |
| I21 | Pasar el celular (mano dando un celular) | "Pasale el celu a ..." |
| I22 | Copa | ganador |
| I23 | Tránsito liviano (semáforo en verde) | cómo salen |
| I24 | Tránsito normal (semáforo en amarillo) | cómo salen |
| I25 | Tránsito pesado (semáforo en naranja o dos autos pegados) | cómo salen |
| I26 | Tránsito atascado (semáforo en rojo o fila de autos) | cómo salen |
| I27 | Escudo de la Ruta 2, con el número 2 | opción de ruta en la bifurcación |
| I28 | Escudo de la Ruta 11, con el número 11 | opción de ruta en la bifurcación |
| I29 | Tren de pasajeros de frente | opción del tren (cancelado) |

Los escudos I27 e I28 siguen el estilo de los carteles de ruta de la caja.

## Lámina 4: casilleros del mapa y caras del dado

Los casilleros son fichas redondas (discos, 1:1) que se ven entre 28 y 44
px sobre un mapa claro. Cada una con un color de fondo propio y un símbolo
blanco o muy claro adentro, todas con el mismo borde. Tienen que
distinguirse entre sí aun chiquitas.

| Id | Casillero | Símbolo sugerido |
| --- | --- | --- |
| C01 | Camino (sin nada) | disco liso, gris o crema, sin símbolo |
| C02 | Parada (saca tarjeta) | cartel de parada o taza |
| C03 | Parada obligatoria | mano de "pare" o banderín |
| C04 | Bifurcación | cartel con dos flechas (Y) |
| C05 | Peaje | barrera a rayas rojas y blancas |
| C06 | Ripio | piedritas o cono de obra |
| C07 | Suerte | trébol de cuatro hojas |
| C08 | Desgracia | nube con rayo |
| C09 | Salida | bandera a cuadros o casa de ciudad |
| C10 | Llegada (la casa en la playa) | casita con pino y mar |
| D1 a D6 | Caras del dado | dado de frente, una cara por pieza, puntos de 1 a 6, como el dado de la caja |

## Lámina 5: mazos de tarjetas y cartas guardables

Íconos cuadrados (1:1) que van arriba de la tarjeta que sale (mazos) y en
las cartas que se guardan en la mano. Un poco más ilustrados que los de la
lámina 3: se ven a unos 80 px.

| Id | Mazo | Qué dibujar |
| --- | --- | --- |
| M01 | Suerte | herradura o trébol |
| M02 | Desgracia | nube negra con lluvia |
| M03 | Nafta | surtidor de nafta |
| M04 | Foto | cámara de fotos |
| M05 | Parrilla | parrilla con chorizos |
| M06 | Atalaya (parada de medialunas) | bolsa de papel con medialunas |
| M07 | Pipinas (pueblo de la Ruta 11) | almacén de pueblo o tanque de agua |
| M08 | Baño | puerta de baño o rollo de papel |
| M09 | Atascado | auto hundido en barro |

| Id | Carta guardable | Qué dibujar |
| --- | --- | --- |
| K01 | Conozco un atajo | cartel con flecha que dobla |
| K02 | Termo lleno | termo y mate |
| K03 | Rueda de auxilio | rueda |
| K04 | Plata de alguien | billetes doblados |
| K05 | Pinchadura | clavo y goma pinchada |
| K06 | Hay que parar a hacer pis | cartel de baño en la ruta |
| K07 | Tránsito atascado | fila de autos |
| K08 | Ganas de hacer pis | gotita con cara apurada (simpático, nada grosero) |

## Al recibir las láminas

Esto es para quien las integre, no para ChatGPT.

- Corte: por islas de píxeles no transparentes, en el orden de la grilla.
  Cada pieza a `game/ui/art/<id>.png` (por ejemplo `B01.png`).
- Botones, paneles y campos (B, P): `StyleBoxTexture` en
  `game/ui/theme.tres`, con márgenes de 9 partes medidos en cada pieza.
  Los colores de texto del tema se ajustan a la columna "Texto encima".
- Íconos (I): `Button.icon` con `expand_icon`, en lugar del texto o junto a
  él. Reemplazan `game/ui/map_icon.svg` y `game/map/whole_trip.svg`.
- Casilleros (C): textura por tipo en `map_tiles.gd`, en lugar del círculo
  de color.
- Mazos y cartas (M, K): ícono en el cartel de la tarjeta y en las cartas
  de la mano. Conviene que el ícono de cada mazo y carta se elija por dato
  (`content/`), no por código.
