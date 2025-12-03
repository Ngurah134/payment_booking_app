import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/payment_model.dart';
import 'payment_summary_screen.dart';

class CreditCardPaymentScreen extends StatefulWidget {
  final PaymentData paymentData;
  final SelectedPaymentInfo selectedPaymentInfo;

  const CreditCardPaymentScreen({
    Key? key,
    required this.paymentData,
    required this.selectedPaymentInfo,
  }) : super(key: key);

  @override
  State<CreditCardPaymentScreen> createState() => _CreditCardPaymentScreenState();
}

class _CreditCardPaymentScreenState extends State<CreditCardPaymentScreen> {
  // Language state
  String selectedLanguage = 'English';

  // Form controllers
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    cardNumberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // Translation helper
  String t(String key) {
    final translations = {
      'English': {
        'total_payment': 'Total Payment',
        'order_number': 'Order Number',
        'item': 'Item',
        'credit_card': 'CreditCard',
        'card_number': 'Credit Card Number',
        'expiry': 'Expiry MM/YY',
        'cvv': 'CVV',
        'name_on_card': 'Name On Card',
        'email': 'Your Email',
        'phone': 'Your Phone Number',
        'pay': 'Pay',
        'terms': 'By clicking "Pay" you agree to our',
        'terms_conditions': 'Terms and Conditions',
        'secure_transaction': 'THIS IS A SECURE\nTRANSACTION',
      },
      'Indonesia': {
        'total_payment': 'Total Pembayaran',
        'order_number': 'Nomor Pesanan',
        'item': 'Item',
        'credit_card': 'Kartu Kredit',
        'card_number': 'Nomor Kartu Kredit',
        'expiry': 'Kedaluwarsa MM/YY',
        'cvv': 'CVV',
        'name_on_card': 'Nama di Kartu',
        'email': 'Email Anda',
        'phone': 'Nomor Telepon Anda',
        'pay': 'Bayar',
        'terms': 'Dengan mengklik "Bayar" Anda menyetujui',
        'terms_conditions': 'Syarat dan Ketentuan',
        'secure_transaction': 'INI ADALAH TRANSAKSI\nAMAN',
      },
    };

    return translations[selectedLanguage]?[key] ?? key;
  }

  void _handlePay() async {
    // Validasi form
    if (cardNumberController.text.isEmpty) {
      _showErrorSnackbar('Please enter card number');
      return;
    }
    if (expiryController.text.isEmpty) {
      _showErrorSnackbar('Please enter expiry date');
      return;
    }
    if (cvvController.text.isEmpty) {
      _showErrorSnackbar('Please enter CVV');
      return;
    }
    if (nameController.text.isEmpty) {
      _showErrorSnackbar('Please enter name on card');
      return;
    }
    if (emailController.text.isEmpty) {
      _showErrorSnackbar('Please enter email');
      return;
    }
    if (phoneController.text.isEmpty) {
      _showErrorSnackbar('Please enter phone number');
      return;
    }

    // Show loading dialog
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
                  const Text(
                    'Processing your card payment...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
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

    // Simulasi delay
    await Future.delayed(const Duration(seconds: 3));

    // Close loading dialog
    if (mounted) {
      Navigator.of(context).pop();

      // Update payment info dengan data baru
      final updatedPaymentInfo = SelectedPaymentInfo(
        paymentMethod: PaymentMethod.creditDebitCard,
        cardNumber: cardNumberController.text,
        expDate: expiryController.text,
        cvc: cvvController.text,
        cardName: nameController.text,
        phoneNumber: phoneController.text,
      );

      // Navigate ke Payment Summary
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSummaryScreen(
            paymentData: widget.paymentData,
            selectedPaymentInfo: updatedPaymentInfo,
          ),
        ),
      );
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = widget.paymentData.totalDeposit + widget.paymentData.paymentMethodFee;
    final formattedAmount = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'IDR ',
      decimalDigits: 2,
    ).format(totalAmount);

