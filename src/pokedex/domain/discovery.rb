# frozen_string_literal: true

module Pokedex
  module Domain
    # Resultado de descubrir un Pokémon: puede ser nuevo o ya conocido.
    class Discovery
      attr_reader :pokemon

      def self.first_time(pokemon)
        new(pokemon, first_time: true)
      end

      def self.already_known(pokemon)
        new(pokemon, first_time: false)
      end

      def initialize(pokemon, first_time:)
        @pokemon = pokemon
        @first_time = first_time
      end
      private_class_method :new

      def first_time?
        @first_time
      end
    end
  end
end
