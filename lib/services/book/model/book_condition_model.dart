class BookConditionModel {
  final String id;
  final String bookId;
  final String coverCondition; // excellent, good, fair, poor
  final String pagesCondition;
  final String bindingCondition;
  final bool hasDamage;
  final String? damageDescription;
  final DateTime createdAt;

  BookConditionModel({
    required this.id,
    required this.bookId,
    required this.coverCondition,
    required this.pagesCondition,
    required this.bindingCondition,
    this.hasDamage = false,
    this.damageDescription,
    required this.createdAt,
  });

  factory BookConditionModel.fromJson(Map<String, dynamic> json) {
    return BookConditionModel(
      id: json['id'] as String,
      bookId: json['book_id'] as String,
      coverCondition: json['cover_condition'] as String,
      pagesCondition: json['pages_condition'] as String,
      bindingCondition: json['binding_condition'] as String,
      hasDamage: json['has_damage'] as bool? ?? false,
      damageDescription: json['damage_description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'cover_condition': coverCondition,
      'pages_condition': pagesCondition,
      'binding_condition': bindingCondition,
      'has_damage': hasDamage,
      'damage_description': damageDescription,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get coverConditionLabel {
    switch (coverCondition) {
      case 'excellent':
        return 'Sangat Baik';
      case 'good':
        return 'Baik';
      case 'fair':
        return 'Cukup';
      case 'poor':
        return 'Kurang';
      default:
        return coverCondition;
    }
  }

  String get pagesConditionLabel {
    switch (pagesCondition) {
      case 'excellent':
        return 'Sangat Baik';
      case 'good':
        return 'Baik';
      case 'fair':
        return 'Cukup';
      case 'poor':
        return 'Kurang';
      default:
        return pagesCondition;
    }
  }

  String get bindingConditionLabel {
    switch (bindingCondition) {
      case 'excellent':
        return 'Sangat Baik';
      case 'good':
        return 'Baik';
      case 'fair':
        return 'Cukup';
      case 'poor':
        return 'Kurang';
      default:
        return bindingCondition;
    }
  }
}
