# syntax=docker/dockerfile:1

FROM ruby:3.4-slim AS base
WORKDIR /app
RUN apt-get update \
  && apt-get install -y --no-install-recommends libpq5 \
  && rm -rf /var/lib/apt/lists/*
ENV BUNDLE_FROZEN=true \
    LANG=C.UTF-8

# Herramientas de compilación: nunca llegan a la imagen de producción.
FROM base AS builder
RUN apt-get update \
  && apt-get install -y --no-install-recommends build-essential libpq-dev libyaml-dev \
  && rm -rf /var/lib/apt/lists/*
COPY Gemfile Gemfile.lock ./

# Imagen de desarrollo local y de tests.
FROM builder AS development
RUN bundle install --jobs 4
COPY . .
EXPOSE 3000
CMD ["bin/start"]

FROM builder AS production-gems
ENV BUNDLE_WITHOUT=development:test
RUN bundle install --jobs 4 && rm -rf /usr/local/bundle/cache

# Última etapa = la que construye Render.
FROM base AS production
ENV RACK_ENV=production \
    BUNDLE_WITHOUT=development:test
RUN useradd --create-home --uid 10001 app
COPY --from=production-gems /usr/local/bundle /usr/local/bundle
COPY --chown=app:app . .
USER app
EXPOSE 10000
CMD ["bin/start"]
