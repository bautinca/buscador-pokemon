# frozen_string_literal: true

module Pokedex
  module Adapters
    module Http
      # Controlador HTTP puro: traduce HTTP <-> fachada y nada más.
      # No depende de Padrino, que solo le entrega las peticiones.
      class PokemonsController
        PATH = '/api/v1/pokemons'

        def initialize(facade:, serializer:, error_presenter: ErrorPresenter.new)
          @facade = facade
          @serializer = serializer
          @error_presenter = error_presenter
        end

        # POST /api/v1/pokemons
        def create(discover_request)
          respond do
            discovery = @facade.discover(discover_request.pokemon_name)
            discovery.first_time? ? created(discovery.pokemon) : ok(discovery.pokemon)
          end
        end

        # GET /api/v1/pokemons/:name
        def show(name)
          respond { ok(@facade.find(name)) }
        end

        private

        def respond
          yield
        rescue *ErrorPresenter::HANDLED_ERRORS => e
          @error_presenter.present(e)
        end

        def ok(pokemon)
          JsonResponse.new(status: 200, body: @serializer.serialize(pokemon))
        end

        def created(pokemon)
          JsonResponse.new(status: 201, body: @serializer.serialize(pokemon),
                           headers: { 'location' => "#{PATH}/#{pokemon.name}" })
        end
      end
    end
  end
end
