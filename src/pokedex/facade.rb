# frozen_string_literal: true

module Pokedex
  # Único punto de contacto con la aplicación. Los adaptadores de entrada
  # hablan solo con esta clase, que coordina el dominio y los puertos de salida.
  class Facade
    def initialize(catalog:, repository:)
      @catalog = catalog
      @repository = repository
    end

    def discover(name_text)
      name = Domain::PokemonName.new(name_text)
      known = @repository.find(name)
      return Domain::Discovery.already_known(known) if known

      Domain::Discovery.first_time(add_from_catalog(name))
    end

    def find(name_text)
      @repository.find(Domain::PokemonName.new(name_text)) ||
        raise(Domain::PokemonNotFound, 'Ese Pokémon todavía no fue descubierto')
    end

    private

    def add_from_catalog(name)
      @catalog.fetch(name).tap { |pokemon| @repository.save(pokemon) }
    end
  end
end
