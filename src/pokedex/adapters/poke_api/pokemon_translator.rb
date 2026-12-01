# frozen_string_literal: true

module Pokedex
  module Adapters
    module PokeApi
      # Capa anticorrupción: convierte las respuestas de PokéAPI en objetos de dominio.
      class PokemonTranslator
        def initialize(species_translator: SpeciesTranslator.new)
          @species_translator = species_translator
        end

        def translate(name, pokemon, species)
          Domain::Pokemon.new(
            name:,
            number: species.fetch('id'),
            image_url: image_url(pokemon),
            physique: physique(pokemon),
            base_experience: pokemon['base_experience'],
            types: names(pokemon, 'types', 'type'),
            abilities: abilities(pokemon),
            stats: stats(pokemon),
            moves: names(pokemon, 'moves', 'move'),
            species: @species_translator.translate(species)
          )
        end

        private

        def image_url(pokemon)
          pokemon.dig('sprites', 'other', 'official-artwork', 'front_default') ||
            pokemon.dig('sprites', 'front_default')
        end

        def physique(pokemon)
          Domain::Physique.new(decimetres: pokemon.fetch('height'),
                               hectograms: pokemon.fetch('weight'))
        end

        def abilities(pokemon)
          pokemon.fetch('abilities').map do |slot|
            Domain::Ability.new(name: slot.fetch('ability').fetch('name'),
                                hidden: slot.fetch('is_hidden'))
          end
        end

        def stats(pokemon)
          pokemon.fetch('stats').map do |slot|
            Domain::Stat.new(name: slot.fetch('stat').fetch('name'),
                             value: slot.fetch('base_stat'))
          end
        end

        def names(pokemon, collection, resource)
          pokemon.fetch(collection).map { |slot| slot.fetch(resource).fetch('name') }
        end
      end
    end
  end
end
