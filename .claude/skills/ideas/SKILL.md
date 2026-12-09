---
name: ideas
description: Procesa las ideas de la familia de la planilla "Tarjetas-Ideas" y las convierte en tarjetas de casillero o cartas de la mano, después las baja a content/private/ y las valida. Usala cuando Fran dice "procesá las ideas" o pide convertir, regenerar o revisar ideas de la planilla.
---

# Procesá las ideas

La familia manda ideas desde el juego ("Tengo una idea"). Llegan a la
pestaña Ideas de una planilla de Google. Fran marca en Pedido cuáles
procesar. Esta rutina las convierte en filas de Tarjetas o Cartas,
baja esas dos pestañas a `content/private/` y corre `tools/verify.ps1`.
Corre solo cuando Fran la pide, no sola.

Las reglas de las tarjetas están en `docs/GDD.md` ("Casilleros" y
"Cartas"), y las columnas en `docs/personalizar.md`. Leé las dos secciones
antes de escribir la primera tarjeta de la conversación.

## La planilla

El id está en `content/private/ideas.json`, clave `planilla`. Se lee y se
escribe con el conector de Google Sheets. Los `gid` de las pestañas se
sacan con `get_spreadsheet` (`sheets.properties`).

| Pestaña | Columnas |
|---|---|
| Ideas | A fecha, B idea, C autor (las llena el form); D Pedido, E Tarjeta, F Notas |
| Tarjetas | A id, B lista, C texto, D tipo, E efecto, F valor, G causa, H carta, I peso, J consigna, K idea, L una_vez |
| Cartas | A id, B nombre, C texto, D para, E tipo, F efecto, G valor, H causa, I peso, J idea |

- **Pedido**: *Generar* y *Regenerar* se procesan. *Descartar* y *Hecha*
  no se tocan. Vacío tampoco: Fran todavía no decidió.
- **Tarjeta**: los ids que salieron de esa idea, con link a su fila.
- **Notas**: lo que Fran pide al regenerar y lo que explica Claude. Lo de
  Fran no se borra: lo nuevo se agrega abajo.
- **idea** (en Tarjetas y Cartas): el número de fila de Ideas de donde
  salió. Vacío en las genéricas y en las que escribe Fran.
- **Ids**: `lista-NNN` sin tildes (`bano-016`, `suerte-028`), uno más que
  el mayor de esa lista. Las cartas llevan una palabra corta (`atajo`).
  Si una fila de Tarjetas o Cartas no tiene id (la agregó Fran), se lo
  ponés. Un id no cambia nunca: Fran lo usa para encontrar la fila.

## Los pasos

1. Leé Ideas, Tarjetas y Cartas enteras.
2. Ponele id a las filas que no tienen.
3. Por cada idea con *Generar*: decidí qué sale (ver "Criterios") y
   escribí las filas al final de Tarjetas o Cartas, con `idea` = su fila.
4. Por cada idea con *Regenerar*: leé sus ids en Tarjeta y lo que Fran
   pidió en Notas. Reescribí esas filas en su lugar, con los mismos ids.
   Si ahora salen más, las de más van al final con ids nuevos. Si salen
   menos, vaciá las filas que sobran (todas sus celdas, el id incluido).
