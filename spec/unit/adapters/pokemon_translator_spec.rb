# frozen_string_literal: true

RSpec.describe Pokedex::Adapters::PokeApi::PokemonTranslator do
  let(:server) { PokeApiServer.new }
  let(:pokemon_json) { server.fixture('pokemon-pikachu') }
  let(:species_json) { server.fixture('species-pikachu') }
  let(:pokemon) do
    described_class.new.translate(Pokedex::Domain::PokemonName.new('pikachu'),
                                  pokemon_json, species_json)
  end

  it 'traduce los datos del Pokémon' do
    expect(pokemon).to have_attributes(
      number: 25, types: ['electric'], total_stats: 320, base_experience: 112
    )
    expect(pokemon.abilities.map(&:to_h)).to eq(
      [{ name: 'static', hidden: false }, { name: 'lightning-rod', hidden: true }]
    )
  end

  it 'prefiere los textos en español y los deja en una sola línea' do
    expect(pokemon.species.genus).to eq('Pokémon Ratón')
    expect(pokemon.species.description).to start_with('Levanta su cola').and(satisfy do |text|
      !text.include?("\n")
    end)
  end

  it 'usa el inglés si no hay textos en español' do
    species_json['genera'].reject! { |entry| entry['language']['name'] == 'es' }

    expect(pokemon.species.genus).to eq('Mouse Pokémon')
  end

  it 'admite Pokémon sin textos, hábitat ni preevolución' do
    species_json.merge!('genera' => [], 'flavor_text_entries' => [], 'habitat' => nil,
                        'evolves_from_species' => nil)

    expect(pokemon.species).to have_attributes(genus: nil, description: nil, habitat: nil,
                                               evolves_from: nil)
  end

  it 'usa la imagen alternativa si falta la ilustración oficial' do
    pokemon_json['sprites']['other']['official-artwork']['front_default'] = nil

    expect(pokemon.image_url).to eq(pokemon_json['sprites']['front_default'])
  end

  { 'is_legendary' => 'legendary', 'is_mythical' => 'mythical' }.each do |flag, rarity|
    it "reconoce la rareza #{rarity}" do
      species_json[flag] = true

      expect(pokemon.species.rarity).to eq(rarity)
    end
  end
end
