# Arte de la interfaz: pedido para ChatGPT

Los botones del juego son rectángulos dibujados por Godot y los pocos
íconos son de trazo. Se reemplazan por arte en el estilo de la caja
(`game/ui/box_cover.webp`). El texto de los botones lo sigue poniendo el
código: del arte solo hacen falta los fondos.

## Cómo usarlo

1. En ChatGPT, adjuntá `game/ui/box_cover.webp` y pegá el prompt de abajo.
2. Bajá la lámina como PNG y revisá que el fondo sea transparente de
   verdad (sin un damero dibujado) y que ninguna pieza toque a otra.
3. Si una pieza sale mal, pedila sola: "Rehacé solo la pieza 3, mismo
   estilo, fondo transparente."

## Prompt

```text
Diseñá una lámina de piezas de interfaz para un juego de tablero digital
para celular (pantalla vertical). La imagen adjunta es la caja del juego:
sacá el estilo de ahí. Todas las piezas tienen que verse de la misma serie.

Reglas:
- Fondo 100 % transparente (PNG con alfa). No dibujes un damero ni un
  color de fondo.
- Sin texto, letras ni números en ninguna pieza. Sin rótulos.
- Cada pieza separada de las demás, con espacio transparente alrededor.
  Ordenadas en grilla, en el orden de la lista.
- Vista de frente, plana, sin perspectiva.
- Los fondos de botón y el panel se estiran a cualquier tamaño: el centro
  es liso y parejo, y la decoración va solo en el borde y las esquinas.

Piezas:
1. Fondo de botón principal, alargado (4:1). El juego le escribe encima
   en blanco.
2. El mismo botón principal, presionado (misma forma, más hundido).
3. Fondo de botón secundario, alargado (4:1), claro. El juego le escribe
   encima en azul oscuro.
4. El mismo botón secundario, elegido o presionado (misma forma, oscuro
   para texto blanco).
5. Fondo de botón apagado, alargado (4:1), gastado y sin color.
6. Fondo de botón redondo, para llevar un ícono adentro (1:1).
7. Panel o cartel de papel crema, rectangular (4:3), para textos.
8. Ícono: mapa plegado.
9. Ícono: ver el viaje entero (flechas hacia afuera).
10. Ícono: seguir al auto (auto chico con una mira).
11. Ícono: más.
12. Ícono: menos.

Los íconos 8 a 12 van adentro del botón redondo (pieza 6), con un solo
color fuerte y silueta clara: se ven a unos 40 px.
```

## Qué es cada pieza en el juego

| Pieza | Reemplaza |
| --- | --- |
| 1, 2 | Jugar, Arrancar, Seguir, Tirar el dado, Enviar |
| 3, 4 | Volver, Cancelar, Menú, opciones elegibles (modo, salida, pestañas, días) |
| 5 | cualquier botón que no se puede tocar |
| 6 | botones de mapa, más, menos y todo el viaje |
| 7 | los carteles (turno, tarjeta, salir, idea) |
| 8 | `game/ui/map_icon.svg` |
| 9, 10 | `game/map/whole_trip.svg` y su otro estado |
| 11, 12 | los botones "+" y "−" |

Al integrarlas: cada pieza a `game/ui/art/`, los fondos como
`StyleBoxTexture` en `game/ui/theme.tres` (cortados en 9 partes) y los
íconos como `Button.icon`.
