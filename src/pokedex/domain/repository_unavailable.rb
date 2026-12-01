# frozen_string_literal: true

module Pokedex
  module Domain
    class RepositoryUnavailable < Error
      def initialize(message = 'La Pokédex no está disponible')
        super
      end
    end
  end
end
