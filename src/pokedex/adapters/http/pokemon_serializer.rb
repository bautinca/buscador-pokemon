# frozen_string_literal: true

module Pokedex
  module Adapters
    module Http
      # Representación JSON de un Pokémon (ver docs/openapi.yaml).
      class PokemonSerializer
        def serialize(pokemon)
          identity(pokemon).merge(
            height_m: pokemon.physique.metres,
            weight_kg: pokemon.physique.kilograms,
            base_experience: pokemon.base_experience,
            types: pokemon.types,
            abilities: pokemon.abilities.map(&:to_h),
            stats: pokemon.stats.map(&:to_h),
            total_stats: pokemon.total_stats,
            moves: pokemon.moves,
            species: pokemon.species.to_h
          )
        end

        private

        def identity(pokemon)
          { number: pokemon.number, name: pokemon.name.to_s, image_url: pokemon.image_url }
        end
      end
    end
  end
end
