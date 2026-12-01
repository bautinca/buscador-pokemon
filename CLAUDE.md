# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Buscador de Pokémon: Padrino (Ruby 3.4) + PostgreSQL 17. Consulta PokéAPI una sola vez por Pokémon
y guarda el resultado. El README cubre la configuración de Render, GitHub y las credenciales.

## Comandos

Todo corre en Docker; no uses el Ruby del host.

```bash
bin/setup                    # crea .env y activa el hook pre-push (una vez por clon)
docker compose up --build    # aplicación en http://localhost:3000 (APP_PORT en .env)
docker compose restart web   # tras cambiar Ruby; también aplica migraciones pendientes

bin/ci                       # lint → unit → integration → acceptance; se detiene si algo falla
bin/ci lint unit             # solo algunas etapas
```

`compose.test.yml` **no monta el código**: lo copia en la imagen. Para correr tests sueltos usa
siempre `--build`; sin él se prueba código viejo. `isolated` no tiene red ni base (lint y unitarios);
`test` levanta PostgreSQL (integración y Gherkin).

```bash
docker compose -f compose.test.yml run --rm --build isolated bundle exec rspec spec/unit/facade_spec.rb:12
docker compose -f compose.test.yml run --rm --build test bundle exec rspec spec/integration/http_api_spec.rb
docker compose -f compose.test.yml run --rm --build test bundle exec cucumber features/descubrir_pokemon.feature:7
docker compose -f compose.test.yml down --volumes   # limpieza al terminar (bin/ci la hace solo)
```

Para autocorregir con RuboCop usa el contenedor de desarrollo, que sí monta el código (requiere `.env`):

```bash
docker compose run --rm --no-deps web bundle exec rubocop -a
```

Las imágenes usan `BUNDLE_FROZEN=true`: si cambia el `Gemfile`, hay que actualizar también
`Gemfile.lock` y reconstruir.

## Push y despliegue

- El hook `pre-push` rechaza el push si hay cambios sin commitear (incluye archivos sin seguimiento)
  y después corre todo `bin/ci`.
- **Subir cualquier tag despliega a producción** (`cd.yml`); el commit debe pertenecer a `main`.
  Un push a `main` no despliega código, pero un cambio en `render.yaml` sí puede provocar un despliegue.
- `bin/deploy` busca el texto exacto `"commit":"<sha>"` en la respuesta de `/health`. Cambiar ese JSON
  rompe la verificación del despliegue.
- `bin/start` migra antes de levantar Puma, mientras la versión anterior sigue atendiendo: las
  migraciones deben ser compatibles con ella.

## Arquitectura hexagonal

Las dependencias apuntan hacia adentro: `facade.rb`, `domain/` y `ports/` no conocen HTTP, SQL,
Padrino ni PokéAPI. `CompositionRoot` es el único lugar que elige adaptadores concretos.

Recorrido de una petición: `config.ru` → `AllowedMethods` (405 a todo lo que no sea GET o POST,
incluido HEAD) → rutas de Padrino en `app/controllers/`, que solo delegan → `PokemonsController`
(`adapters/http/`, sin Padrino) → `Facade` → puertos. `POST` usa `Facade#discover` (repositorio y, si
no está, catálogo); `GET` usa `Facade#find`, que nunca consulta PokéAPI.

**Dos cargadores.** `config/environment.rb` carga `src/` con Zeitwerk, sin Padrino: cada archivo
define la constante que indica su ruta. Lo usan `bin/migrate` y los tests unitarios. `config/boot.rb`
agrega Padrino y `app/`; lo usan `config.ru`, los tests de integración que requieren
`integration_helper` y Cucumber. `CompositionRoot` es perezoso: se puede construir sin
`DATABASE_URL` mientras no se use la base.

**Nombres.** `PokemonName` normaliza y valida el texto de entrada; su valor canónico es la identidad
del agregado, la clave primaria y parte de la URL de PokéAPI. El catálogo consulta primero
`pokemon-species/<nombre>` y luego la variedad por defecto, porque algunos Pokémon (Deoxys) solo
existen en `/pokemon` como variedades. Se guarda el nombre de la especie, no el de la variedad.

**Errores.** Los adaptadores de salida traducen sus fallas a los errores de `Domain` que declara cada
puerto. `ErrorPresenter::MAPPINGS` los convierte en respuestas HTTP y busca por clase exacta: cada
error nuevo necesita su propia entrada, aunque herede de uno ya registrado (si no, falla con
`KeyError`).

### Cambiar los datos de un Pokémon

Un campo nuevo suele afectar `domain/`, los traductores de `poke_api/`, `PokemonMapper`, una migración
(si es una columna), `PokemonSerializer`, `docs/openapi.yaml`, `PokemonBuilder` y, en el frontend,
`pokemon-view.js` y `vocabulary.js`. El contrato usa `additionalProperties: false` en `Pokemon` y
`species`, así que los tests de integración fallan si no se actualiza.

Los Pokémon guardados **nunca se vuelven a consultar**. `species`, `abilities` y `stats` son JSONB y se
reconstruyen con `Data.new(**json)`, que lanza `ArgumentError` si falta o sobra una clave. Agregar o
quitar un atributo en `Species`, `Ability` o `Stat` hace fallar la lectura de las filas existentes. Además,
si una migración reescribe ese JSON, la versión anterior deja de poder leerlo durante el despliegue.
Antes de cambiar esos atributos, haz que `PokemonMapper` tolere ambos formatos.

### HTTP y frontend

- No hay sesiones ni tokens CSRF. La protección depende de que `POST` acepte solo
  `application/json` (415 en los demás casos); no la relajes.
- La CSP (`app/app.rb`) solo permite scripts y estilos propios, e imágenes propias o de
  `raw.githubusercontent.com`: nada inline ni de CDN.
- El frontend usa módulos ES nativos, sin build, linter ni tests de JavaScript. Muestra los datos
  externos con `textContent`, nunca como HTML.
- Los hilos de Puma (`config/puma.rb`) coinciden con el pool de Sequel (4): cámbialos juntos.

## Tests

- Ningún test sale a internet (WebMock). `PokeApiServer` simula PokéAPI con respuestas reales
  recortadas: `knows('x', variety: 'y')` necesita `spec/fixtures/species-x.json` y `pokemon-y.json`.
  Solo existen los de Pikachu y Deoxys.
- Los unitarios de `Facade` usan `FakePokemonCatalog` e `InMemoryPokemonRepository`, que heredan de
  los puertos.
- Los tests que usan la base requieren `integration_helper`. `TestApplication` levanta el `config.ru`
  real y vacía la tabla `pokemons` antes de cada test; si agregas otra tabla, inclúyela en
  `TestApplication#clear`.
- `http_api_spec.rb` valida los cuerpos JSON contra los esquemas de `docs/openapi.yaml`, pero no
  comprueba que las rutas y los códigos de estado estén documentados.
- Los escenarios Gherkin están en español y usan la API HTTP con rack-test, no un navegador.

## Convenciones

- Identificadores en inglés. En español: textos para el usuario, comentarios, descripciones de tests,
  documentación y mensajes de commit.
- En los errores de la API, `code` va en inglés y `snake_case`; `message`, en español y listo para
  mostrar: la página lo muestra tal cual.