5. En Ideas, por cada idea procesada:
   - Tarjeta: `=HYPERLINK("#gid=<gid>&range=A<fila>:A<última>","suerte-028 a 030")`
     (o un solo id; la planilla está en inglés, el separador es la coma).
     Escribila con `USER_ENTERED`.
   - Pedido: *Hecha*.
   - Notas: una línea, qué salió y por qué ("Suerte, 3 resultados con la
     misma consigna. Ale pasa a {acompañante}.").
6. Bajá las pestañas con los ids nuevos como espera:
   `powershell -ExecutionPolicy Bypass -File tools\pull_cards.ps1 -Expect suerte-028,suerte-029`.
   Google tarda unos minutos en actualizar lo publicado (3 en la
   primera corrida): el script reintenta solo. Fran puede corregir la
   planilla mientras tanto: lo que baja es lo que vale. Si vaciaste ids, sumá `-Missing <ids>`. Si solo
   cambiaron textos, no hay id que esperar: esperá 5 minutos y corrélo
   sin `-Expect`.
7. Corré `powershell -ExecutionPolicy Bypass -File tools\verify.ps1`. El
   smoke test lee `content/private/` y da `ERROR` por cada fila rota o
   `{a|b}` mal cerrado, con el archivo y la línea. Arreglala en la
   planilla (no en el CSV, que se pisa en la próxima bajada) y volvé
   al paso 6.
8. Contale a Fran en una tabla: fila de la idea, autor, qué salió (ids,
   lista, efecto) y lo que descartaste. Las tarjetas nuevas llegan solas
   al celular: el juego baja las pestañas cada vez que se abre con
   señal. El APK (`tools\export_android.ps1`) hace falta solo para
   cambios de código o para que un celular nuevo arranque con ellas.

`content/private/` no se commitea nunca. Lo de la familia no va a
`content/` (el repo es público).

## Criterios

**¿Tarjeta o carta?** Casi siempre tarjeta: algo que pasa cuando el auto
frena en un casillero. Carta, solo si la idea es algo que se guarda y se
usa en el momento justo, o que se le juega a otro auto, y entra en un
efecto de carta que ya existe (`avanzar`, `perder_turno`, `dar_ganas`,
`a_la_parada`, `salva`, `pagar_peaje`). Una carta nueva puede llevar
además una tarjeta que la da (`efecto` `carta`, `carta` = su id).

**¿Qué lista?** Por el lugar:
- Una parada del juego: su lista (`nafta`, `baño`, `foto`, `parrilla`,
  `atalaya`, `pipinas`). Las de `baño` nunca avanzan ni vuelven.
- En la ruta, en cualquier lado: `suerte` si casi todo sale bien,
  `desgracia` si casi todo sale mal.
- Tráfico saliendo de Buenos Aires: `atascado`.
- Un lugar que no es parada del juego: `suerte` o `desgracia`, y en Notas
  que podría ser una parada inventada (`content/private/paradas/`).

**Efecto y valor, según el tono:**
- Buena: `avanzar` 1 o 2 (3, solo si es muy buena), `tirar_de_nuevo`,
  `carta` (con `carta` vacía, una al azar), `tráfico` −1 (se larga el
  tráfico; −3 lo deja liviano).
- Neutra: `nada`.
- Mala: `volver` 1 o 2, `perder_turno` con `causa` `espera` (cola,
  trámite, alguien que tarda) o `pinchadura` (algo del auto), `ganas` (con
  peso 0.2: pasa poco), `tráfico` 1 (se carga el tráfico).
- Si la idea ya dice qué pasa ("+1 casillero", "pierden un turno"),
  respetalo.
- "Avanza de 1 a 3" va con `valor` `1-3` (también con `volver`).
- Una cosa rara o inquietante lleva `una_vez` `si`: sale como mucho una
  vez por partida.

**Consigna (suspenso).** Si la idea trae varios resultados posibles, o da
para que el que juega se pregunte qué va a pasar: una consigna que no
adelanta nada ("Ale quiere frenar a embotellar el aire del pueblo.") y 2
o 3 tarjetas con esa misma consigna, cada una con su resultado (una
buena, una neutra, una mala). El texto de cada una es solo el desenlace.
Sin suspenso, consigna vacía.

**Peso.** Vacío (1) casi siempre. 0.5 si es muy fuerte (avanzar 3,
perder turno en una lista chica). 0.2 para `ganas`.

**El texto:**
- Castellano rioplatense, corto (una o dos frases, menos de 120 letras),
  en presente.
- Termina con el efecto, como las genéricas: "Avanzan 2.", "Vuelven 1.",
  "Pierde un turno.", "Tirá de nuevo.", "Nada más." o "Siguen.".
- Las personas de la idea pasan a `{acompañante}` (alguien del auto) o
  `{jugador}` (el que juega): la tarjeta le puede tocar a cualquiera, y
  esa persona puede no estar en la partida. Si la gracia depende de
  quién es, anotalo en Notas.
- Cada palabra que habla de `{acompañante}` y cambia con el género va con
  sus dos formas, primero la masculina: `{chocho|chocha}`, `{lo|la}`. Ojo
  con los pronombres del desenlace, que hablan de `{acompañante}` aunque
  no lo nombren: "{Lo|La} convencen de...". Para `{jugador}` no hay:
  evitá esas palabras o reescribí la frase.
- Sin marcas, nombres ni frases de otros juegos.
- Mirá las tarjetas que ya hay en esa lista: que no repita una, y que
  suene igual que las demás.

**Descartar.** Pedido *Descartar* y el motivo en Notas cuando:
- No entra en ningún efecto (pide una regla nueva). Contalo en Notas como
  idea para más adelante.
- Ya hay una tarjeta casi igual (nombrala).
- Va en otra lista (motivos del peaje, carteles del ripio, tarjetas de
  salida): "Para peaje.csv: ...". Esas listas todavía no salen de la
  planilla.
- Es ofensiva o no se entiende. En la duda, preguntale a Fran antes de
  descartar.
