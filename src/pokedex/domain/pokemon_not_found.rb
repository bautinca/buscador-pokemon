# frozen_string_literal: true

module Pokedex
  module Domain
    class PokemonNotFound < Error
      def initialize(message = 'No encontramos ningún Pokémon con ese nombre')
        super
      end
    end
  end
end
