# frozen_string_literal: true

module Pokedex
  module Adapters
    module Postgres
      class SchemaMigrator
        def initialize(database:, directory:)
          @database = database
          @directory = directory
        end

        # El bloqueo evita que dos instancias migren al mismo tiempo.
        def migrate
          Sequel.extension :migration
          Sequel::Migrator.run(@database, @directory, use_advisory_lock: true)
        end
      end
    end
  end
end
