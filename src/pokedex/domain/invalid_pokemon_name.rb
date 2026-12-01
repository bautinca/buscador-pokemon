# frozen_string_literal: true

module Pokedex
  module Domain
    class InvalidPokemonName < Error
      def initialize(message = 'El nombre del Pokémon no es válido')
        super
      end
    end
  end
end
