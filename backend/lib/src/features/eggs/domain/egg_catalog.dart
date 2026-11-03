enum EggType {
  ornitorenk('ornitorenk', 'Ornitorenk', 1),
  dragon('dragon', 'Dragon', 2),
  pterozor('pterozor', 'Pterozor', 3),
  tyrannosaurus('t-rex', 'T-Rex', 4),
  elephantBird('elephant-bird', 'Elephant bird egg', 5),
  anka('anka', 'Anka', 6),
  ebabil('ebabil', 'Ebabil', 7);

  const EggType(this.id, this.label, this.valueOrder);

  final String id;
  final String label;
  final int valueOrder;
}

enum EggDifficulty {
  bronze('bronz', 'Bronz', 1),
  silver('gumus', 'Gümüş', 2),
  gold('altin', 'Altın', 3),
  diamond('elmas', 'Elmas', 4),
  rare('nadir', 'Nadir', 5),
  yekta('yekta', 'Yekta', 6);

  const EggDifficulty(this.id, this.label, this.level);

  final String id;
  final String label;
  final int level;
}

final class EggConfiguration {
  const EggConfiguration({
    required this.id,
    required this.eggTypeId,
    required this.difficultyId,
    required this.tapRequirement,
    required this.crackStages,
  });

  final String id;
  final String eggTypeId;
  final String difficultyId;
  final int tapRequirement;
  final List<int> crackStages;

  Map<String, Object?> toJson() => {
        'id': id,
        'eggTypeId': eggTypeId,
        'difficultyId': difficultyId,
        'tapRequirement': tapRequirement,
        'crackStages': crackStages,
      };
}

final class EggCatalog {
  const EggCatalog(this.configurations);

  final List<EggConfiguration> configurations;

  Map<String, Object?> toJson() => {
        'eggTypes': [
          for (final type in EggType.values)
            {
              'id': type.id,
              'label': type.label,
              'valueOrder': type.valueOrder,
            },
        ],
        'difficultyTiers': [
          for (final tier in EggDifficulty.values)
            {
              'id': tier.id,
              'label': tier.label,
              'level': tier.level,
            },
        ],
        'configurations': configurations.map((item) => item.toJson()).toList(),
      };
}
