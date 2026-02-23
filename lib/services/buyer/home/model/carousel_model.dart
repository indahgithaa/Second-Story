class CarouselModel {
  final String id;
  final String imageUrl;
  final String redirectLink;
  final int displayOrder;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  CarouselModel({
    required this.id,
    required this.imageUrl,
    required this.redirectLink,
    required this.displayOrder,
    this.isActive = true,
    this.startDate,
    this.endDate,
  });

  factory CarouselModel.fromJson(Map<String, dynamic> json) {
    return CarouselModel(
      id: json['id'] as String,
      imageUrl: json['image_url'] as String,
      redirectLink: json['redirect_link'] as String,
      displayOrder: json['display_order'] as int,
      isActive: json['is_active'] as bool? ?? true,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'] as String)
          : null,
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_url': imageUrl,
      'redirect_link': redirectLink,
      'display_order': displayOrder,
      'is_active': isActive,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
    };
  }
}
