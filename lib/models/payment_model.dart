enum PaymentMethod {
  bankTransfer,
  creditDebitCard,
  eWallet,
  qris,
}

enum BankOption {
  bca,
  bni,
  mandiri,
  permata,
}

enum EWalletOption {
  ovo,
  dana,
  shopeePay,
  gopay,
}

class PaymentData {
  final String bookingId;
  final String tourName;
  final int tourPrice;
  final int insurance;
  final String serviceFee;
  final int total;
  final int totalDeposit;
  final int paymentMethodFee;

  PaymentData({
    required this.bookingId,
    required this.tourName,
    required this.tourPrice,
    required this.insurance,
    required this.serviceFee,
    required this.total,
    required this.totalDeposit,
    required this.paymentMethodFee,
  });
}

// Model untuk menyimpan data payment yang dipilih
class SelectedPaymentInfo {
  final PaymentMethod paymentMethod;
  final BankOption? selectedBank;
  final EWalletOption? selectedEWallet;
  final String? cardNumber;
  final String? expDate;
  final String? cvc;
  final String? cardName;
  final String? phoneNumber;

  SelectedPaymentInfo({
    required this.paymentMethod,
    this.selectedBank,
    this.selectedEWallet,
    this.cardNumber,
    this.expDate,
    this.cvc,
    this.cardName,
    this.phoneNumber,
  });
}
