# frozen_string_literal: true

require 'json'
require 'net/http'
require 'openssl'

module Pokedex
  module Adapters
    module PokeApi
      # Cliente HTTP de PokéAPI: solo sabe pedir recursos JSON.
      class Client
        TIMEOUT_SECONDS = 5
        NETWORK_ERRORS = [SystemCallError, SocketError, IOError, Timeout::Error,
                          OpenSSL::SSL::SSLError, Net::ProtocolError,
                          Net::HTTPBadResponse].freeze

        def initialize(base_url)
          @base_url = base_url.delete_suffix('/')
        end

        def get(path)
          parse(request(URI("#{@base_url}/#{path}")))
        rescue *NETWORK_ERRORS, JSON::ParserError
          raise Domain::CatalogUnavailable
        end

        private

        def request(uri)
          Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https',
                                              open_timeout: TIMEOUT_SECONDS,
                                              read_timeout: TIMEOUT_SECONDS) do |http|
            http.get(uri.request_uri, 'Accept' => 'application/json')
          end
        end

        def parse(response)
          case response
          when Net::HTTPSuccess then JSON.parse(response.body)
          when Net::HTTPNotFound then raise ResourceNotFound
          else raise Domain::CatalogUnavailable
          end
        end
      end
    end
  end
end
