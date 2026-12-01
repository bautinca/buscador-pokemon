# frozen_string_literal: true

require 'singleton'
require 'rack/builder'
require_relative '../../config/boot'

# La aplicación real (config.ru) con su base de tests.
class TestApplication
  include Singleton

  def rack_app
    @rack_app ||= Rack::Builder.parse_file(Padrino.root('config.ru'))
  end

  # La limpieza borra datos: solo se permite en el ambiente de tests.
  def prepare
    raise 'Los tests requieren RACK_ENV=test' unless ENV['RACK_ENV'] == 'test'

    composition_root.schema_migrator.migrate
  end

  def clear
    composition_root.database[:pokemons].delete
  end

  def composition_root
    PokedexWeb::App.settings.composition_root
  end
end
