# frozen_string_literal: true

module Pokedex
  module Domain
    class Ability < Data.define(:name, :hidden)
      alias hidden? hidden
    end
  end
end
