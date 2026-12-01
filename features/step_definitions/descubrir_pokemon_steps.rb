# frozen_string_literal: true

Dado('que existe el Pokémon {string}') do |name|
  poke_api.knows(name)
end

Dado('que existe el Pokémon {string} cuya forma habitual es {string}') do |name, variety|
  poke_api.knows(name, variety:)
end

Dado('que no existe el Pokémon {string}') do |name|
  poke_api.does_not_know(name)
end

Dado('que ya descubrí el Pokémon {string}') do |name|
  visitor.search(name)
  visitor.pokemon
end

Dado(/^(?:que )?el catálogo de Pokémon dejó de estar disponible$/) do
  poke_api.is_down
end

Cuando('busco el Pokémon {string}') do |name|
  visitor.search(name)
end

Entonces('veo que es el Pokémon número {int}') do |number|
  expect(visitor.pokemon).to include('number' => number)
end

Entonces('veo que es de tipo {string}') do |type|
  expect(visitor.pokemon.fetch('types')).to include(type)
end

Entonces('veo que mide {float} metros y pesa {float} kilogramos') do |metres, kilograms|
  expect(visitor.pokemon).to include('height_m' => metres, 'weight_kg' => kilograms)
end

Entonces('veo que su estadística total es {int}') do |total|
  expect(visitor.pokemon).to include('total_stats' => total)
end

Entonces('veo su imagen de portada') do
  expect(visitor.pokemon.fetch('image_url')).to match(%r{\Ahttps://.+\.png\z})
end

Entonces('veo que es un Pokémon singular') do
  expect(visitor.pokemon.fetch('species')).to include('rarity' => 'mythical')
end

Entonces('me informan {string}') do |message|
  expect(visitor.message).to eq(message)
end
