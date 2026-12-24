# Propuesta: identidad propia para el juego

Qué habría que cambiar para publicar el juego con nombre, dibujos y textos originales, en esta web y en PetWatch1. Es una propuesta: no cambia nada todavía.

Los recuentos salen de `master` de PetWatch1 el 24 de diciembre de 2026 (`70009c19`) y de esta web.

## Resumen

- Cambiar solo el nombre es poco trabajo, pero no da una identidad original: las criaturas, los dibujos, los movimientos y las historias seguirían siendo los de Pokémon.
- Lo caro es el arte. La Pokédex del móvil llega a 386 especies y casi todos los dibujos se descargan de repositorios de terceros.
- Recomendación: si se elige identidad propia, sacar una primera versión con un plantel pequeño (unas 30 criaturas, en 10 líneas evolutivas) y solo con los modos que funcionen con él. El resto se recupera después.
- Que el proyecto sea gratuito no equivale a tener permiso de los titulares. Si la duda es legal, conviene consultarla con un profesional antes de publicar.

## Decisiones previas

1. **Nombre.** Hoy hay dos: la web dice «PokemonPet» y la app instalada se llama «PokePet». Hay que comprobar que el nuevo esté libre como marca, dominio y nombre de app.
2. **Alcance.** Cuántas criaturas y qué modos entran en la primera versión.
3. **Arte.** Quién lo hace, con qué estilo y con qué licencia.
4. **Partidas actuales.** Si se convierten a las criaturas nuevas o se empieza de cero.

## Qué cambia en la web

| Elemento | Dónde | Cambio |
|---|---|---|
| Nombre | Título, cabecera, portada, pie, metadatos y `privacidad.html` | Nombre nuevo |
| Dibujos | Portada, miniaturas, reloj, tarjetas y conexión, enlazados desde PokeAPI (`preconnect` a `raw.githubusercontent.com`) | Dibujos propios, servidos desde la web (`favicon.svg` ya es propio) |
| Textos | Los dos idiomas de `index.html`: criaturas, tipos, Pokédex, Pokédolares, Shiny, Terastalización, Orbe Tera, Liga, Kanto, Elite Four, EV | Términos propios |
| Capturas | Los cuatro `screen-*.png` | Capturas nuevas del juego |
| Imagen para compartir | `og-image.png` (nombre y dos criaturas) | Imagen nueva |
| Sección legal | Titulares, atribuciones y pie | Reescribir según lo que quede |
| Privacidad | `privacidad.html`: mención a `pokeapi.co`, `raw.githubusercontent.com`, `play.pokemonshowdown.com` y enlace al repo | Actualizar servicios externos y enlace si cambian |
| Dominio | `pokepet.automatito.win` en `canonical`, Open Graph, `robots.txt` y `sitemap.xml` | Dominio nuevo, con redirección desde el actual |
| Descargas | Enlaces y órdenes `PokemonPet-*.apk` en `index.html` y `update-apks.sh` (`REPO_DIR`) | Nombres nuevos |

## Qué cambia en PetWatch1

### Nombre e identificadores

| Elemento | Dónde |
|---|---|
| Nombre visible, «PokePet» | `app_name` en los `strings.xml` de `app/` y `mobile/` |
| Icono | `mipmap-*` de los dos módulos |
| Identificador, `win.automatito.pokepet` | `applicationId` y `namespace`. El paquete aparece en 631 ficheros |
| APK, `PokemonPet-WearOS-*` y `PokemonPet-Mobile-*` | `.github/workflows/release-on-merge.yml` y la skill `publicar-mystore` |
| Rutas de sincronización, `/pokemon/...` | `SyncPaths.kt` de los dos módulos y el manifiesto del móvil |
| Firebase | `google-services.json` va ligado al identificador: hay que registrar la app nueva |
| Proyecto y CI | `settings.gradle.kts` (`rootProject.name`), variables `POKEPET_*`, webhook `petwatch-release` y repositorios de GitHub si se renombran |
| Documentos | README, `docs/legal/` y notas de la release |

