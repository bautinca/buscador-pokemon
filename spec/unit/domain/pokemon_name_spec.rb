# frozen_string_literal: true

RSpec.describe Pokedex::Domain::PokemonName do
  {
    'Pikachu' => 'pikachu', '  PIKACHU  ' => 'pikachu', 'Mr. Mime' => 'mr-mime',
    "Farfetch'd" => 'farfetchd', 'Farfetch’d' => 'farfetchd', 'Flabébé' => 'flabebe',
    'Nidoran♀' => 'nidoran-f', 'Nidoran♂' => 'nidoran-m', 'Type: Null' => 'type-null',
    'Ho-Oh' => 'ho-oh', 'Porygon2' => 'porygon2'
  }.each do |text, canonical|
    it "interpreta #{text.inspect} como #{canonical.inspect}" do
      expect(described_class.new(text).to_s).to eq(canonical)
    end
  end

  ['', '   ', '25', '../type/1', 'pikachu?x=1', "pika\u0000chu", 'ピカチュウ', 'a' * 51,
   "\xFF", "pika\xE9".b].each do |text|
    it "rechaza #{text.inspect}" do
      expect { described_class.new(text) }.to raise_error(Pokedex::Domain::InvalidPokemonName)
    end
  end

  it 'es igual a otro nombre con el mismo valor canónico' do
    names = [described_class.new('Mr. Mime'), described_class.new('mr-mime')]

    expect(names.uniq.size).to eq(1)
  end
end
