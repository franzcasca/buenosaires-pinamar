# Investigación

Datos reales que usa el juego, con sus fuentes. Los datos para el juego están
en `content/routes/`. Investigado en diciembre de 2026.

## Cómo se midió

- **Geometría y km:** recorrido ruteado con [OSRM](https://project-osrm.org/)
  (servidor de demostración) sobre datos de OpenStreetMap, con puntos de paso
  para forzar cada ruta. Pueblos, peajes, paradores y estaciones salen de
  OpenStreetMap (consultas a la API Overpass) y se ubican por km sobre el
  recorrido. Datos © colaboradores de OpenStreetMap, licencia
  [ODbL 1.0](https://www.openstreetmap.org/copyright). La atribución va también
  en cada JSON y tiene que aparecer en los créditos del juego.
- **Km:** los de `content/routes/*.json` se cuentan desde Martínez. El km
  oficial de cada ruta (de Wikipedia) va entre paréntesis en el campo `road`.
  Google Maps se usó solo como referencia, sin copiar datos.
- **Pueblos y km de cada ruta:** artículos de Wikipedia de las rutas
  provinciales 2, 11, 56, 63 y 74 (enlaces abajo).

## Salida desde Zona Norte

Las dos rutas comparten los primeros 52 km.

| km | Lugar |
|---:|---|
| 0 | Martínez (San Isidro arranca 5,1 km antes) |
| 9 | Puente Saavedra: General Paz |
| 10 | Autopista Lugones, Illia |
| 21,5 | Paseo del Bajo (Puerto Madero) |
| 29 | Dock Sud |
| 41 | Quilmes (acceso) |
| 47 | Berazategui (acceso) |
| 51,5 | **Peaje Hudson** (sentido La Plata cobra también Dock Sud) |

En la Autopista Buenos Aires - La Plata, sentido La Plata, el cobro de Dock Sud
y Hudson se hace en Hudson. Peajes con TelePASE o lector de patentes (AUBASA).

## Ruta 2

Autopista Buenos Aires - La Plata hasta Hudson, Autovía 2 (RP 2) desde la
rotonda de Juan María Gutiérrez hasta Dolores, RP 63 hasta Esquina de Crotto,
RP 11 hasta General Conesa, RP 56 hasta General Madariaga y RP 74 hasta
Pinamar. Es el camino que recomienda el municipio de Pinamar. **391 km desde
Martínez.**

| km | Lugar | Ruta (km oficial) |
|---:|---|---|
| 54 | Hudson: salida a la Autovía 2 | Autopista |
| 62 | Rotonda de Juan María Gutiérrez | RP 2 (km 34) |
| 70 | El Pato | RP 2 (km 39) |
| 76 | El Peligro | RP 2 (km 45) |
| 88 | Ángel Etcheverry | RP 2 (km 59) |
| 120 | **Peaje Samborombón** | RP 2 (km 90) |
| 143 | **Atalaya**: parada obligatoria | RP 2 (km 113,5) |
| 150 | Chascomús (acceso) | RP 2 (km 117 a 124) |
| 165 | Adela | RP 2 (km 135) |
| 174 | Monasterio | RP 2 (km 145) |
| 187 | Lezama | RP 2 (km 155) |
| 212 | Castelli | RP 2 (km 178 a 183) |
| 227 | Sevigné | RP 2 (km 196) |
| 243 | Dolores: sale la RP 63 | RP 2 (km 206) |
| 270 | Esquina de Crotto | RP 63 (km 29) / RP 11 (km 225) |
| 284,5 | **Peaje La Huella** | RP 11 (km 240) |
| 289 | Villa Roch | RP 11 (km 245) |
| 297 | General Conesa: sale la RP 56 | RP 11 (km 250) |
| 360 | General Madariaga | RP 56 (km 61) |
| 363 | Empalme con la RP 74 | RP 74 (km 24,7) |
| 386 | Estación Divisadero de Pinamar | RP 74 (km 1,4) |
| 387,5 | **La rotonda de Pinamar** | RP 74 (km 0) / RP 11 (km 393) |
| 391,5 | La casa, por Bunge, De las Artes y De las Gaviotas | |

- La RP 63 tiene 29,4 km y no tiene peaje. La RP 56 tiene 62 km, sin peaje.
- El peaje de Madariaga (RP 74, km 28) queda al oeste del empalme con la RP 56:
  este recorrido no lo cruza. Lo pagan quienes siguen por la Autovía 2 hasta
  Las Armas y toman la RP 74.
- Peajes de este recorrido, entonces: Hudson, Samborombón y La Huella.
- Otros paradores sobre la Autovía 2 según OSM: Pulpería Adela (km 165),
  La Juana y La Matera en Lezama (km 187), Parador Castelli (km 212), quesería
  Santa Narcisa en Sevigné (km 227), ACA Dolores (km 240).

## Ruta 11

Autopista Buenos Aires - La Plata hasta La Plata y RP 11 por la costa del Río
de la Plata hasta General Conesa, con la entrada obligatoria a Pipinas. Desde
Conesa sigue igual que la Ruta 2. **436 km desde Martínez**: 45 km más que la
Ruta 2. OSRM estima 5 h 53 min de manejo contra 5 h 03 min de la Ruta 2.

| km | Lugar | Ruta (km oficial) |
|---:|---|---|
| 53 | Hudson | Autopista |
| 62 | Villa Elisa | Autopista |
| 66 | City Bell | Autopista |
| 76 | Tolosa | Autopista |
| 79 | La Plata: empieza la RP 11 | RP 11 (km 15 a 19) |
| 85 | Villa Elvira | RP 11 (km 20) |
| 92 | Lomas de Copello | RP 11 |
| 108 | El Pino | RP 11 |
| 129 | Magdalena | RP 11 (km 61) |
| 135 | **Empieza el ripio** | RP 11 |
| 170 | Punta del Indio (5 km de asfalto) | RP 11 (km 100) |
| 213 | Cruce a Pipinas: **termina el ripio** | RP 11 / RP 36 (km 142) |
| 222 | **Pipinas**: parada obligatoria | RP 36 |
| 231 | De vuelta en el cruce | RP 11 / RP 36 |
| 251,5 | Boca del Salado (puente sobre el Salado) | RP 11 |
| 278 | Cerro de la Gloria | RP 11 (km 191) |
| 315 | Esquina de Crotto: entra la RP 63 desde Dolores | RP 11 (km 225) |
| 329,5 | **Peaje La Huella** | RP 11 (km 240) |
| 334 | Villa Roch | RP 11 (km 245) |
| 342 | General Conesa: sale la RP 56 | RP 11 (km 250) |
| 405 | General Madariaga | RP 56 (km 61) |
| 408 | Empalme con la RP 74 | RP 74 (km 24,7) |
| 431,5 | Estación Divisadero de Pinamar | RP 74 (km 1,4) |
| 433 | **La rotonda de Pinamar** | RP 74 (km 0) |
| 437 | La casa, por Bunge, De las Artes y De las Gaviotas | |

- Peajes: Hudson y La Huella. No hay peaje entre La Plata y Conesa.
- El recorrido entra a Magdalena (km 129), que queda a un costado de la RP 11.
- **Ripio:** según OpenStreetMap (etiqueta `surface`), la RP 11 es de ripio
  desde la salida de Magdalena (km 135) hasta el cruce con la RP 36 (km 213),
  salvo unos 5 km de asfalto en Punta del Indio: 73 km de ripio en total. Hay
  obras anunciadas para pavimentar el tramo de Punta del Indio a Verónica
  ([ANDigital](https://andigital.com.ar/nota/118005/avanza-la-pavimentacion-de-la-ruta-11-entre-punta-indio-y-el-acceso-a-veronica/)).
  **En el juego el ripio no cambia nunca**: hay un cartel de "pronto se
  pavimenta" que no se cumple. Está en `segments` de `ruta11.json`.
- Por el ripio, mucha gente va por la RP 36 desde la Autovía 2 (El Pato) hasta
  Pipinas. El juego usa el camino por la costa.
- Alternativa por la costa: desde Conesa, la RP 11 (Interbalnearia) sigue por
  General Lavalle, San Clemente, Mar de Ajó y Pinar del Sol hasta Pinamar
  (RP 11 km 393). Son unos 143 km contra 87 por Madariaga, y no se usa en el
  juego.

## Parrillas y talleres

**Parrillas al costado del camino** (refugios en el juego, campo `services` y
paradas `grill` en los JSON). Según OSM, a menos de 300 m de la ruta:

- Ruta 2: Pulpería Adela (km 165), Parrilla El Rutero en Sevigné (km 226) y
  La Alameda y Parrilla Carlitos llegando a Dolores (km 236 a 237).
- Ruta 11: casi no hay. Un restaurante con parrilla en Punta del Indio
  (La Valuchi, km 168) y la parrilla de carne de pastizal que anunció la
  cooperativa de Pipinas ([Bichos de Campo](https://bichosdecampo.com/estrategias-para-diferenciar-el-origen-del-ganado-bovino-en-la-localidad-de-pipinas-se-habilitara-una-parrilla-que-servira-exclusivamente-carne-de-pastizal/)).

En el juego van con nombre genérico, no el del comercio.

**Ciudades con taller mecánico** (`services: ["taller"]`). OSM registra muy
pocos talleres fuera de La Plata (69 en La Plata, 8 en Gutiérrez, 1 o 2 en
Dolores, Lezama, Castelli, Magdalena, Pipinas y Madariaga), así que la lista
sale del tamaño de cada ciudad y no del conteo: La Plata, Gutiérrez,
Chascomús, Lezama, Castelli, Dolores, Magdalena, Pipinas, General Madariaga y
Pinamar. Dolores es la ciudad grande a mitad de la Ruta 2: tiene además
gomería. En la Ruta 11, entre Magdalena y Conesa, el único taller es el de
Pipinas, justo en el tramo de ripio.

## Parada gastronómica de la Ruta 11: Pipinas

Atalaya es la parada obligatoria de la Ruta 2 (km 143 de 391). La Ruta 11 no
tiene un parador con esa fama: ninguna fuente nombra uno. Elegida: **Pipinas**
(km 222 de 436), el pueblo de la cementera Corcemar, cerrada en 2001, que
revivió con la cooperativa Pipinas Viva (hotel y restaurante con productos de
la zona) y con su pastelería. Queda 9 km adentro del cruce con la RP 36: hay
que entrar y volver, como un desvío de 18 km.

Se descartaron Magdalena (km 129, muy cerca del arranque y sin un lugar
emblemático), Punta del Indio (km 170, más paseo que parada de ruta) y General
Conesa (también la pasa la Ruta 2).

Lugares en OSM cerca del cruce de Pipinas: pastelería Casa Mahonna y el
restaurante Lo de Pedro (sin verificar en otras fuentes). En el juego conviene
un nombre genérico ("la pastelería de Pipinas") y no el de un comercio.

Fuentes: [Tiempo Argentino: Pipinas, pueblo pionero en turismo cooperativo](https://www.tiempoar.com.ar/ta_article/pipinas-un-pueblo-pionero-en-turismo-cooperativo/),
[Infozona: Pipinas revive con la pastelería y el turismo comunitario](https://www.infozona.com.ar/?p=351690),
[Bichos de Campo: la historia de Pipinas](https://bichosdecampo.com/de-la-cementera-cerrada-a-la-carne-de-pastizal-la-historia-de-pipinas-el-pueblo-que-no-quiso-morirse-y-ahora-quiere-comer-de-lo-que-produce/),
[El Cronista: el hotel que salvó a un pueblo](https://www.cronista.com/informacion-gral/el-hotel-que-renacio-de-las-ruinas-y-salvo-a-un-pueblo-del-olvido-cual-es-y-donde-queda),
[iProfesional: así nació la parada de Atalaya](https://www.iprofesional.com/negocios/331444-medialunas-de-atalaya-asi-nacio-la-parada-en-el-viaje-a-la-costa).

## Micros a Pinamar

Sirven de referencia: qué pueblos importan y cuánto tarda el viaje. El juego
es en auto.

- **Empresas Retiro - Pinamar:** Plusmar, Rutatlántica y El Águila, según
  Central de Pasajes (consultado el 8/12/2026). Llegan a la terminal de
  Pinamar, Av. Bunge e Intermédanos (Jason 2250).
- **Duración:** de 4 h 30 min (Plusmar cama, de noche) a 7 h 30 min; El Águila
  5 h 30 min (sale 7:30, llega 13:00); Rutatlántica 5 h 40 min a 6 h 15 min.
  Promedio de los 17 servicios: 5 h 33 min. En auto, OSRM estima 5 h 03 min
  por la Ruta 2.
- **Subidas en Buenos Aires:** Retiro las tres. Rutatlántica también Liniers y
  El Talar (Pacheco, Zona Norte).
- **Paradas intermedias:** ninguna empresa las publica. Plusmar vende pasajes
  Retiro - General Madariaga (5 h), así que para ahí; un listado de terceros
  nombra Dolores entre sus paradas. Los micros que paran en Chascomús, Lezama,
  Castelli y Dolores son de otras empresas (Cóndor Estrella, Platabus). Para
  confirmar el resto hay que llamar: Rutatlántica 11-3434-5000, Plusmar
  0810-999-1111, El Águila 0800-999-7287.
- Ninguna de las tres va por la Ruta 11 por la costa.

Fuentes: [Central de Pasajes: Retiro - Pinamar](https://www.centraldepasajes.com.ar/cdp/pasajes-micro/retiro-buenos-aires/pinamar),
[Retiro - General Madariaga](https://www.centraldepasajes.com.ar/cdp/pasajes-micro/retiro-buenos-aires/general-madariaga),
[Retiro - Dolores](https://www.centraldepasajes.com.ar/cdp/pasajes-micro/retiro-buenos-aires/dolores),
[Plataforma10: terminal de Pinamar](https://www.plataforma10.com.ar/terminales-de-omnibus/terminal-de-pinamar),
[Rutatlántica](https://www.rutatlantica.com.ar/), [El Águila](https://elaguila.com.ar/).

## Remontada: cómo lo hacen los juegos de karts

Los juegos de Mario Kart reparten los objetos según el puesto: el primero
recibe objetos flojos y los de atrás, los fuertes. En Mario Kart 8 la cuenta
no es el puesto sino la distancia al primero; en Mario Kart 7 y Wii, el
puesto. Además, los autos de la computadora aceleran o frenan según cómo va
el jugador ("rubber banding"). Nintendo no publica los números: lo que se
sabe sale de análisis de jugadores. El juego toma la idea de la distancia al
primero y la aplica al dado, la ruleta y las cartas.

Fuentes: [Super Mario Wiki: probabilidades de objetos en Mario Kart 8](https://www.mariowiki.com/Mario_Kart_8_item_probability_distributions),
[Mario Kart 7](https://mariowiki.com/Mario_Kart_7_item_probability_distributions),
[Game Developer: rubber banding as a design requirement](https://gamedeveloper.com/design/rubber-banding-as-a-design-requirement).

## Peajes: tarifas

Auto sin acoplado, diciembre de 2026 (La Nación, 3/12/2026): Samborombón y
Maipú $8.600 (TelePASE $8.507,95); Madariaga $3.600; Mar Chiquita $4.000. La
Provincia actualiza las tarifas cada trimestre. Para el juego alcanza con saber
dónde están los peajes, no cuánto cuestan.

## Tren Constitución - Pinamar

Datos en `content/routes/tren.json`.

**Recorrido:** línea Roca, de Constitución a General Guido (el tren de Mar del
Plata, por Chascomús y Dolores) y de ahí un ramal a General Madariaga y
Divisadero de Pinamar, con transbordo en General Guido. Pasajes por tramo.
Divisadero de Pinamar está sobre la RP 74, km 1,4, a 345 km de Constitución.

**Paradas confirmadas:** Constitución, Dolores, General Guido (transbordo),
Santo Domingo, General Madariaga, Divisadero de Pinamar. El tramo hasta
General Guido puede tener más paradas: el horario oficial es un PDF que no se
pudo leer y queda a confirmar.

**Fechas:**

| Fecha | Hecho |
|---|---|
| Agosto de 1949 | Primer servicio a Pinamar (hasta diciembre de 1967) |
| 7 de diciembre de 1996 | Inauguración de Divisadero de Pinamar (Ferrobaires) |
| Julio de 2011 | Se interrumpe tras un choque cerca de Lezama |
| Julio de 2015 | Vuelve una vez por semana; a los 30 días lo frena la inundación del Salado |
| 25 de enero de 2021 | Trenes Argentinos lo reactiva, diario |
| Abril de 2024 | Baja a tres veces por semana |
| 28 de marzo de 2025 | Se anuncia la suspensión por "cuestiones de seguridad operacional" |
| **1 de abril de 2025** | Deja de circular. El último viaje fue el 31 de marzo o antes |
| **6 de abril de 2026** | enelSubte publica la cesión de los coches al Tren Patagónico: fin definitivo |

**La fecha del "anuncio" de cancelación:** no hubo un anuncio oficial con
fecha. El 6 de abril de 2026 enelSubte informó, con documentos internos, que
Trenes Argentinos Operaciones cedía los coches motores CAF Serie 593
("Camellos") del ramal al Tren Patagónico de Río Negro. La empresa declinó
confirmarlo, pero dijo que no hay obras previstas para reactivar el ramal. El
Destape tituló ese mismo día que Trenes Argentinos "anunció" la decisión,
aunque el cuerpo de su nota cita a enelSubte. Infobonaerenses y La Quinta
Digital lo dieron por confirmado unos días después. Para el juego: **suspendido
el 1/4/2025, cancelado el 6/4/2026**.

## Llegada a Pinamar

El recorrido de la familia, un clásico que merece casilleros propios: la
rotonda de entrada (RP 11 y RP 74), Av. Arq. Jorge Bunge hacia el mar, De las
Artes y De las Gaviotas hasta la casa. Son unos 4 km desde la rotonda. Las
calles salen de OSM; la casa es un punto genérico sobre De las Gaviotas, no
una dirección. En OSM, De las Artes y De las Gaviotas son de mano única en el
sentido contrario: el juego no lo tiene en cuenta.

Las salidas también son genéricas: "desde San Isidro" y "desde Martínez"
(`partidas.json`), sin direcciones.

## Fuentes

Rutas:
- [Wikipedia: Ruta Provincial 2 (Buenos Aires)](https://es.wikipedia.org/wiki/Ruta_Provincial_2_(Buenos_Aires))
  y [en inglés](https://en.wikipedia.org/wiki/Provincial_Route_2_(Buenos_Aires))
- [Wikipedia: Ruta Provincial 11 (Buenos Aires)](https://es.wikipedia.org/wiki/Ruta_Provincial_11_(Buenos_Aires))
  y [en inglés](https://en.wikipedia.org/wiki/Provincial_Route_11_(Buenos_Aires))
- [Wikipedia: Ruta Provincial 63](https://es.wikipedia.org/wiki/Ruta_Provincial_63_(Buenos_Aires)),
  [Ruta Provincial 56](https://es.wikipedia.org/wiki/Ruta_Provincial_56_(Buenos_Aires)),
  [Ruta Provincial 74](https://es.wikipedia.org/wiki/Ruta_Provincial_74_(Buenos_Aires))
- [Municipio de Pinamar: cómo llegar](https://pinamar.tur.ar/como-llegar-a-pinamar/)
- [La Nación: cómo ir a Mar del Plata, Pinamar, Villa Gesell y Cariló](https://www.lanacion.com.ar/lifestyle/verano-2023-como-ir-a-mar-del-plata-pinamar-villa-gesell-y-carilo-nid08012023/)
- [La Nación: peajes a la Costa en el verano 2027](https://www.lanacion.com.ar/autos/peajes-a-la-costa-en-el-verano-2027-cuanto-cuesta-ir-a-mar-del-plata-pinamar-y-villa-gesell-nid03122026/)
- [El Cronista: tarifas de la Autopista Buenos Aires - La Plata](https://www.cronista.com/economia-politica/como-sera-en-nuevo-cuadro-tarifario-de-la-autopista-buenos-aires-la-plata-tras-el-aumento)
- [El Cronista: cómo evitar el caos de tránsito en la Ruta 2](https://www.cronista.com/informacion-gral/costa-atlantica-como-evitar-el-caos-de-transito-en-la-ruta-2-esta-temporada)
- [ANDigital: pavimentación de la Ruta 11 entre Punta Indio y Verónica](https://andigital.com.ar/nota/118005/avanza-la-pavimentacion-de-la-ruta-11-entre-punta-indio-y-el-acceso-a-veronica/)
- [Ruta0: Punta Indio a Pipinas](https://www.ruta0.com/ruta/argentina/punta-indio-a-pipinas/)
- [OpenStreetMap](https://www.openstreetmap.org/copyright) (geometría, pueblos,
  peajes, paradores) y [OSRM](https://project-osrm.org/) (ruteo)

Tren:
- [enelSubte: Adiós Pinamar, ceden los cochemotores al Tren Patagónico (6/4/2026)](https://enelsubte.com/noticias/adios-pinamar-trenes-argentinos-le-cede-los-cochemotores-del-ramal-a-tren-patagonico/)
- [enelSubte: Otro tren menos, eliminan el servicio a Pinamar (28/3/2025)](https://enelsubte.com/noticias/otro-tren-menos-cancelan-el-servicio-a-pinamar/)
- [Infobonaerenses: confirman el cierre definitivo](https://infobonaerenses.com.ar/nota/43089/confirman-el-cierre-definitivo-del-tren-que-une-buenos-aires-con-pinamar/)
- [La Quinta Digital: confirman el cierre definitivo](https://laquintadigital.com.ar/nota/9521/confirman-el-cierre-definitivo-del-tren-que-unia-buenos-aires-y-pinamar)
- [Tiempo Argentino: eliminan el servicio a Pinamar](https://www.tiempoar.com.ar/ta_article/otro-tren-menos-eliminan-el-servicio-a-pinamar/)
- [Trenes Argentinos: horario y tarifario Pinamar, abril de 2024 (PDF)](https://argentina.gob.ar/sites/default/files/horario_y_tarifario_ld_pinamar_08_04_2024_tar_06_05_2024_vs_00_1080_x_1920.pdf)
- [El Pionero: cancelan definitivamente el tren a Pinamar](https://elpionero.com.ar/nota/cancelan-definitivamente-el-tren-a-pinamar-y-transfieren-las-formaciones-a-la-pa)
- [El Destape: adiós definitivo al tren a Pinamar](https://www.eldestapeweb.com/sociedad/trenes-argentinos/adios-definitivo-al-tren-a-pinamar-trenes-argentinos-anuncio-que-pasara-con-las-formaciones-que-completaban-el-recorrido-202646181849)
- [Costa de Noticias: desde abril deja de funcionar el tren a Pinamar](https://costadenoticias.com/sociedad/2025/03/28/desde-abril-dejaria-de-funcionar-el-servicio-de-trenes-a-pinamar/)
- [Wikipedia: Divisadero de Pinamar railway station](https://en.wikipedia.org/wiki/Divisadero_de_Pinamar_railway_station)
