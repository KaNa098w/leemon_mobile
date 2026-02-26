enum PaymentKind {
  cash,
  card,
  credit,
}

extension PaymentKindX on PaymentKind {
  String get title => switch (this) {
        PaymentKind.cash => 'Наличные',
        PaymentKind.card => 'Безнал',
        PaymentKind.credit => 'В долг',
      };

  /// Если нужно отправлять на бэк строкой
  String get apiValue => switch (this) {
        PaymentKind.cash => 'cash',
        PaymentKind.card => 'card',
        PaymentKind.credit => 'credit',
      };
}
