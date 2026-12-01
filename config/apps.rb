# frozen_string_literal: true

Padrino.mount('PokedexWeb::App', app_file: Padrino.root('app/app.rb')).to('/')
