# frozen_string_literal: true

# Persona que usa la aplicación a través de su API HTTP, igual que la página web.
class Visitor
  include Rack::Test::Methods

  attr_reader :app

  def initialize(app)
    @app = app
  end

  def search(name)
    post '/api/v1/pokemons', JSON.generate(name:), 'CONTENT_TYPE' => 'application/json'
  end

  def pokemon
    raise "La búsqueda falló: #{last_response.body}" unless last_response.successful?

    answer
  end

  def message
    answer.fetch('error').fetch('message')
  end

  private

  def answer
    JSON.parse(last_response.body)
  end
end
