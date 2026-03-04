class FoodItem {
  const FoodItem({
    required this.name,
    required this.calories,
    required this.keywords,
    this.barcode,
    this.isPackaged = false,
  });

  final String name;
  final double calories;
  final List<String> keywords;
  final String? barcode;
  final bool isPackaged;

  factory FoodItem.fromJson(Map<String, dynamic> json,
      {bool isPackaged = false}) {
    return FoodItem(
      name: json['name'] as String,
      calories: (json['calories'] as num).toDouble(),
      keywords: ((json['keywords'] as List<dynamic>? ?? const <dynamic>[])
              .map((dynamic e) => e.toString().toLowerCase())
              .toList()) +
          <String>[(json['name'] as String).toLowerCase()],
      barcode: json['barcode'] as String?,
      isPackaged: isPackaged,
    );
  }
}
