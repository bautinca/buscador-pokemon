# frozen_string_literal: true

class InMemoryPokemonRepository < Pokedex::Ports::PokemonRepository
  def initialize
    super
    @pokemons = {}
  end

  def find(name)
    @pokemons[name]
  end

  def save(pokemon)
    @pokemons[pokemon.name] = pokemon
  end
end
