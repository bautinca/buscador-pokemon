# frozen_string_literal: true

module Pokedex
  module Domain
    class CatalogUnavailable < Error
      def initialize(message = 'El catálogo de Pokémon no está disponible')
        super
      end
    end
  end
end
