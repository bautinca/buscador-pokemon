# frozen_string_literal: true

module Pokedex
  module Domain
    # Contextura física, expresada en decímetros y hectogramos.
    class Physique < Data.define(:decimetres, :hectograms)
      UNITS_PER_STANDARD_UNIT = 10.0

      def metres
        decimetres / UNITS_PER_STANDARD_UNIT
      end

      def kilograms
        hectograms / UNITS_PER_STANDARD_UNIT
      end
    end
  end
end
