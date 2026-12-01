# frozen_string_literal: true

module Pokedex
  module Adapters
    module Http
      # Traduce los errores de la aplicación al lenguaje de HTTP.
      class ErrorPresenter
        MAPPINGS = {
          BadRequest => [400, 'bad_request'],
          Domain::PokemonNotFound => [404, 'pokemon_not_found'],
          UnsupportedMediaType => [415, 'unsupported_media_type'],
          Domain::InvalidPokemonName => [422, 'invalid_pokemon_name'],
          Domain::CatalogUnavailable => [502, 'catalog_unavailable'],
          Domain::RepositoryUnavailable => [503, 'repository_unavailable']
        }.freeze
        HANDLED_ERRORS = MAPPINGS.keys.freeze

        def present(error)
          status, code = MAPPINGS.fetch(error.class)
          JsonResponse.error(status:, code:, message: error.message)
        end
      end
    end
  end
end
