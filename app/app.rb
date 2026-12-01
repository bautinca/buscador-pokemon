# frozen_string_literal: true

module PokedexWeb
  # Adaptador de entrada: Padrino recibe las peticiones y las delega.
  class App < Padrino::Application
    register Padrino::Rendering
    register Padrino::Helpers

    CONTENT_SECURITY_POLICY = [
      "default-src 'self'",
      "img-src 'self' https://raw.githubusercontent.com",
      "object-src 'none'",
      "base-uri 'none'",
      "frame-ancestors 'none'"
    ].join('; ').freeze

    # Sin sesiones ni cookies. La API solo acepta JSON, que un formulario
    # de otro sitio no puede enviar, por eso no hace falta un token CSRF.
    disable :sessions
    set :protect_from_csrf, false
    set :public_folder, Padrino.root('public')
    set :composition_root, Pokedex::CompositionRoot.new(ENV)

    before do
      headers 'content-security-policy' => CONTENT_SECURITY_POLICY,
              'referrer-policy' => 'no-referrer'
    end
  end
end
