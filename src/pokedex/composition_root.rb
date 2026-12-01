# frozen_string_literal: true

require 'sequel'

module Pokedex
  # Único lugar donde se eligen y conectan los adaptadores concretos.
  class CompositionRoot
    DEFAULT_POKEAPI_URL = 'https://pokeapi.co/api/v2'
    MIGRATIONS_DIRECTORY = File.expand_path('../../db/migrations', __dir__)

    def initialize(environment)
      @environment = environment
    end

    def pokemons_controller
      @pokemons_controller ||= Adapters::Http::PokemonsController.new(
        facade:, serializer: Adapters::Http::PokemonSerializer.new
      )
    end

    def health_controller
      @health_controller ||= Adapters::Http::HealthController.new(
        commit: @environment.fetch('RENDER_GIT_COMMIT', 'local')
      )
    end

    def facade
      @facade ||= Facade.new(catalog:, repository:)
    end

    def repository
      @repository ||= Adapters::Postgres::PokemonRepository.new(
        database:, mapper: Adapters::Postgres::PokemonMapper.new
      )
    end

    def catalog
      @catalog ||= Adapters::PokeApi::PokemonCatalog.new(
        client: Adapters::PokeApi::Client.new(pokeapi_url),
        translator: Adapters::PokeApi::PokemonTranslator.new
      )
    end

    def schema_migrator
      Adapters::Postgres::SchemaMigrator.new(database:, directory: MIGRATIONS_DIRECTORY)
    end

    # La conexión se abre recién en la primera consulta.
    def database
      @database ||= Sequel.connect(@environment.fetch('DATABASE_URL'), test: false)
    end

    private

    def pokeapi_url
      @environment.fetch('POKEAPI_URL', DEFAULT_POKEAPI_URL)
    end
  end
end
