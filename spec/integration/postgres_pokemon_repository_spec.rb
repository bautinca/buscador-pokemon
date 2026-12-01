# frozen_string_literal: true

require 'integration_helper'

RSpec.describe Pokedex::Adapters::Postgres::PokemonRepository do
  subject(:repository) { TestApplication.instance.composition_root.repository }

  let(:serializer) { Pokedex::Adapters::Http::PokemonSerializer.new }

  it 'recupera un Pokémon con todos sus datos' do
    pokemon = PokemonBuilder.build
    repository.save(pokemon)

    expect(serializer.serialize(repository.find(pokemon.name)))
      .to eq(serializer.serialize(pokemon))
  end

  it 'admite los datos opcionales vacíos' do
    pokemon = PokemonBuilder.build(image_url: nil, base_experience: nil)
    repository.save(pokemon)

    expect(repository.find(pokemon.name)).to have_attributes(image_url: nil, base_experience: nil)
  end

  it 'no encuentra un Pokémon que no fue guardado' do
    expect(repository.find(Pokedex::Domain::PokemonName.new('mew'))).to be_nil
  end

  it 'tolera que el mismo Pokémon se guarde dos veces' do
    2.times { repository.save(PokemonBuilder.build) }

    expect(TestApplication.instance.composition_root.database[:pokemons].count).to eq(1)
  end

  it 'informa que la base no está disponible' do
    database = Sequel.connect('postgres://nadie:nada@127.0.0.1:1/nada', test: false)
    unavailable = described_class.new(database:,
                                      mapper: Pokedex::Adapters::Postgres::PokemonMapper.new)

    expect { unavailable.find(Pokedex::Domain::PokemonName.new('mew')) }
      .to raise_error(Pokedex::Domain::RepositoryUnavailable)
  end
end
