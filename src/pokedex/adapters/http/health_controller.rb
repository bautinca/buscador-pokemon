# frozen_string_literal: true

module Pokedex
  module Adapters
    module Http
      # Informa qué commit está sirviendo tráfico; el despliegue lo usa para verificarse.
      class HealthController
        def initialize(commit:)
          @commit = commit
        end

        # GET /health
        def show
          JsonResponse.new(status: 200, body: { status: 'ok', commit: @commit },
                           headers: { 'cache-control' => 'no-store' })
        end
      end
    end
  end
end
