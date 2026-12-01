# frozen_string_literal: true

module Pokedex
  module Ports
    # Puerto de salida: persistencia de los Pokémon descubiertos.
    class PokemonRepository
      # @return [Domain::Pokemon, nil]
      # @raise [Domain::RepositoryUnavailable]
      def find(_name)
        raise NotImplementedError, "#{self.class} debe implementar #find"
      end

      # @raise [Domain::RepositoryUnavailable]
      def save(_pokemon)
        raise NotImplementedError, "#{self.class} debe implementar #save"
      end
    end
  end
end
