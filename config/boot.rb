# frozen_string_literal: true

ENV['RACK_ENV'] ||= 'development'
RACK_ENV = ENV.fetch('RACK_ENV') unless defined?(RACK_ENV)
PADRINO_ROOT = File.expand_path('..', __dir__) unless defined?(PADRINO_ROOT)

require_relative 'environment'
require 'padrino-core'
require 'padrino-helpers'

Padrino::Logger::Config[:production][:stream] = :stdout
Padrino::Logger::Config[:development][:stream] = :stdout

Padrino.load!
