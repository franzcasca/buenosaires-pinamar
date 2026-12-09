# Plan

Pasos chicos, cada uno verificable y con su commit. Marcá `[x]` al terminar,
en el mismo cambio. Cada fase deja el juego andando (`tools/verify.ps1` en
verde).

## Fase 0. Infraestructura

- [x] Proyecto Godot 4.7.2 (GL Compatibility, vertical 720x1280, warnings como errores)
- [x] gdUnit4 6.2.2, smoke test y `tools/verify.ps1`
- [x] `AGENTS.md`, `CLAUDE.md`, este plan, `GDD.md`, `research.md`
- [x] CI en GitHub Actions: tests y smoke test
- [x] Primer push a `franzcasca/buenosaires-pinamar` (desde GitHub Desktop); CI en verde
- [ ] Decidir si el repo pasa a privado (hoy es público: ver `AGENTS.md`)

## Fase 1. Investigación del recorrido

Resultado: `docs/research.md` completo y `content/routes/*.json` con los datos.

- [x] Ruta 2: pueblos, km, peajes y paradas, de Zona Norte a Pinamar
- [x] Ruta 11: ídem (La Plata, Magdalena, Punta Indio, Pipinas, General Conesa...)
- [x] Tramo final en Pinamar: rotonda, Bunge, De las Artes, De las Gaviotas
- [x] Puntos de partida en Zona Norte (San Isidro y Martínez; se suman otros en `partidas.json`)
- [x] Tren Constitución - Pinamar: recorrido, estaciones, fechas de suspensión y cancelación
- [x] Geometría desde OpenStreetMap (con atribución); Google Maps solo como referencia

## Fase 2. Versión de 1 o 2 días

Se lleva paso a paso en `reports/guia_tablero.md` (local, no se publica). El
alcance está en el GDD.

- [x] Tablero como datos, con paradas inventadas sumables sin tocar código
- [x] Mapa propio desde OSM: rutas con su forma real y casilleros encima
- [x] Partida jugable: 1 a 4 jugadores, caras, ruta, dado, llegada y ganador
- [x] Salida (día y hora) y tránsito como modificador del dado (el mazo, con las cartas)
- [x] Un tablero con bifurcación en Hudson (la ruta se elige ahí), el doble de casilleros y dos modos: viaje completo y juego rápido
- [x] Peajes que se pagan con el dado, acompañantes y empate en la misma ronda
- [x] Casilleros con tarjetas (la ruleta de las paradas), mano de 3 cartas, plata en el peaje
- [x] Investigar nombres reales para el relleno y caminos secundarios (`research.md`); la rotonda de Alpargatas
- [x] Relleno con nombre: cada casillero de relleno toma el lugar real más cercano de su tramo, como datos
- [ ] Decidir qué uniones y desvíos reales suman bifurcaciones (RP 36, RP 20, RP 58, Calchaquí)
- [x] Contenido genérico editable a mano y `docs/personalizar.md`
- [x] APK de Android, botón "atrás", pantalla final con duración y diario de viaje
- [x] Tarjetas con suspenso: la consigna primero y el resultado al tocar
- [x] Género en los textos: cada personaje es femenino o masculino y las palabras que cambian traen las dos formas ("vuelve como nuevo/nueva")
- [ ] Primera partida en familia (30 a 45 minutos) y ajustes con sus números

## Personajes

Ver "Personajes" en el GDD. La lista de la familia (17 personas, con sus
relaciones) está en `content/private/personajes.json`, fuera del repo.

- [x] Personajes como datos: genéricos versionados; los privados, si existen, los reemplazan
- [x] Elegir jugador con un desplegable de personajes
- [ ] "Nuevo", al final del desplegable: nombre y foto opcional, queda en la lista para la próxima
- [ ] Caras reales desde `content/private/caras/` (cuando estén las fotos)
- [x] Acompañantes: hasta 4 por auto, de la misma lista, nadie en dos autos

## Situaciones de la familia

Ver "Situaciones de la familia" en el GDD. El contenido concreto lo define
Fran más adelante.

