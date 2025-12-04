
class ItemModel {
  final String id;
  String title;
  final String description;
  final String imageUrl;
  final String brand;
  final double price;
  final DateTime createdAt;

  ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.brand,
    required this.price,
    required this.createdAt,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Untitled',
      description: json['description'] ?? 'No description available',
      imageUrl: json['thumbnail'] ?? json['images']?[0] ?? '',
      brand: json['brand'] ?? 'Unknown Brand',
      price: (json['price'] ?? 0).toDouble(),
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnail': imageUrl,
      'brand': brand,
      'price': price,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ItemModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? brand,
    double? price,
    DateTime? createdAt,
  }) {
    return ItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      brand: brand ?? this.brand,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}