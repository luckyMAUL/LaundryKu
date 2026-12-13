enum PaymentMethod { qris, virtualAccount, eWallet, cash }

extension PaymentMethodX on PaymentMethod {
  String get label {
    return switch (this) {
      PaymentMethod.qris => 'QRIS',
      PaymentMethod.virtualAccount => 'Virtual Account',
      PaymentMethod.eWallet => 'E-Wallet',
      PaymentMethod.cash => 'Tunai di Outlet Laundry',
    };
  }

  String get description {
    return switch (this) {
      PaymentMethod.qris => 'BCA, Mandiri, GoPay, OVO, ShopeePay',
      PaymentMethod.virtualAccount => 'BCA, Mandiri, BNI',
      PaymentMethod.eWallet => 'GoPay, OVO, DANA',
      PaymentMethod.cash => 'Bayar langsung di kasir outlet terdekat',
    };
  }

  bool get isDigital => this != PaymentMethod.cash;
}
