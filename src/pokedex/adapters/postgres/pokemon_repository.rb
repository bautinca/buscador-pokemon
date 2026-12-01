# frozen_string_literal: true

module Pokedex
  module Adapters
    module Postgres
      # Implementa el puerto de persistencia sobre PostgreSQL.
      class PokemonRepository < Ports::PokemonRepository
        def initialize(database:, mapper:)
          super()
          @database = database
          @mapper = mapper
        end

        def find(name)
          row = guard { pokemons.first(name: name.to_s) }
          row && @mapper.to_pokemon(row)
        end

        # Si dos personas descubren el mismo Pokémon a la vez, se guarda una sola fila.
        def save(pokemon)
          guard { pokemons.insert_conflict(target: :name).insert(@mapper.to_row(pokemon)) }
        end

        private

        def pokemons
          @database[:pokemons]
        end

        def guard
          yield
        rescue Sequel::DatabaseError, Sequel::PoolTimeout
          raise Domain::RepositoryUnavailable
        end
      end
    end
  end
end
