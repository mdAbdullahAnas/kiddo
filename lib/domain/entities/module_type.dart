enum ModuleType {
  math,
  geometry,
  iq,
  puzzle,
  matching,
  guessing;

  String get displayName {
    switch (this) {
      case ModuleType.math: return 'Math';
      case ModuleType.geometry: return 'Geometry';
      case ModuleType.iq: return 'IQ Test';
      case ModuleType.puzzle: return 'Puzzle';
      case ModuleType.matching: return 'Matching';
      case ModuleType.guessing: return 'Guessing';
    }
  }
}
