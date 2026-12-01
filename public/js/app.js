import { PokedexClient } from './pokedex-client.js';
import { PokemonView } from './pokemon-view.js';
import { SearchPage } from './search-page.js';

new SearchPage({
  form: document.querySelector('#search-form'),
  status: document.querySelector('#status'),
  client: new PokedexClient('/api/v1/pokemons'),
  view: new PokemonView(document.querySelector('#result')),
}).start();
