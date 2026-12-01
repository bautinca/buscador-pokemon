# frozen_string_literal: true

require 'integration_helper'
require 'json_schemer'
require 'rack/test'
require 'yaml'

RSpec.describe 'API HTTP' do
  include Rack::Test::Methods

  let(:app) { TestApplication.instance.rack_app }
  let(:server) { PokeApiServer.new }
  let(:contract) do
    JSONSchemer.openapi(YAML.load_file(Padrino.root('docs/openapi.yaml'), aliases: true))
  end

  def discover(name)
    post '/api/v1/pokemons', JSON.generate(name:), 'CONTENT_TYPE' => 'application/json'
  end

  def expect_response(status, schema)
    expect(last_response.status).to eq(status)
    expect(last_response.media_type).to eq('application/json')
    expect(contract_errors(schema)).to be_empty
  end

  def contract_errors(schema)
    contract.schema(schema).validate(JSON.parse(last_response.body)).map { |error| error['error'] }
  end

  it 'descubre un Pokémon y luego permite consultarlo en su ubicación' do
    server.knows('pikachu')

    discover('Pikachu')
    expect_response(201, 'Pokemon')
    discovered = last_response.body

    get last_response.headers.fetch('location')
    expect_response(200, 'Pokemon')
    expect(last_response.body).to eq(discovered)
  end

  it 'responde 200 al repetir el descubrimiento' do
    server.knows('pikachu')
    discover('pikachu')
    discover('pikachu')

    expect_response(200, 'Pokemon')
  end

  it 'cumple el contrato con un Pokémon sin hábitat' do
    server.knows('deoxys', variety: 'deoxys-normal')
    discover('deoxys')

    expect_response(201, 'Pokemon')
  end

  it 'responde 404 por un Pokémon que no fue descubierto' do
    get '/api/v1/pokemons/mew'

    expect_response(404, 'Error')
  end

  it 'responde 404 por un Pokémon inexistente' do
    server.does_not_know('digimon')
    discover('digimon')

    expect_response(404, 'Error')
  end

  it 'responde 415 a un formulario común' do
    post '/api/v1/pokemons', 'name' => 'pikachu'

    expect_response(415, 'Error')
  end

  it 'responde 422 por un nombre inválido' do
    discover('../type/1')
    expect_response(422, 'Error')

    get '/api/v1/pokemons/25'
    expect_response(422, 'Error')
  end

  it 'rechaza una ruta con una codificación inválida' do
    get '/api/v1/pokemons/%FF'

    expect(last_response).to be_client_error
  end

  it 'responde 502 si PokéAPI no está disponible' do
    server.is_down
    discover('pikachu')

    expect_response(502, 'Error')
  end

  %w[PUT PATCH DELETE OPTIONS HEAD].each do |http_method|
    it "no admite el método #{http_method}" do
      custom_request http_method, '/api/v1/pokemons/pikachu'

      expect(last_response.status).to eq(405)
      expect(last_response.headers).to include('allow' => 'GET, POST')
    end
  end

  it 'informa su estado' do
    get '/health'

    expect_response(200, 'Health')
  end

  it 'sirve la página y sus recursos' do
    get '/'
    paths = last_response.body.scan(%r{(?:href|src)="(/[^"]+)"}).flatten

    expect(paths).to include('/css/app.css', '/js/app.js')
    paths.each do |path|
      get path
      expect(last_response.status).to eq(200), "#{path} no está disponible"
    end
  end
end
