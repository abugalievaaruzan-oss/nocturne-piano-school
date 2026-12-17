import 'product.dart';

/// Позиция в "Моей записи": курс + количество оплачиваемых месяцев.
class CartItem {
  const CartItem({required this.product, this.months = 1});

  final Product product;
  final int months;

  static const int maxMonths = 12;

  double get total => product.price * months;

  CartItem copyWith({int? months}) =>
      CartItem(product: product, months: months ?? this.months);

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      months: (json['months'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'product': product.toJson(),
        'months': months,
      };
}
