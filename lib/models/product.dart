/// Курс (абонемент) школы фортепиано.
///
/// В терминах ТЗ это "Product" — то, что ученик добавляет в "корзину"
/// (список записи). Все занятия проходят только очно.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.teacher,
    required this.price,
    required this.lessonsPerMonth,
    required this.durationMinutes,
    required this.format,
    required this.description,
    required this.images,
    required this.rating,
  });

  final int id;
  final String title;
  final String category;
  final String level;
  final String teacher;

  /// Стоимость в тенге за 1 месяц.
  final double price;
  final int lessonsPerMonth;
  final int durationMinutes;

  /// "Индивидуально", "Группа до 6 человек" и т.п.
  final String format;
  final String description;
  final List<String> images;
  final double rating;

  String get coverImage => images.isNotEmpty ? images.first : '';

  /// Type-safe парсинг JSON из REST API.
  /// Цена может прийти как int (45000) или double (45000.0),
  /// поэтому приводим через `num` -> `toDouble()`.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? 'Без названия',
      category: json['category'] as String? ?? 'Другое',
      level: json['level'] as String? ?? '',
      teacher: json['teacher'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      lessonsPerMonth: (json['lessonsPerMonth'] as num?)?.toInt() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      format: json['format'] as String? ?? '',
      description: json['description'] as String? ?? '',
      images: (json['images'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic e) => e.toString())
          .toList(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category,
        'level': level,
        'teacher': teacher,
        'price': price,
        'lessonsPerMonth': lessonsPerMonth,
        'durationMinutes': durationMinutes,
        'format': format,
        'description': description,
        'images': images,
        'rating': rating,
      };

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
