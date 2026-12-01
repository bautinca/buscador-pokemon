# frozen_string_literal: true

require 'json'
require 'webmock'

# Simula PokéAPI con respuestas reales recortadas (spec/fixtures).
class PokeApiServer
  include WebMock::API

  URL = Pokedex::CompositionRoot::DEFAULT_POKEAPI_URL
  FIXTURES = File.expand_path('../fixtures', __dir__)

  def knows(species, variety: species)
    stub_json("pokemon-species/#{species}", fixture("species-#{species}"))
    stub_json("pokemon/#{variety}", fixture("pokemon-#{variety}"))
  end

  def does_not_know(species)
    stub_request(:get, "#{URL}/pokemon-species/#{species}").to_return(status: 404)
  end

  def is_down
    stub_request(:get, /\A#{Regexp.escape(URL)}/).to_timeout
  end

  def responds(path, status: 200, body: '{}')
    stub_request(:get, "#{URL}/#{path}").to_return(status:, body:)
  end

  def fixture(name)
    JSON.parse(File.read(File.join(FIXTURES, "#{name}.json")))
  end

  private

  def stub_json(path, body)
    responds(path, body: JSON.generate(body))
  end
end
