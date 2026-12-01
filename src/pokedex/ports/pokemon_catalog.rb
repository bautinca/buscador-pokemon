# frozen_string_literal: true

module Pokedex
  module Ports
    # Puerto de salida: fuente externa de información sobre Pokémon.
    class PokemonCatalog
      # @return [Domain::Pokemon]
      # @raise [Domain::PokemonNotFound, Domain::CatalogUnavailable]
      def fetch(_name)
        raise NotImplementedError, "#{self.class} debe implementar #fetch"
      end
    end
  end
end
