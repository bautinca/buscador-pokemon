# frozen_string_literal: true

require 'bundler/setup'
require 'zeitwerk'

# Carga el hexágono y sus adaptadores, sin Padrino.
Zeitwerk::Loader.new.tap do |loader|
  loader.push_dir(File.expand_path('../src', __dir__))
  loader.setup
  loader.eager_load
end
