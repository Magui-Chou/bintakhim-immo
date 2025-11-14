class PropertyModel {
  final String id;
  final String ownerName;
  final String address;
  final int price;
  final String imageUrl;
  final String description;

  PropertyModel({
    required this.id,
    required this.ownerName,
    required this.address,
    required this.price,
    required this.imageUrl,
    this.description = "",
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerName': ownerName,
      'address': address,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
    };
  }

  factory PropertyModel.fromMap(String id, Map<String, dynamic> data) {
    return PropertyModel(
      id: id,
      ownerName: data['ownerName'] ?? '',
      address: data['address'] ?? '',
      price: data['price'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      description: data['description'] ?? '',
    );
  }
}
