export class PokedexError extends Error {}

/** Habla con la API REST de la aplicación. */
export class PokedexClient {
  #url;

  constructor(url) {
    this.#url = url;
  }

  async discover(name) {
    const response = await this.#post({ name });
    const body = await response.json().catch(() => null);
    if (response.ok && body) return body;

    throw new PokedexError(body?.error?.message ?? 'Ocurrió un error inesperado. Intenta de nuevo.');
  }

  async #post(payload) {
    try {
      return await fetch(this.#url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
    } catch {
      throw new PokedexError('No pudimos conectarnos. Revisa tu conexión e intenta de nuevo.');
    }
  }
}
