import { Vocabulary } from './vocabulary.js';

const MAX_STAT = 255;
const UNKNOWN = 'Desconocido';

/** Dibuja un Pokémon. Usa textContent, nunca HTML, para los datos externos. */
export class PokemonView {
  #root;
  #vocabulary;
  #numbers = new Intl.NumberFormat('es');

  constructor(root, vocabulary = new Vocabulary()) {
    this.#root = root;
    this.#vocabulary = vocabulary;
  }

  show(pokemon) {
    this.#root.dataset.type = pokemon.types[0] ?? 'normal';
    this.#showCover(pokemon);
    this.#showStats(pokemon);
    this.#showFacts(pokemon);
    this.#showLists(pokemon);
    this.#root.hidden = false;
  }

  hide() {
    this.#root.hidden = true;
  }

  #showCover({ number, name, image_url: imageUrl, species }) {
    const readableName = this.#vocabulary.humanize(name);
    this.#setField('number', `N.º ${String(number).padStart(4, '0')}`);
    this.#setField('name', readableName);
    this.#setField('genus', species.genus ?? '');
    this.#setField('description', species.description ?? '');

    const image = this.#find('#cover-image');
    image.hidden = !imageUrl;
    image.alt = `Ilustración de ${readableName}`;
    // Se quita la imagen anterior para no mostrarla mientras carga la nueva.
    image.removeAttribute('src');
    if (imageUrl) image.src = imageUrl;
  }

  #showStats({ stats, total_stats: total }) {
    const rows = stats.flatMap(({ name, value }) => {
      const label = this.#vocabulary.translate(name);
      const meter = this.#element('meter');
      meter.max = MAX_STAT;
      meter.value = value;
      meter.setAttribute('aria-label', label);
      const meterCell = this.#element('dd');
      meterCell.append(meter);
      return [this.#element('dt', label), this.#element('dd', value), meterCell];
    });
    this.#find('#stats').replaceChildren(
      ...rows, this.#element('dt', 'Total'), this.#element('dd', total),
    );
  }

  #showFacts(pokemon) {
    const { species } = pokemon;
    const facts = {
      Altura: `${this.#numbers.format(pokemon.height_m)} m`,
      Peso: `${this.#numbers.format(pokemon.weight_kg)} kg`,
      'Experiencia base': pokemon.base_experience ?? UNKNOWN,
      Generación: this.#vocabulary.generation(species.generation),
      Rareza: this.#vocabulary.translate(species.rarity),
      Hábitat: this.#translateOptional(species.habitat),
      Color: this.#translateOptional(species.color),
      'Índice de captura': species.capture_rate ?? UNKNOWN,
      'Felicidad base': species.base_happiness ?? UNKNOWN,
      'Evoluciona de': species.evolves_from
        ? this.#vocabulary.humanize(species.evolves_from)
        : 'Ninguno',
    };
    this.#find('#facts').replaceChildren(
      ...Object.entries(facts).flatMap(([label, value]) => [
        this.#element('dt', label), this.#element('dd', value),
      ]),
    );
  }

  #showLists({ types, abilities, moves }) {
    this.#setList('types', types.map((type) => this.#vocabulary.translate(type)));
    this.#setList('abilities', abilities.map(({ name, hidden }) => (
      this.#vocabulary.humanize(name) + (hidden ? ' (oculta)' : '')
    )));
    this.#setList('moves', moves.map((move) => this.#vocabulary.humanize(move)));
    this.#setField('moveCount', moves.length);
  }

  #translateOptional(term) {
    return term ? this.#vocabulary.translate(term) : UNKNOWN;
  }

  #setField(name, text) {
    this.#find(`[data-field="${name}"]`).textContent = text;
  }

  #setList(name, items) {
    this.#find(`[data-list="${name}"]`)
      .replaceChildren(...items.map((item) => this.#element('li', item)));
  }

  #element(tag, text = '') {
    const element = document.createElement(tag);
    element.textContent = text;
    return element;
  }

  #find(selector) {
    return this.#root.querySelector(selector);
  }
}