    return Scaffold(
      backgroundColor: const Color(0xFF4A7C8C), // Warna lebih gelap sesuai gambar
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A7C8C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Payment',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Language Selector & Security Badge - DIPERBAIKI
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Language Dropdown - DIPERKECIL
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: Colors.white70, width: 1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedLanguage,
                        dropdownColor: const Color(0xFF2C5F6F),
                        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 16),
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                        isDense: true,
                        items: ['English', 'Indonesia'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 16,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: value == 'English' ? Colors.blue : Colors.red,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      value == 'English' ? '🇬🇧' : '🇮🇩',
                                      style: const TextStyle(fontSize: 8),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(value, style: const TextStyle(fontSize: 11)),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              selectedLanguage = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ),

                  // Security Badge - DIPERBESAR
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        t('secure_transaction'),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Main White Card Container
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    // Payment Gateway Logos & Total Payment - DIPERBAIKI
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Logo Payment Gateways - PINDAH KE KIRI
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Image.asset(
                                'assets/payment_gateways/visa.png',
                                height: 18,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[700],
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                    child: const Text('VISA', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold)),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              Image.asset(
                                'assets/payment_gateways/mastercard.png',
                                height: 18,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 28,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              Image.asset(
                                'assets/payment_gateways/paylabs.png',
                                height: 18,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.orange, width: 1.5),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                    child: const Text('Paylabs', style: TextStyle(fontSize: 8, color: Colors.orange, fontWeight: FontWeight.bold)),
                                  );
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Total Payment - CENTER
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  t('total_payment'),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formattedAmount,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF333333),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Order Number & Item
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${t('order_number')}:',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                    Text(
                                      widget.paymentData.bookingId,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF333333),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${t('item')}:',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                    Text(
                                      widget.paymentData.bookingId,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF333333),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),

                    // Credit Card Form
                    Container(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('credit_card'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF333333),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Credit Card Number
                          _buildTextField(
                            controller: cardNumberController,
                            label: t('card_number'),
                            icon: Icons.credit_card,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(16),
                              _CardNumberFormatter(),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Expiry & CVV
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  controller: expiryController,
                                  label: t('expiry'),
                                  icon: Icons.calendar_today,
                                  keyboardType: TextInputType.datetime,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                                    LengthLimitingTextInputFormatter(5),
                                    _ExpiryDateFormatter(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildTextField(
                                  controller: cvvController,
                                  label: t('cvv'),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(3),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Name On Card
                          _buildTextField(
                            controller: nameController,
                            label: t('name_on_card'),
                            icon: Icons.person_outline,
                            textCapitalization: TextCapitalization.characters,
                          ),

                          const SizedBox(height: 14),

                          // Email
                          _buildTextField(
                            controller: emailController,
                            label: t('email'),
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),

                          const SizedBox(height: 14),

                          // Phone Number
                          _buildTextField(
                            controller: phoneController,
                            label: t('phone'),
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(13),
                            ],
                          ),

                          const SizedBox(height: 22),

                          // Pay Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _handlePay,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4A7C8C),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                t('pay'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Terms & Conditions
                          Center(
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF666666),
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(text: '${t('terms')} '),
                                  TextSpan(
                                    text: t('terms_conditions'),
                                    style: const TextStyle(
                                      color: Color(0xFF4A7C8C),
                                      decoration: TextDecoration.underline,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 12,
          color: Color(0xFF999999),
        ),
        prefixIcon: icon != null
            ? Icon(icon, size: 18, color: Color(0xFF999999))
            : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFF437789), width: 1.5),
        ),
      ),
    );
  }
}

// Card Number Formatter
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    var text = newValue.text;

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }

    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

// Expiry Date Formatter
class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    var text = newValue.text.replaceAll('/', '');

    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    var buffer = StringBuffer();
    for (int i = 0; i < text.length && i < 4; i++) {
      if (i == 2) {
        buffer.write('/');
      }
      buffer.write(text[i]);
    }

    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}
