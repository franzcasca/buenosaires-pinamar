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
- [ ] Tramo final en Pinamar, cuadra por cuadra (rotonda, avenidas, calles)
- [x] Puntos de partida en Zona Norte (San Isidro y Martínez; se suman otros en `partidas.json`)
- [x] Tren Constitución - Pinamar: recorrido, estaciones, fechas de suspensión y cancelación
- [x] Geometría desde OpenStreetMap (con atribución); Google Maps solo como referencia
- [ ] Tránsito real a la costa por día y hora (salidas de fin de semana largo, fiestas), para el calendario

## Fase 2. Núcleo jugable sin arte

Se lleva paso a paso en `reports/guia_tablero.md` (local, no se publica).

- [ ] Modelo del tablero como datos: regiones, casilleros, bifurcación Ruta 2 / Ruta 11
- [ ] Paradas inventadas como datos, sumables sin tocar código
- [ ] Mapa propio desde OSM: rutas con su forma real, casilleros encima, costa
- [ ] Partida: 1 a 4 jugadores, ida o vuelta, ruta por jugador, turnos en un celular
- [ ] Dado y movimiento; reloj por jugador; llegada y ganador (el que tarda menos)
- [ ] Pantalla mínima con placeholders para jugar de punta a punta, en 30 a 45 minutos
- [ ] Tests del modelo y de una partida simulada

## Fase 3. Casilleros, perseguidor y cartas

- [ ] Salida: plan secreto (día y hora), tirada del destino y tarjetas de demora o salida precoz
- [ ] Mes genérico con días, feriados puente y fiestas; tránsito según día y hora de cada jugador
- [ ] Cruces y amigo invisible: definir la regla (nombres, prendas, invisibilidad) y armarla
- [ ] Tipos de casillero: suerte, desgracia, trivia, refugio, parada obligatoria, evento
- [ ] Perseguidor por jugador (el embotellamiento) con su dado
- [ ] Banquina (varado): salir esperando, llamando a un pariente o con la ruleta; 3 marcas = grúa al inicio de la región
- [ ] Mano de cartas (máximo 3): remedios, escapes y cartas contra otros jugadores
- [ ] Números del candado (5) para poder ganar al llegar
- [ ] Clima con efecto de varios turnos (lluvia)
- [ ] Atalaya, refugio obligatorio de la Ruta 2; Pipinas, parada obligatoria de la Ruta 11
- [ ] Ripio de la Ruta 11 (con su cartel eterno), parrillas como refugio y ciudades con taller
- [ ] Contenido genérico en `content/` y su carga, con tests

## Fase 4. Equilibrio

- [ ] Simulador sin gráficos (`tools/balance`) que juega miles de partidas
- [ ] Reporte en `reports/balance/<fecha>/report.md`
- [ ] Ajuste hasta que Ruta 2 y Ruta 11 ganen 50 % +- 3 %, en ida y en vuelta

## Fase 5. Tablero visual

- [ ] Arte del mapa propio: regiones y pueblos (Google Maps quedó descartado)
- [ ] Fichas con caras, cámara que sigue al jugador del turno
- [ ] Dado, cartas y casilleros animados
- [ ] Pantalla de rutas con el tren cancelado (grisado, sello, fechas, ficha de homenaje)
- [ ] Vía del tren como línea fantasma en el mapa, con sus estaciones

## Fase 6. Personalización

- [ ] Personajes: cara desde una foto, nombre
- [ ] Vehículos: autos, camionetas, micros (aspecto y una ventaja chica equilibrada)
- [ ] `docs/personalizar.md`: cómo cambiar cada cosa e ideas para cada casillero

## Fase 7. Pulido

- [ ] Sonido y música
- [ ] El momento de la rotonda de Pinamar
- [ ] Minijuego de destreza (esquivar pozos y camiones)
- [ ] Final con festejo

## Fase 8. Exportación

- [ ] Android (APK) y/o web
- [ ] Prueba en el celular de la familia
