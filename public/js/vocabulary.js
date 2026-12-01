const TERMS = {
  // Tipos
  normal: 'Normal', fire: 'Fuego', water: 'Agua', grass: 'Planta', electric: 'Eléctrico',
  ice: 'Hielo', fighting: 'Lucha', poison: 'Veneno', ground: 'Tierra', flying: 'Volador',
  psychic: 'Psíquico', bug: 'Bicho', rock: 'Roca', ghost: 'Fantasma', dragon: 'Dragón',
  dark: 'Siniestro', steel: 'Acero', fairy: 'Hada',
  // Estadísticas
  hp: 'PS', attack: 'Ataque', defense: 'Defensa', 'special-attack': 'Ataque especial',
  'special-defense': 'Defensa especial', speed: 'Velocidad',
  // Hábitats
  cave: 'Cueva', forest: 'Bosque', grassland: 'Pradera', mountain: 'Montaña', rare: 'Raro',
  'rough-terrain': 'Terreno agreste', sea: 'Mar', urban: 'Ciudad', 'waters-edge': 'Orilla',
  // Colores
  black: 'Negro', blue: 'Azul', brown: 'Marrón', gray: 'Gris', green: 'Verde',
  pink: 'Rosa', purple: 'Violeta', red: 'Rojo', white: 'Blanco', yellow: 'Amarillo',
  // Rareza
  common: 'Común', legendary: 'Legendario', mythical: 'Singular',
};

/** Traduce los términos de la API al español y vuelve legibles los demás. */
export class Vocabulary {
  translate(term) {
    return TERMS[term] ?? this.humanize(term);
  }

  humanize(term) {
    return term
      .split('-')
      .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
      .join(' ');
  }

  generation(term) {
    return term.replace('generation-', '').toUpperCase();
  }
}
