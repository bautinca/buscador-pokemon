# frozen_string_literal: true

RSpec.describe Pokedex::Adapters::Http::PokemonsController do
  subject(:controller) do
    described_class.new(facade:, serializer: Pokedex::Adapters::Http::PokemonSerializer.new)
  end

  let(:facade) { instance_double(Pokedex::Facade) }

  def discover_request(body: '{"name":"pikachu"}', media_type: 'application/json')
    Pokedex::Adapters::Http::DiscoverPokemonRequest.new(media_type:, body:)
  end

  it 'responde 201 y la ubicación al descubrir un Pokémon' do
    allow(facade).to receive(:discover).with('pikachu').and_return(
      Pokedex::Domain::Discovery.first_time(PokemonBuilder.build)
    )

    response = controller.create(discover_request)

    expect(response.status).to eq(201)
    expect(response.headers).to include('location' => '/api/v1/pokemons/pikachu')
  end

  it 'responde 200 si el Pokémon ya era conocido' do
    allow(facade).to receive(:discover).and_return(
      Pokedex::Domain::Discovery.already_known(PokemonBuilder.build)
    )

    expect(controller.create(discover_request).status).to eq(200)
  end

  {
    Pokedex::Domain::InvalidPokemonName => 422, Pokedex::Domain::PokemonNotFound => 404,
    Pokedex::Domain::CatalogUnavailable => 502, Pokedex::Domain::RepositoryUnavailable => 503
  }.each do |error, status|
    it "traduce #{error.name.split('::').last} a #{status}" do
      allow(facade).to receive(:find).and_raise(error)

      expect(controller.show('pikachu').status).to eq(status)
    end
  end

  ['', '{', '[]', '"pikachu"', 'null', '{}', '{"name":25}', '{"name":null}'].each do |body|
    it "responde 400 si el cuerpo es #{body.inspect}" do
      expect(controller.create(discover_request(body:)).status).to eq(400)
    end
  end

  it 'responde 415 si el cuerpo no es JSON' do
    response = controller.create(discover_request(media_type: 'text/plain'))

    expect(response.status).to eq(415)
  end
end
