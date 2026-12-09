/// Model: representa um produto da API DummyJSON.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    this.thumbnail = '',
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String thumbnail;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'thumbnail': thumbnail,
    };
  }

  /// Campos de conteúdo para POST; o identificador é atribuído pela API.
  Map<String, dynamic> toCreateJson() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'thumbnail': thumbnail,
    };
  }

  Product copyWith({
    String? title,
    String? description,
    double? price,
    String? category,
    String? thumbnail,
  }) {
    return Product(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      thumbnail: thumbnail ?? this.thumbnail,
    );
  }
}
