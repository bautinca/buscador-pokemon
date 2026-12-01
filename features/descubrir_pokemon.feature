# language: es
Característica: Descubrir un Pokémon por su nombre
  Como persona curiosa
  Quiero ingresar el nombre de un Pokémon
  Para conocer toda su información y ver su imagen

  Escenario: Descubro un Pokémon
    Dado que existe el Pokémon "pikachu"
    Cuando busco el Pokémon "pikachu"
    Entonces veo que es el Pokémon número 25
    Y veo que es de tipo "electric"
    Y veo que mide 0.4 metros y pesa 6.0 kilogramos
    Y veo que su estadística total es 320
    Y veo su imagen de portada

  Esquema del escenario: Escribo el nombre a mi manera
    Dado que existe el Pokémon "pikachu"
    Cuando busco el Pokémon "<nombre>"
    Entonces veo que es el Pokémon número 25

    Ejemplos:
      | nombre      |
      | PIKACHU     |
      | Pikachu     |
      |  píkachu    |

  Escenario: Descubro un Pokémon que tiene varias formas
    Dado que existe el Pokémon "deoxys" cuya forma habitual es "deoxys-normal"
    Cuando busco el Pokémon "Deoxys"
    Entonces veo que es el Pokémon número 386
    Y veo que es un Pokémon singular

  Escenario: La Pokédex recuerda los Pokémon descubiertos
    Dado que existe el Pokémon "pikachu"
    Y que ya descubrí el Pokémon "pikachu"
    Pero el catálogo de Pokémon dejó de estar disponible
    Cuando busco el Pokémon "pikachu"
    Entonces veo que es el Pokémon número 25

  Escenario: Busco un Pokémon que no existe
    Dado que no existe el Pokémon "digimon"
    Cuando busco el Pokémon "digimon"
    Entonces me informan "No encontramos ningún Pokémon con ese nombre"

  Escenario: Busco sin escribir un nombre
    Cuando busco el Pokémon ""
    Entonces me informan "El nombre del Pokémon no es válido"

  Escenario: El catálogo de Pokémon no está disponible
    Dado que el catálogo de Pokémon dejó de estar disponible
    Cuando busco el Pokémon "pikachu"
    Entonces me informan "El catálogo de Pokémon no está disponible"
