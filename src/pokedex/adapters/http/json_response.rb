# frozen_string_literal: true

require 'json'

module Pokedex
  module Adapters
    module Http
      class JsonResponse
        HEADERS = { 'content-type' => 'application/json; charset=utf-8' }.freeze

        attr_reader :status, :body, :headers

        def initialize(status:, body:, headers: {})
          @status = status
          @body = body
          @headers = HEADERS.merge(headers)
        end

        def self.error(status:, code:, message:, headers: {})
          new(status:, body: { error: { code:, message: } }, headers:)
        end

        def to_rack
          [status, headers.dup, [JSON.generate(body)]]
        end
      end
    end
  end
end
