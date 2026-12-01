# frozen_string_literal: true

require_relative '../config/environment'
require 'webmock/rspec'
require_relative 'support/pokemon_builder'
require_relative 'support/poke_api_server'
require_relative 'support/in_memory_pokemon_repository'
require_relative 'support/fake_pokemon_catalog'

# Ningún test sale a internet: PokéAPI siempre se simula.
WebMock.disable_net_connect!

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.mock_with(:rspec) { |mocks| mocks.verify_partial_doubles = true }
end