- [ ] El encargo: traer algo de un lugar puntual, lo que obliga a frenar ahí
- [ ] "¿Me llevás esto?": cosas que ocupan lugar en el auto, con consecuencias buenas o malas
- [ ] Decidir premios y castigos, y cómo se cruzan con acompañantes y lugar en el auto

## Pagar

Ver "Pagar" en el GDD.

- [ ] Dado de pagar: cada número vale uno menos; el 0 es no poder pagar, con su motivo
- [ ] Segundo intento y pérdida del resto del turno; salida graciosa en el turno siguiente
- [ ] Paradas que cobran (nafta, comida, baño al 50 %, souvenirs, quesos) y puestos sueltos en el relleno
- [ ] Decidir cómo se cruza con el peaje actual y qué hace el número al pagar

## Ideas de la familia

Se lleva paso a paso en `reports/guia_ideas.md` (local, no se publica). En
la partida, "Tengo una idea" manda una idea y su autor a una planilla de
Google; Claude convierte las ideas en tarjetas y cartas, y la planilla pasa
a ser la fuente del contenido privado.

- [x] La planilla y el form: pestañas Ideas, Tarjetas y Cartas, cargadas con el contenido actual
- [x] El botón ⤢ (todo el viaje o seguir el auto) y "Tengo una idea" con su ventana
- [x] El envío: directo al form, guardado sin señal, carteles "Enviado" y "Error de envío"
- [x] La rutina "procesá las ideas": de la planilla a `content/private/`
- [x] Tarjetas y cartas que se bajan de la planilla al abrir el juego, con la última copia guardada para jugar sin señal

## Feedback de partidas

Lo que salió de jugar en diciembre de 2026. Se lleva paso a paso en
`reports/guia_feedback.md` (local, no se publica), un paso por
conversación.

- [x] UI: el dado muestra la tirada y suma los modificadores de a uno
  (rojo resta, azul suma); tocar el ícono del jugador centra el mapa en su
  auto como "Seguir"; 4 s de espera al terminar de moverse, un toque la
  saltea; cambio de jugador más suave; cartas de la mano como íconos con
  cantidad, botón solo si se pueden usar; fuegos artificiales al ganador
- [x] "Tránsito" pasa a "tráfico" en todos los textos; más demoras al
  salir (día y hora)
- [x] Tráfico dinámico por jugador: se vuelve a sortear en algunos
  casilleros importantes, no en todos, y lo mueven las tarjetas (tramo
  despejado, ruta vacía con +1)
- [x] Apuesta al salir: qué auto llega primero (la del GPS, con reloj y
  esperando a que lleguen todos, queda para más adelante; ver "Apuesta
  contra el GPS" en el GDD)
- [x] El camino fantasma (GDD, "Más adelante", "Camino fantasma")
- [x] Lo que el contenido nuevo necesita del juego: tarjetas de una vez
  por partida, avanzar de 1 a 3 al azar, la nafta (solo tarjetas con
  efectos que ya existen)
- [x] Tarjetas nuevas: nafta (quedarse sin, cargar, ir despacio para
  ahorrar), control policial y VTV, casos curiosos, cosas raras o
  inquietantes (como mucho una por partida), "Cuenta las vacas" en 2
  pasos (bien: las mira y sigue; mal: "Van 47 y..." pierde un turno), "Se
  lava la cara" con tres resultados (neutro; bien: tira de nuevo o avanza
  1 a 3; mal: no le alcanza para descansar, pierde un turno)
- [ ] Probar todo lo anterior en el celular y arreglar lo que salga:
  - [x] La apuesta, en secreto, pasando el celular: se puede cambiar
    hasta "Listo", se ve quién ya apostó y el mapa arranca con "A jugar"
  - [x] La salida entra en cualquier pantalla (ya entraba: la pantalla
    nunca es menor que 720 × 1280; las caras se cortaban por cómo
    estaban pegadas al botón)

## Más adelante

Sin fecha, ver "Más adelante" en el GDD: perseguidor, banquina, trivia, clima,
candado, talleres, reloj por casillero, editor dentro del juego, simulador de
equilibrio, arte del mapa y la costa, minijuego, la vuelta, sonido y música.
