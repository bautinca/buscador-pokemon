# frozen_string_literal: true

require 'rack/test'
require 'rspec/expectations'
require 'webmock'
require_relative '../../spec/support/test_application'
require_relative '../../spec/support/poke_api_server'
require_relative 'visitor'

# Da acceso a los actores de los escenarios.
module Actors
  def visitor
    @visitor ||= Visitor.new(TestApplication.instance.rack_app)
  end

  def poke_api
    @poke_api ||= PokeApiServer.new
  end
end

World(Actors)

BeforeAll do
  WebMock.enable!
  WebMock.disable_net_connect!
  TestApplication.instance.prepare
end

Before { TestApplication.instance.clear }
After { WebMock.reset! }
