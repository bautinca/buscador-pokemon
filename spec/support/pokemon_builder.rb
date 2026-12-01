# frozen_string_literal: true

# Construye Pokémon de ejemplo, variando solo lo que le importa a cada test.
class PokemonBuilder
  DOMAIN = Pokedex::Domain

  def self.build(**overrides)
    new.build(**overrides)
  end

  def build(name: 'pikachu', **overrides)
    DOMAIN::Pokemon.new(name: DOMAIN::PokemonName.new(name), **defaults, **overrides)
  end

  private

  def defaults
    {
      number: 25, image_url: 'https://example.test/25.png', base_experience: 112,
      physique: DOMAIN::Physique.new(decimetres: 4, hectograms: 60),
      types: ['electric'], moves: ['thunder-shock'],
      abilities: [DOMAIN::Ability.new(name: 'static', hidden: false)],
      stats: [DOMAIN::Stat.new(name: 'hp', value: 35), DOMAIN::Stat.new(name: 'speed', value: 90)],
      species:
    }
  end

  def species
    DOMAIN::Species.new(
      genus: 'Pokémon Ratón', description: 'Levanta su cola.', generation: 'generation-i',
      habitat: 'forest', color: 'yellow', capture_rate: 190, base_happiness: 50,
      evolves_from: 'pichu', rarity: 'common'
    )
  end
end
