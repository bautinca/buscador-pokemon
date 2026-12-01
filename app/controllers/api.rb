# frozen_string_literal: true

PokedexWeb::App.controllers do
  post '/api/v1/pokemons' do
    discover_request = Pokedex::Adapters::Http::DiscoverPokemonRequest.new(
      media_type: request.media_type, body: request.body.read
    )
    settings.composition_root.pokemons_controller.create(discover_request).to_rack
  end

  get '/api/v1/pokemons/:name' do
    settings.composition_root.pokemons_controller.show(params[:name]).to_rack
  end

  get '/health' do
    settings.composition_root.health_controller.show.to_rack
  end
end
