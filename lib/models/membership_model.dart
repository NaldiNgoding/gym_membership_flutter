

class Membership {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  Membership({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });


  factory Membership.fromMap(String id, Map<dynamic, dynamic> map) {
    return Membership(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(), // AMAN int / double
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
    };
  }


  Membership copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
  }) {
    return Membership(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
