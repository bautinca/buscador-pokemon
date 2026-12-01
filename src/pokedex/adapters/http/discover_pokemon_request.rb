# frozen_string_literal: true

require 'json'

module Pokedex
  module Adapters
    module Http
      # Interpreta el cuerpo de POST /api/v1/pokemons.
      class DiscoverPokemonRequest
        MEDIA_TYPE = 'application/json'

        def initialize(media_type:, body:)
          @media_type = media_type
          @body = body
        end

        def pokemon_name
          unless @media_type == MEDIA_TYPE
            raise UnsupportedMediaType, "El Content-Type debe ser #{MEDIA_TYPE}"
          end

          case JSON.parse(@body, symbolize_names: true)
          in { name: String => name } then name
          else raise BadRequest, 'Falta el campo "name" con el nombre del Pokémon'
          end
        rescue JSON::ParserError, EncodingError
          raise BadRequest, 'El cuerpo debe ser un JSON válido'
        end
      end
    end
  end
end