Cambiar el `applicationId` crea una app distinta para Android: se instala al lado de la anterior y no ve su partida. Si se va a cambiar, es mejor hacerlo antes de la primera publicación. El `namespace`, el nombre de las clases y las rutas de sincronización no los ve quien juega y pueden esperar.

### Dibujos

- 121 referencias a `PokeAPI/sprites`, 3 a `msikma/pokesprite`, 1 a `PMDCollab/SpriteCollab` y 1 a `pagefaultgames/pokerogue`, además de los animados de `play.pokemonshowdown.com`.
- `SpriteResolver.kt` reúne parte de las direcciones; el resto está repartido por unas 60 clases.
- Cada criatura necesita como mínimo frente, espalda, variante de color y animación para el hábitat.
- Hay 128 recursos en `mobile/.../drawable` y 41 en `app/.../drawable-nodpi`. Hay que revisar uno a uno cuáles son propios: los de hábitats, biomas y estadísticas quizá valgan; los de Deoxys, Eevee, Lugia, Celebi y Torre Lavanda, no. En `app/.../drawable` y `drawable-round` también están `ic_pokeball.xml`, `pokeball1.png`–`pokeball3.png`, `splash_icon.xml` y `tile_preview.png`.
- También los fondos y efectos del Tower Defense, en `mobile/src/main/assets/td`.

### Datos y mecánicas

- Especies, estadísticas, movimientos y evoluciones salen de PokeAPI o de tablas copiadas (`MoveDB`, `PokemonStatsDB`, `EggMoveData` y similares). Hace falta un catálogo propio dentro de la app.
- `nombres_movimientos.xml` tiene unas 940 líneas de nombres de movimientos.
- Naturalezas, valores de esfuerzo, Terastalización y Orbe Tera necesitan otros nombres y, mejor, otro diseño.

### Historias y textos

- Las misiones (Deoxys, Eevee, Torre Lavanda, bestias, Celebi, Lugia, Hoenn, Regi, fósiles) usan personajes y argumentos ajenos: hay que reescribirlas o retirarlas.
- La liga usa gimnasios de Kanto, y la pantalla de acceso está presentada por el Profesor Oak.
- 271 líneas de `strings.xml` del móvil contienen «Poké» o «Poke», a las que se suman 197 líneas de código con el nombre escrito dentro y la versión inglesa.

## Esfuerzo

Tamaños relativos, no plazos: el calendario depende sobre todo de quién haga el arte. S es un cambio de una sola PR; M, varias PR; L, un bloque de muchas PR; XL, más que todo lo demás junto.

| Bloque | Tamaño | Lo que manda |
|---|---|---|
| Nombre visible, icono y nombres de APK | S | Elegir el nombre |
| Dominio y textos de la web | S | Redirección y capturas nuevas |
| `applicationId` y Firebase | M | Probar acceso, sincronización y copia |
| Catálogo propio y retirada de PokeAPI | L | Diseño y equilibrio de las criaturas |
| Dibujos de unas 30 criaturas | L | Unas 120 piezas (30 × 4) |
| Dibujos de 386 criaturas | XL | Unas 1.540 piezas (386 × 4) |
| Historias, liga y textos en dos idiomas | L | Reescribir unas 10 misiones |
| Convertir partidas antiguas | M | Evitable si se cambia antes de publicar |
| Renombrar clases y rutas internas | M | Mecánico y sin efecto visible |

## Orden recomendado

1. Elegir nombre y alcance antes de anunciar la web.
2. Cambiar nombre, icono, `applicationId`, Firebase, APK y dominio.
3. Crear el catálogo propio con dibujos provisionales y ocultar los modos que dependan de personajes ajenos.
4. Encargar o crear los dibujos y sustituir los provisionales.
5. Recuperar las misiones una a una con historias nuevas.
6. Hacer capturas nuevas y actualizar la web, la sección legal y la privacidad.
