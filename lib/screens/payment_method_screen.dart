import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/payment_model.dart';
import 'payment_summary_screen.dart';
import 'credit_card_payment_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({Key? key}) : super(key: key);

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  PaymentMethod? selectedPaymentMethod = PaymentMethod.bankTransfer;
  BankOption? selectedBank = BankOption.bca;
  EWalletOption? selectedEWallet;

  // Controller untuk E-wallet
  final TextEditingController phoneNumberController = TextEditingController();

  // Data booking (statis sesuai gambar)
  final PaymentData paymentData = PaymentData(
    bookingId: '996392464',
    tourName: '2 Days Trip with Bali Enjoy Tour',
    tourPrice: 453000,
    insurance: 286000,
    serviceFee: 'FREE',
    total: 741500,
    totalDeposit: 150000,
    paymentMethodFee: 2500,
  );

  @override
  void dispose() {
    phoneNumberController.dispose();
    super.dispose();
  }

  void _handleContinuePayment() async {
    // Validasi berdasarkan payment method
    if (selectedPaymentMethod == PaymentMethod.bankTransfer) {
      if (selectedBank == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a bank')),
        );
        return;
      }
    } else if (selectedPaymentMethod == PaymentMethod.eWallet) {
      if (selectedEWallet == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an e-wallet')),
        );
        return;
      }
      if (phoneNumberController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your phone number')),
        );
        return;
      }
    }

    // Buat object dengan data yang dipilih
    final selectedPaymentInfo = SelectedPaymentInfo(
      paymentMethod: selectedPaymentMethod!,
      selectedBank: selectedBank,
      selectedEWallet: selectedEWallet,
      phoneNumber: phoneNumberController.text,
    );

    // Jika Credit/Debit Card, navigate ke halaman CC baru
    if (selectedPaymentMethod == PaymentMethod.creditDebitCard) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CreditCardPaymentScreen(
            paymentData: paymentData,
            selectedPaymentInfo: selectedPaymentInfo,
          ),
        ),
      );
      return;
    }

    // Jika E-Wallet, tampilkan loading & waiting approval
    if (selectedPaymentMethod == PaymentMethod.eWallet) {
      // Tampilkan dialog loading dengan waiting for approval
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return WillPopScope(
            onWillPop: () async => false,
            child: Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      color: Color(0xFF2196F3),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Waiting for Approval',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sending payment request to ${_getEWalletName()}...',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

      // Simulasi delay (tunggu 3 detik)
      await Future.delayed(const Duration(seconds: 3));

      // Tutup dialog loading
      if (mounted) {
        Navigator.of(context).pop();

        // Navigate ke Payment Summary Screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentSummaryScreen(
              paymentData: paymentData,
              selectedPaymentInfo: selectedPaymentInfo,
            ),
          ),
        );
      }
      return;
    }

    // Untuk Bank Transfer dan QRIS, langsung ke Payment Summary
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentSummaryScreen(
          paymentData: paymentData,
          selectedPaymentInfo: selectedPaymentInfo,
        ),
      ),
    );
  }

  // Helper method untuk mendapatkan nama e-wallet
  String _getEWalletName() {
    switch (selectedEWallet) {
      case EWalletOption.ovo:
        return 'OVO';
      case EWalletOption.dana:
        return 'Dana';
      case EWalletOption.shopeePay:
        return 'ShopeePay';
      case EWalletOption.gopay:
        return 'GoPay';
      default:
        return 'E-Wallet';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 32),

            // Payment Method Options
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 16),

            _buildPaymentMethodOption(
              'Bank Transfer',
              PaymentMethod.bankTransfer,
            ),
            const SizedBox(height: 12),

            _buildPaymentMethodOption(
              'Credit/Debit Card',
              PaymentMethod.creditDebitCard,
            ),
            const SizedBox(height: 12),

            _buildPaymentMethodOption(
              'E-Wallet',
              PaymentMethod.eWallet,
            ),
            const SizedBox(height: 12),

            _buildPaymentMethodOption(
              'QRIS',
              PaymentMethod.qris,
            ),

            const SizedBox(height: 32),

            // Dynamic Content Based on Selection
            if (selectedPaymentMethod == PaymentMethod.bankTransfer)
              _buildBankSelection(),

            if (selectedPaymentMethod == PaymentMethod.eWallet)
              _buildEWalletSelection(),

            const SizedBox(height: 32),

            // Booking ID
            const Text(
              'Booking ID',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              paymentData.bookingId,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF2196F3),
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 24),

            // Subtotal Section
            _buildSubtotalSection(),

            const SizedBox(height: 32),

            // Continue Payment Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _handleContinuePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.lock_outline, size: 18, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Continue to Secure Payment',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Info Text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(
                    Icons.info_outline,
                    color: Color(0xFF2196F3),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This deposit is non-refundable because we immediately reserve spots and attractions as you behalf',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1976D2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(String title, PaymentMethod method) {
    return InkWell(
      onTap: () {
        setState(() {
          selectedPaymentMethod = method;
          if (method != PaymentMethod.bankTransfer) {
            selectedBank = null;
          }
          if (method != PaymentMethod.eWallet) {
            selectedEWallet = null;
          }
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selectedPaymentMethod == method
              ? const Color(0xFFE3F2FD)
              : Colors.white,
          border: Border.all(
            color: selectedPaymentMethod == method
                ? const Color(0xFF2196F3)
                : const Color(0xFFE0E0E0),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Radio<PaymentMethod>(
              value: method,
              groupValue: selectedPaymentMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  selectedPaymentMethod = value;
                  if (method != PaymentMethod.bankTransfer) {
                    selectedBank = null;
                  }
                  if (method != PaymentMethod.eWallet) {
                    selectedEWallet = null;
                  }
                });
              },
              activeColor: const Color(0xFF2196F3),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: selectedPaymentMethod == method
                    ? const Color(0xFF2196F3)
                    : const Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Bank',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 16),

        _buildBankOption('BCA', BankOption.bca, const Color(0xFF0066CC)),
        const SizedBox(height: 12),

        _buildBankOption('BNI', BankOption.bni, const Color(0xFFFF6600)),
        const SizedBox(height: 12),

        _buildBankOption('Mandiri', BankOption.mandiri, const Color(0xFF003D79)),
        const SizedBox(height: 12),

        _buildBankOption('Permata Bank', BankOption.permata, const Color(0xFF00A859)),
      ],
    );
  }

  Widget _buildBankOption(String bankName, BankOption option, Color brandColor) {
    // Mapping nama file asset
    String assetPath = '';
    switch (option) {
      case BankOption.bca:
        assetPath = 'assets/banks/bca.png';
        break;
      case BankOption.bni:
        assetPath = 'assets/banks/bni.png';
        break;
      case BankOption.mandiri:
        assetPath = 'assets/banks/mandiri.png';
        break;
      case BankOption.permata:
        assetPath = 'assets/banks/permatabank.png';
        break;
    }

    return InkWell(
      onTap: () {
        setState(() {
          selectedBank = option;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selectedBank == option
              ? const Color(0xFFE3F2FD)
              : Colors.white,
          border: Border.all(
            color: selectedBank == option
                ? const Color(0xFF2196F3)
                : const Color(0xFFE0E0E0),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Radio<BankOption>(
              value: option,
              groupValue: selectedBank,
              onChanged: (BankOption? value) {
                setState(() {
                  selectedBank = value;
                });
              },
              activeColor: const Color(0xFF2196F3),
            ),
            const SizedBox(width: 12),

            // Tampilkan logo bank
            Image.asset(
              assetPath,
              height: 24,
              width: 60,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback jika gambar tidak ditemukan
                return Text(
                  bankName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: brandColor,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEWalletSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select E-Wallet',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 16),

        _buildEWalletOption('OVO', EWalletOption.ovo),
        const SizedBox(height: 12),

        _buildEWalletOption('Dana', EWalletOption.dana),
        const SizedBox(height: 12),

        _buildEWalletOption('ShopeePay', EWalletOption.shopeePay),
        const SizedBox(height: 12),

        _buildEWalletOption('GoPay', EWalletOption.gopay),

        // Input Nomor HP untuk E-wallet
        if (selectedEWallet != null) ...[
          const SizedBox(height: 24),
          const Text(
            'Phone Number',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phoneNumberController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(13),
            ],
            decoration: InputDecoration(
              hintText: '08123456789',
              prefixText: '+62 ',
              prefixStyle: const TextStyle(
                color: Color(0xFF333333),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2),
              ),
              prefixIcon: const Icon(Icons.phone_android),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter your registered phone number',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF999999),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEWalletOption(String walletName, EWalletOption option) {
    // Mapping nama file asset untuk e-wallet
    String assetPath = '';
    Color brandColor = const Color(0xFF333333);

    switch (option) {
      case EWalletOption.ovo:
        assetPath = 'assets/ewallets/ovo.png';
        brandColor = const Color(0xFF4C3494);
        break;
      case EWalletOption.dana:
        assetPath = 'assets/ewallets/dana.png';
        brandColor = const Color(0xFF118EEA);
        break;
      case EWalletOption.shopeePay:
        assetPath = 'assets/ewallets/shopeepay.png';
        brandColor = const Color(0xFFEE4D2D);
        break;
      case EWalletOption.gopay:
        assetPath = 'assets/ewallets/gopay.png';
        brandColor = const Color(0xFF00AED6);
        break;
    }

    return InkWell(
      onTap: () {
        setState(() {
          selectedEWallet = option;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selectedEWallet == option
              ? const Color(0xFFE3F2FD)
              : Colors.white,
          border: Border.all(
            color: selectedEWallet == option
                ? const Color(0xFF2196F3)
                : const Color(0xFFE0E0E0),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Radio<EWalletOption>(
              value: option,
              groupValue: selectedEWallet,
              onChanged: (EWalletOption? value) {
                setState(() {
                  selectedEWallet = value;
                });
              },
              activeColor: const Color(0xFF2196F3),
            ),
            const SizedBox(width: 12),

            // Tampilkan logo e-wallet
            Image.asset(
              assetPath,
              height: 24,
              width: 60,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback jika gambar tidak ditemukan
                return Text(
                  walletName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: brandColor,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtotalSection() {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'IDR ',
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Subtotal',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 16),

        _buildPriceRow(paymentData.tourName, formatter.format(paymentData.tourPrice)),
        const SizedBox(height: 12),

        _buildPriceRow('Insurance A (x2)', formatter.format(paymentData.insurance)),
        const SizedBox(height: 12),

        _buildPriceRow('Service Fee', paymentData.serviceFee),

        const Divider(height: 32, color: Color(0xFFE0E0E0)),

        _buildPriceRow(
          'Total Estimation',
          formatter.format(paymentData.total),
          isBold: true,
        ),
        const SizedBox(height: 12),

        _buildPriceRow(
          'Total Deposit',
          'Rp ${NumberFormat('#,###', 'id_ID').format(paymentData.totalDeposit)}',
          isBold: true,
          isLarge: true,
          color: const Color(0xFF2196F3),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {
    bool isBold = false,
    bool isLarge = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isLarge ? 16 : 14,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
              color: color ?? const Color(0xFF666666),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: TextStyle(
            fontSize: isLarge ? 18 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: color ?? const Color(0xFF333333),
          ),
        ),
      ],
    );
  }
}
