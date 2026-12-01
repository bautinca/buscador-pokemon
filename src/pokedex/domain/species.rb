# frozen_string_literal: true

module Pokedex
  module Domain
    class Species < Data.define(:genus, :description, :generation, :habitat, :color,
                                :capture_rate, :base_happiness, :evolves_from, :rarity)
    end
  end
end
