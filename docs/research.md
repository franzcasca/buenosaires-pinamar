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
| 387 | Estación Divisadero de Pinamar | RP 74 (km 1,4) |
| 388,5 | Rotonda de Pinamar | RP 74 (km 0) / RP 11 (km 393) |
| 391 | Pinamar centro (Av. Bunge y Libertador) | |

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
de la Plata hasta General Conesa. Desde Conesa sigue igual que la Ruta 2.
**418 km desde Martínez**: 27 km más que la Ruta 2.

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
| 170 | Punta del Indio | RP 11 (km 100) |
| 211 | Cruce a Pipinas (RP 36; el pueblo queda a 9 km) | RP 11 (km 142) |
| 233 | Boca del Salado (puente sobre el Salado) | RP 11 |
| 260 | Cerro de la Gloria | RP 11 (km 191) |
| 297 | Esquina de Crotto: entra la RP 63 desde Dolores | RP 11 (km 225) |
| 311 | **Peaje La Huella** | RP 11 (km 240) |
| 316 | Villa Roch | RP 11 (km 245) |
| 324 | General Conesa: sale la RP 56 | RP 11 (km 250) |
| 387 | General Madariaga | RP 56 (km 61) |
| 390 | Empalme con la RP 74 | RP 74 (km 24,7) |
| 414 | Estación Divisadero de Pinamar | RP 74 (km 1,4) |
| 415,5 | Rotonda de Pinamar | RP 74 (km 0) |
| 418 | Pinamar centro | |

- Peajes: Hudson y La Huella. No hay peaje entre La Plata y Conesa.
- El recorrido entra a Magdalena (km 129), que queda a un costado de la RP 11.
- **Estado del camino:** hubo un tramo de ripio entre Punta del Indio y el
  acceso a Verónica, con obras de pavimentación en curso según notas de 2026.
  Otra opción, muy usada, es ir por la RP 36 desde la Autovía 2 (El Pato) hasta
  Pipinas y tomar ahí la RP 11. Hay que confirmar el estado antes de fijar el
  recorrido del juego.
- Alternativa por la costa: desde Conesa, la RP 11 (Interbalnearia) sigue por
  General Lavalle, San Clemente, Mar de Ajó y Pinar del Sol hasta Pinamar
  (RP 11 km 393). Son unos 143 km contra 87 por Madariaga, y no se usa en el
  juego.

## Parada gastronómica de la Ruta 11 (propuesta)

Atalaya es la parada obligatoria de la Ruta 2 (km 143 de 391, a un tercio del
viaje). La Ruta 11 no tiene un parador con esa fama: ninguna fuente nombra uno.
Candidatas, en `ruta11.json` como `mandatory_stop_candidates`:

| Opción | km | A favor | En contra |
|---|---:|---|---|
| **Pipinas** (recomendada) | 211 + 9 | Historia propia: el pueblo de la cementera Corcemar, cerrada en 2001, que revivió con la cooperativa Pipinas Viva (hotel y restaurante con productos de la zona) y con su pastelería. Cae a mitad de viaje | Hay que desviarse 9 km por la RP 36 (o llegar por la RP 36 si se elige esa variante) |
| Magdalena | 129 | Sobre el recorrido; panaderías y pastelerías del pueblo | Muy cerca del arranque; sin un lugar emblemático |
| Punta del Indio | 170 | Río, Parque Costero del Sur (reserva de biosfera) | Más paseo que parada de ruta |
| General Conesa | 324 | Estaciones de servicio | La Ruta 2 también pasa: no diferencia |

Lugares en OSM cerca del cruce de Pipinas: pastelería Casa Mahonna y el
restaurante Lo de Pedro (sin verificar en otras fuentes). En el juego conviene
un nombre genérico ("la pastelería de Pipinas") y no el de un comercio.

Fuentes: [Tiempo Argentino: Pipinas, pueblo pionero en turismo cooperativo](https://www.tiempoar.com.ar/ta_article/pipinas-un-pueblo-pionero-en-turismo-cooperativo/),
[Infozona: Pipinas revive con la pastelería y el turismo comunitario](https://www.infozona.com.ar/?p=351690),
[Bichos de Campo: la historia de Pipinas](https://bichosdecampo.com/de-la-cementera-cerrada-a-la-carne-de-pastizal-la-historia-de-pipinas-el-pueblo-que-no-quiso-morirse-y-ahora-quiere-comer-de-lo-que-produce/),
[El Cronista: el hotel que salvó a un pueblo](https://www.cronista.com/informacion-gral/el-hotel-que-renacio-de-las-ruinas-y-salvo-a-un-pueblo-del-olvido-cual-es-y-donde-queda),
[iProfesional: así nació la parada de Atalaya](https://www.iprofesional.com/negocios/331444-medialunas-de-atalaya-asi-nacio-la-parada-en-el-viaje-a-la-costa).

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

## Destino en Pinamar

La dirección de la casa no se publica mientras el repo sea público. Va en
`content/private/`. El tramo público termina en Av. Bunge y Av. del Libertador.
Desde la rotonda: Av. Arq. Jorge Bunge unos 1,7 km hacia el mar, rotonda de
Av. del Libertador y de ahí a la casa.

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
