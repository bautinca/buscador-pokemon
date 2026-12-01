# Buscador de Pokémon

Escribes el nombre de un Pokémon y obtienes su información y su imagen, con datos de
[PokéAPI](https://pokeapi.co). Los Pokémon descubiertos se guardan en PostgreSQL, así que
PokéAPI se consulta una sola vez por cada uno.

**Tecnologías:** Ruby 3.4, Padrino, PostgreSQL 17, Docker, GitHub Actions y Render.

## Desarrollo local

Solo necesitas Docker y git.

```bash
bin/setup
```

```bash
docker compose up --build
```

La aplicación queda en <http://localhost:3000>. Para usar otro puerto, cambia `APP_PORT` en `.env`.
Después de cambiar código Ruby, ejecuta `docker compose restart web`.

## Arquitectura hexagonal

```
 Navegador ─▶ Padrino (app/) ─▶ PokemonsController ─▶ ┌───────── Hexágono ─────────┐
                                (adapters/http)       │ Facade ─▶ Domain           │
                                                      │    └────▶ Ports            │
                                                      └─────────────▲──────────────┘
                                                    implementan     │
                                        adapters/poke_api ──────────┤
                                        adapters/postgres ──────────┘
```

| Ubicación | Responsabilidad |
|---|---|
| `src/pokedex/facade.rb` | **Fachada**: único punto de contacto con la aplicación |
| `src/pokedex/domain/` | Objetos de dominio y errores del negocio |
| `src/pokedex/ports/` | Puertos de salida: catálogo y repositorio |
| `src/pokedex/adapters/http/` | Adaptador de entrada: controlador HTTP puro, sin Padrino |
| `src/pokedex/adapters/poke_api/` | Adaptador de salida hacia PokéAPI |
| `src/pokedex/adapters/postgres/` | Adaptador de salida hacia PostgreSQL |
| `src/pokedex/composition_root.rb` | Elige y conecta los adaptadores concretos |
| `app/`, `public/` | Padrino (rutas y página) y frontend en clases de JavaScript |

Las dependencias apuntan siempre hacia adentro: la fachada, el dominio y los puertos no conocen
HTTP, SQL, Padrino ni PokéAPI.

## API REST

Solo se admiten `GET` y `POST`; los demás métodos reciben un `405`. El contrato completo está en
[docs/openapi.yaml](docs/openapi.yaml) y los tests de integración validan las respuestas contra él.

| Método y ruta | Resultado |
|---|---|
| `GET /` | La página web |
| `POST /api/v1/pokemons` con `{"name": "pikachu"}` | `201` si es nuevo, `200` si ya se conocía |
| `GET /api/v1/pokemons/:name` | Un Pokémon ya descubierto |
| `GET /health` | Estado y commit desplegado |

## Calidad: pipeline CI

```bash
bin/ci
```

Corre, en este orden y dentro de Docker: **linter → unitarios → integración → Gherkin**. Si una
etapa falla, se detiene. También puedes correr algunas etapas: `bin/ci lint unit`.

Los escenarios de negocio están en [features/](features/descubrir_pokemon.feature). Los tests
simulan PokéAPI y no salen a internet.

El pipeline se ejecuta en dos momentos:

1. **Antes de subir código:** el hook `pre-push`, que activa `bin/setup`, bloquea el push si algo falla.
   Cada persona que clone el repositorio debe ejecutar `bin/setup`.
2. **En GitHub:** [ci.yml](.github/workflows/ci.yml) corre en cada push a `main` y en cada pull request.

## Credenciales

Ninguna credencial real se guarda en el repositorio.

| Credencial | Ambiente | Quién la genera | Dónde se guarda |
|---|---|---|---|
| `POSTGRES_PASSWORD` | Local | `bin/setup`, al azar | `.env` (ignorado por git) |
| `test` / `test` | Tests | Fija: base temporal y aislada | `compose.test.yml` |
| `DATABASE_URL` | Producción | Render, al crear la base | Render, en el servicio web |
| `RENDER_DEPLOY_HOOK_URL` | CI/CD | Render, al crear el servicio | Secreto de GitHub, entorno `production` |

`RENDER_APP_URL` es la URL pública de la aplicación. No es secreta: se guarda como variable.

La aplicación no usa sesiones ni cookies y PokéAPI no pide clave, así que no hacen falta más secretos.

Si cambias la contraseña en `.env` después del primer arranque, la base local conserva la anterior.
Para recrearla, **borrando sus datos**, ejecuta `docker compose down --volumes`.

## Producción: configuración inicial

Se hace una sola vez, con el código ya subido a la rama `main` de GitHub.

1. **Crear la infraestructura.** En Render, elige **New → Blueprint** y conecta el repositorio.
   Render lee [render.yaml](render.yaml), crea `pokedex-db` y `pokedex-web`, y los conecta. La
   creación también hace el primer despliegue.
2. **Copiar el deploy hook.** En Render, entra en `pokedex-web` → **Settings → Deploy Hook**. Esa URL
   permite desplegar el servicio: trátala como una contraseña.
3. **Configurar GitHub.** En **Settings → Environments**, crea el entorno `production` y agrega:
   - el **secreto** `RENDER_DEPLOY_HOOK_URL`, con la URL del paso 2;
   - la **variable** `RENDER_APP_URL`, con la URL pública de `pokedex-web`
     (por ejemplo, `https://pokedex-web.onrender.com`).

## Desplegar: pipeline CI/CD

Para desplegar, crea un tag sobre un commit de `main`:

```bash
git tag -a v1.0.0 -m "Versión 1.0.0"
```

```bash
git push origin v1.0.0
```

[cd.yml](.github/workflows/cd.yml) hace lo siguiente:

1. Corre todo el pipeline CI.
2. Verifica que el commit pertenezca a `main`.
3. Le pide a Render que despliegue exactamente ese commit.
4. Espera a que `/health` informe ese commit. Si no aparece, el pipeline falla.

Al arrancar, el contenedor aplica las migraciones pendientes antes de recibir tráfico. Si una
falla, el despliegue falla. Las migraciones deben ser compatibles con la versión anterior, que
sigue activa mientras tanto.

Los push a `main` no despliegan código (`autoDeployTrigger: off`). La excepción son los cambios en
`render.yaml`: Render los sincroniza y pueden provocar un despliegue. Para evitarlo, desactiva
**Auto Sync** en el blueprint.

## Límites del plan gratuito de Render

- La base gratuita **vence a los 30 días** y no tiene copias de seguridad. Para conservar los datos,
  cambia su `plan` en `render.yaml` por uno pago. Solo se permite una base gratuita por workspace.
- El servicio web se suspende tras 15 minutos sin uso. La visita siguiente tarda cerca de un minuto.

## Alcance

- Se busca por especie. Las formas alternativas, como `charizard-mega-x`, no se pueden buscar por separado.
- Las habilidades y los movimientos se muestran en inglés. Lo demás está en español, salvo las
  descripciones que PokéAPI no tiene traducidas.
- Los datos guardados no se actualizan solos si PokéAPI los cambia.
