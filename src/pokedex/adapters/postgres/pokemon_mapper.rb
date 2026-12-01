# frozen_string_literal: true

require 'json'

module Pokedex
  module Adapters
    module Postgres
      # Convierte entre el agregado Pokemon y una fila de la tabla pokemons.
      class PokemonMapper
        def to_row(pokemon)
          {
            name: pokemon.name.to_s,
            number: pokemon.number,
            image_url: pokemon.image_url,
            height_dm: pokemon.physique.decimetres,
            weight_hg: pokemon.physique.hectograms,
            base_experience: pokemon.base_experience,
            **documents(pokemon)
          }
        end

        def to_pokemon(row)
          Domain::Pokemon.new(
            name: Domain::PokemonName.new(row.fetch(:name)),
            physique: Domain::Physique.new(decimetres: row.fetch(:height_dm),
                                           hectograms: row.fetch(:weight_hg)),
            **row.slice(:number, :image_url, :base_experience),
            **collections(row),
            species: Domain::Species.new(**parse(row, :species))
          )
        end

        private

        def documents(pokemon)
          {
            types: pokemon.types,
            abilities: pokemon.abilities.map(&:to_h),
            stats: pokemon.stats.map(&:to_h),
            moves: pokemon.moves,
            species: pokemon.species.to_h
          }.transform_values { |document| Sequel.cast(JSON.generate(document), :jsonb) }
        end

        def collections(row)
          {
            types: parse(row, :types),
            abilities: parse(row, :abilities).map { |ability| Domain::Ability.new(**ability) },
            stats: parse(row, :stats).map { |stat| Domain::Stat.new(**stat) },
            moves: parse(row, :moves)
          }
        end

        def parse(row, column)
          JSON.parse(row.fetch(column), symbolize_names: true)
        end
      end
    end
  end
end
