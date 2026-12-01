# frozen_string_literal: true

module Pokedex
  module Domain
    # Nombre canónico: "Mr. Mime", "mr mime" y "MR-MIME" son el mismo nombre.
    class PokemonName
      MAX_LENGTH = 50
      FORMAT = /\A[a-z][a-z0-9]*(?:-[a-z0-9]+)*\z/
      GENDER_SUFFIXES = { '♀' => '-f', '♂' => '-m' }.freeze

      attr_reader :value

      def initialize(text)
        @value = canonicalize(text).freeze
        raise InvalidPokemonName unless FORMAT.match?(@value)

        freeze
      end

      def ==(other)
        other.is_a?(self.class) && value == other.value
      end
      alias eql? ==

      def hash
        value.hash
      end

      def to_s
        value
      end

      private

      def canonicalize(text)
        raise InvalidPokemonName unless text.valid_encoding? && text.length <= MAX_LENGTH

        without_accents(text)
          .gsub(/[♀♂]/, GENDER_SUFFIXES)
          .downcase
          .gsub(/[.'’:]/, '')
          .strip
          .gsub(/[\s-]+/, '-')
      end

      def without_accents(text)
        text.encode(Encoding::UTF_8).unicode_normalize(:nfd).gsub(/\p{Mn}/, '')
      rescue EncodingError
        raise InvalidPokemonName
      end
    end
  end
end
