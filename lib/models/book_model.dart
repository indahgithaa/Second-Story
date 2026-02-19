class BookModel {
  final String id;
  final String sellerId;
  final String title;
  final String author;
  final String? isbn;
  final String description;
  final double price;
  final String condition;
  final List<String> imageUrls;
  final String category;
  final String status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? approvedBy;

  BookModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.author,
    this.isbn,
    required this.description,
    required this.price,
    required this.condition,
    required this.imageUrls,
    required this.category,
    this.status = 'pending',
    this.rejectionReason,
    required this.createdAt,
    this.approvedAt,
    this.approvedBy,
  });

  factory BookModel.fromFirestore(String id, Map<String, dynamic> data) {
    return BookModel(
      id: id,
      sellerId: data['sellerId'] ?? '',
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      isbn: data['isbn'],
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      condition: data['condition'] ?? 'C',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      category: data['category'] ?? 'Other',
      status: data['status'] ?? 'pending',
      rejectionReason: data['rejectionReason'],
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
          : DateTime.now(),
      approvedAt: data['approvedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['approvedAt'])
          : null,
      approvedBy: data['approvedBy'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'sellerId': sellerId,
      'title': title,
      'author': author,
      'isbn': isbn,
      'description': description,
      'price': price,
      'condition': condition,
      'imageUrls': imageUrls,
      'category': category,
      'status': status,
      'rejectionReason': rejectionReason,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'approvedAt': approvedAt?.millisecondsSinceEpoch,
      'approvedBy': approvedBy,
    };
  }

  String get conditionLabel {
    switch (condition) {
      case 'A':
        return 'Like New';
      case 'B':
        return 'Very Good';
      case 'C':
        return 'Good';
      case 'D':
        return 'Needs Attention';
      default:
        return 'Unknown';
    }
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isAvailable => status == 'approved';
}
