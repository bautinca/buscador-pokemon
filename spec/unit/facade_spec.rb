# frozen_string_literal: true

RSpec.describe Pokedex::Facade do
  subject(:facade) { described_class.new(catalog:, repository:) }

  let(:pikachu) { PokemonBuilder.build }
  let(:catalog) { FakePokemonCatalog.new(pikachu) }
  let(:repository) { InMemoryPokemonRepository.new }

  describe '#discover' do
    it 'trae del catálogo un Pokémon nuevo y lo guarda' do
      discovery = facade.discover('Pikachu')

      expect(discovery).to be_first_time
      expect(discovery.pokemon).to eq(pikachu)
      expect(repository.find(pikachu.name)).to eq(pikachu)
    end

    it 'no vuelve a consultar el catálogo por un Pokémon conocido' do
      facade.discover('pikachu')
      discovery = facade.discover('PIKACHU')

      expect(discovery).not_to be_first_time
      expect(discovery.pokemon).to eq(pikachu)
      expect(catalog.requested_names).to eq(['pikachu'])
    end

    it 'informa que el Pokémon no existe' do
      expect { facade.discover('digimon') }.to raise_error(Pokedex::Domain::PokemonNotFound)
    end

    it 'no consulta el catálogo con un nombre inválido' do
      expect { facade.discover('25') }.to raise_error(Pokedex::Domain::InvalidPokemonName)
      expect(catalog.requested_names).to be_empty
    end
  end

  describe '#find' do
    it 'devuelve un Pokémon ya descubierto' do
      repository.save(pikachu)

      expect(facade.find('Pikachu')).to eq(pikachu)
    end

    it 'no recurre al catálogo si todavía no fue descubierto' do
      expect { facade.find('pikachu') }.to raise_error(Pokedex::Domain::PokemonNotFound)
      expect(catalog.requested_names).to be_empty
    end
  end
end
