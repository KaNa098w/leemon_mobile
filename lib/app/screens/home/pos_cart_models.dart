class PosCartLine {
  final String id; // product id (строка)
  final String name;
  final String? barcode;
  final String unit;
  final double price; // selling_price
  final int qty;

  const PosCartLine({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.qty,
    this.barcode,
  });

  PosCartLine copyWith({int? qty}) => PosCartLine(
        id: id,
        name: name,
        unit: unit,
        price: price,
        qty: qty ?? this.qty,
        barcode: barcode,
      );

  double get lineTotal => price * qty;
}
