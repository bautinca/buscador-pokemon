# frozen_string_literal: true

port ENV.fetch('PORT', 3000), '0.0.0.0'
environment ENV.fetch('RACK_ENV', 'development')

# Coincide con el tamaño por defecto del pool de conexiones de Sequel (4).
threads 4, 4
