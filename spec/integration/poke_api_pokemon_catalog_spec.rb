# frozen_string_literal: true

RSpec.describe Pokedex::Adapters::PokeApi::PokemonCatalog do
  subject(:catalog) { Pokedex::CompositionRoot.new({}).catalog }

  let(:server) { PokeApiServer.new }

  def fetch(name)
    catalog.fetch(Pokedex::Domain::PokemonName.new(name))
  end

  it 'obtiene un Pokémon' do
    server.knows('pikachu')

    expect(fetch('pikachu')).to have_attributes(number: 25, types: ['electric'])
  end

  it 'obtiene la variedad por defecto de un Pokémon con varias formas' do
    server.knows('deoxys', variety: 'deoxys-normal')

    pokemon = fetch('deoxys')

    expect(pokemon.name.to_s).to eq('deoxys')
    expect(pokemon.species.rarity).to eq('mythical')
  end

  it 'informa que el Pokémon no existe' do
    server.does_not_know('digimon')

    expect { fetch('digimon') }.to raise_error(Pokedex::Domain::PokemonNotFound)
  end

  it 'informa que PokéAPI no responde' do
    server.is_down

    expect { fetch('pikachu') }.to raise_error(Pokedex::Domain::CatalogUnavailable)
  end

  {
    'un error interno' => { status: 500 }, 'un exceso de consultas' => { status: 429 },
    'algo que no es JSON' => { body: '<html>' }, 'un formato inesperado' => { body: '{}' },
    'una especie sin variedades' => { body: '{"varieties":[]}' }
  }.each do |situation, response|
    it "considera no disponible el catálogo ante #{situation}" do
      server.responds('pokemon-species/pikachu', **response)

      expect { fetch('pikachu') }.to raise_error(Pokedex::Domain::CatalogUnavailable)
    end
  end
end
