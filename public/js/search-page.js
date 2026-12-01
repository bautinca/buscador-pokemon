import { PokedexError } from './pokedex-client.js';

/** Coordina el formulario, la API y la vista del resultado. */
export class SearchPage {
  #form;
  #status;
  #client;
  #view;

  constructor({ form, status, client, view }) {
    this.#form = form;
    this.#status = status;
    this.#client = client;
    this.#view = view;
  }

  start() {
    this.#form.addEventListener('submit', (event) => {
      event.preventDefault();
      this.#search(this.#form.elements.name.value);
    });
  }

  async #search(name) {
    this.#setBusy(true);
    this.#announce('Buscando…');
    try {
      this.#view.show(await this.#client.discover(name));
      this.#announce('');
    } catch (error) {
      if (!(error instanceof PokedexError)) throw error;
      this.#view.hide();
      this.#announce(error.message, 'error');
    } finally {
      this.#setBusy(false);
    }
  }

  #setBusy(busy) {
    this.#form.querySelector('button').disabled = busy;
  }

  #announce(message, kind = 'info') {
    this.#status.textContent = message;
    this.#status.dataset.kind = kind;
  }
}
