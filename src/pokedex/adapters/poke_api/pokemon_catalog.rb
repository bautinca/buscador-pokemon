# frozen_string_literal: true

module Pokedex
  module Adapters
    module PokeApi
      # Implementa el puerto de catálogo usando https://pokeapi.co
      #
      # Se parte de la especie porque algunos Pokémon (por ejemplo Deoxys) solo
      # existen como variedades ("deoxys-normal") en el recurso /pokemon.
      class PokemonCatalog < Ports::PokemonCatalog
        def initialize(client:, translator:)
          super()
          @client = client
          @translator = translator
        end

        def fetch(name)
          species = fetch_species(name)
          @translator.translate(name, fetch_default_variety(species), species)
        rescue KeyError, TypeError
          # La respuesta no tiene el formato esperado.
          raise Domain::CatalogUnavailable
        end

        private

        def fetch_species(name)
          @client.get("pokemon-species/#{name}")
        rescue ResourceNotFound
          raise Domain::PokemonNotFound
        end

        def fetch_default_variety(species)
          variety = species.fetch('varieties').find { |candidate| candidate.fetch('is_default') }
          raise Domain::CatalogUnavailable unless variety

          @client.get("pokemon/#{variety.fetch('pokemon').fetch('name')}")
        rescue ResourceNotFound
          raise Domain::CatalogUnavailable
        end
      end
    end
  end
end
