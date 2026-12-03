import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final String defaultCode;
  final double listPrice;
  final double qtyAvailable;
  final String category;
  final String? imageBase64;

  const Product({
    required this.id,
    required this.name,
    required this.defaultCode,
    required this.listPrice,
    required this.qtyAvailable,
    required this.category,
    this.imageBase64,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      defaultCode: json['default_code'] as String? ?? '',
      listPrice: (json['list_price'] as num).toDouble(),
      qtyAvailable: (json['qty_available'] as num).toDouble(),
      category: json['category'] as String,
      imageBase64: json['image_base64'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'default_code': defaultCode,
      'list_price': listPrice,
      'qty_available': qtyAvailable,
      'category': category,
      'image_base64': imageBase64,
    };
  }

  @override
  List<Object?> get props => [id, name, defaultCode, listPrice, qtyAvailable, category, imageBase64];
}
