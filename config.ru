# frozen_string_literal: true

require_relative 'config/boot'

use Pokedex::Adapters::Http::AllowedMethods
run Padrino.application
