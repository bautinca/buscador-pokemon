# frozen_string_literal: true

RSpec.describe Pokedex::Domain::Pokemon do
  it 'suma sus estadísticas' do
    expect(PokemonBuilder.build.total_stats).to eq(125)
  end

  it 'se identifica por su nombre' do
    expect(PokemonBuilder.build(number: 1)).to eq(PokemonBuilder.build(number: 2))
    expect(PokemonBuilder.build(name: 'raichu')).not_to eq(PokemonBuilder.build)
  end

  it 'protege sus colecciones' do
    expect { PokemonBuilder.build.types << 'fire' }.to raise_error(FrozenError)
  end

  it 'expresa su contextura en metros y kilogramos' do
    physique = PokemonBuilder.build.physique

    expect([physique.metres, physique.kilograms]).to eq([0.4, 6.0])
  end
end
