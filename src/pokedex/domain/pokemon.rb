# frozen_string_literal: true

module Pokedex
  module Domain
    # Raíz del agregado. Su identidad es el nombre.
    class Pokemon
      attr_reader :name, :number, :image_url, :physique, :base_experience,
                  :types, :abilities, :stats, :moves, :species

      def initialize(name:, number:, image_url:, physique:, base_experience:,
                     types:, abilities:, stats:, moves:, species:)
        @name = name
        @number = number
        @image_url = image_url
        @physique = physique
        @base_experience = base_experience
        @types = types.dup.freeze
        @abilities = abilities.dup.freeze
        @stats = stats.dup.freeze
        @moves = moves.dup.freeze
        @species = species
      end

      def total_stats
        stats.sum(&:value)
      end

      def ==(other)
        other.is_a?(self.class) && name == other.name
      end
      alias eql? ==

      def hash
        name.hash
      end
    end
  end
end
