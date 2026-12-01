# frozen_string_literal: true

PokedexWeb::App.controllers do
  get '/' do
    render 'index', layout: false
  end
end
