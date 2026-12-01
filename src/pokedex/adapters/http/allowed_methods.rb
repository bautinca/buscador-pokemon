# frozen_string_literal: true

module Pokedex
  module Adapters
    module Http
      # Middleware Rack: la aplicación solo habla GET y POST.
      class AllowedMethods
        METHODS = %w[GET POST].freeze

        def initialize(app)
          @app = app
        end

        def call(env)
          return @app.call(env) if METHODS.include?(env['REQUEST_METHOD'])

          JsonResponse.error(status: 405, code: 'method_not_allowed',
                             message: 'Solo se admiten los métodos GET y POST',
                             headers: { 'allow' => METHODS.join(', ') }).to_rack
        end
      end
    end
  end
end
