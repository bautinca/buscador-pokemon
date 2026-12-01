# frozen_string_literal: true

class FakePokemonCatalog < Pokedex::Ports::PokemonCatalog
  attr_reader :requested_names

  def initialize(*pokemons)
    super()
    @pokemons = pokemons.to_h { |pokemon| [pokemon.name, pokemon] }
    @requested_names = []
  end

  def fetch(name)
    @requested_names << name.to_s
    @pokemons.fetch(name) { raise Pokedex::Domain::PokemonNotFound }
  end
end
