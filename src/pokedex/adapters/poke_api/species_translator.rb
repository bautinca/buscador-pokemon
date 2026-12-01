# frozen_string_literal: true

module Pokedex
  module Adapters
    module PokeApi
      # Traduce la especie, con sus textos en español (o en inglés si no hay).
      class SpeciesTranslator
        LANGUAGES = %w[es en].freeze

        def translate(species)
          Domain::Species.new(
            genus: localized(species.fetch('genera'), 'genus'),
            description: localized(species.fetch('flavor_text_entries'), 'flavor_text'),
            generation: species.fetch('generation').fetch('name'),
            habitat: species.dig('habitat', 'name'),
            color: species.dig('color', 'name'),
            capture_rate: species['capture_rate'],
            base_happiness: species['base_happiness'],
            evolves_from: species.dig('evolves_from_species', 'name'),
            rarity: rarity(species)
          )
        end

        private

        def localized(entries, key)
          entry = LANGUAGES.lazy.filter_map { |language| in_language(entries, language) }.first
          entry&.fetch(key)&.gsub(/[[:space:]]+/, ' ')
        end

        def in_language(entries, language)
          entries.find { |entry| entry.fetch('language').fetch('name') == language }
        end

        def rarity(species)
          return 'mythical' if species['is_mythical']
          return 'legendary' if species['is_legendary']

          'common'
        end
      end
    end
  end
end
