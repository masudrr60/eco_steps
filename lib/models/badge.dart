enum BadgeTier { bronze, silver, gold }

class BadgeModel {
  final BadgeTier tier;
  final int threshold;

  const BadgeModel({required this.tier, required this.threshold});


  String get name => switch (tier) {
        BadgeTier.bronze => 'Bronze',
        BadgeTier.silver => 'Silver',
        BadgeTier.gold => 'Gold',
      };
}
