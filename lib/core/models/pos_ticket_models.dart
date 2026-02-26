import 'package:leemon_mobile/app/screens/home/pos_cart_models.dart';

class PosTicket {
  final String id; // удобно как string
  final int number; // 1..N (для 001)
  final List<PosCartLine> lines;

  const PosTicket({
    required this.id,
    required this.number,
    required this.lines,
  });

  String get title => 'Чек ${number.toString().padLeft(3, '0')}';

  int get itemsCount => lines.fold<int>(0, (sum, e) => sum + e.qty);

  double get total => lines.fold<double>(0, (sum, e) => sum + e.lineTotal);

  PosTicket copyWith({List<PosCartLine>? lines}) => PosTicket(
        id: id,
        number: number,
        lines: lines ?? this.lines,
      );
}
