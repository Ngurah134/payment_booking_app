import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../models/payment_model.dart';

class PaymentSummaryScreen extends StatefulWidget {
  final PaymentData paymentData;
  final SelectedPaymentInfo selectedPaymentInfo;

  const PaymentSummaryScreen({
    Key? key,
    required this.paymentData,
    required this.selectedPaymentInfo,
  }) : super(key: key);

  @override
  State<PaymentSummaryScreen> createState() => _PaymentSummaryScreenState();
}

class _PaymentSummaryScreenState extends State<PaymentSummaryScreen> {
  // Countdown Timer
  Timer? countdownTimer;
  Duration remainingTime = const Duration(hours: 47, minutes: 9, seconds: 7);
  bool isTimerActive = true;

  @override
  void initState() {
    super.initState();
    // Hanya start countdown jika BUKAN credit card
    if (widget.selectedPaymentInfo.paymentMethod != PaymentMethod.creditDebitCard) {
      startCountdown();
    }
  }

  void startCountdown() {
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime.inSeconds > 0) {
        setState(() {
          remainingTime = Duration(seconds: remainingTime.inSeconds - 1);
        });
      } else {
        timer.cancel();
        setState(() {
          isTimerActive = false;
        });
        showBookingCancelledDialog();
      }
    });
  }

  void showBookingCancelledDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text('Booking Cancelled'),
        content: const Text('Your booking has been automatically cancelled due to payment time limit exceeded.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cek apakah payment method adalah Credit/Debit (yang sudah sukses)
    bool isPaymentApproved = widget.selectedPaymentInfo.paymentMethod == PaymentMethod.creditDebitCard;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          isPaymentApproved ? 'Payment Confirmed' : 'Payment',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tampilkan header hanya jika BUKAN credit/debit card
            if (!isPaymentApproved) ...[
              const Text(
                'Select Payment Method',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),

              // Info Box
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
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Payment instructions also have been sent to each email. Once your payment is confirmed, we will send your trip e-ticket to your email address.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF1976D2),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Pay before text
              const Text(
                'Pay before 25 March 2025 16:12 PM',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),

              const Text(
                'Booking will be automatically cancelled after time limit',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFFEF5350),
                ),
              ),
              const SizedBox(height: 14),

              // Countdown Timer
              _buildCountdownTimer(),

              const SizedBox(height: 24),

              const Text(
                'Payment Summary',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Virtual Account, QR Code, Payment Success, or E-Wallet Instructions
            if (widget.selectedPaymentInfo.paymentMethod == PaymentMethod.qris)
              _buildQRCodeSection()
            else if (widget.selectedPaymentInfo.paymentMethod == PaymentMethod.creditDebitCard)
              _buildPaymentSuccessSection()
            else if (widget.selectedPaymentInfo.paymentMethod == PaymentMethod.eWallet)
                _buildEWalletInstructionSection()
              else
                _buildVirtualAccountSection(),

            // TAMBAHAN: Booking ID + Subtotal + Button (untuk non-credit card)
            if (!isPaymentApproved) ...[
              const SizedBox(height: 24),

              // Booking ID
              const Text(
                'Booking ID',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.paymentData.bookingId,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF2196F3),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 24),

              // Subtotal Section
              const Text(
                'Subtotal',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 12),

              _buildSubtotalSection(),

              const SizedBox(height: 24),

              // Booking Online Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    // Handle booking confirmation
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Booking confirmed! Please complete the payment.'),
                        backgroundColor: Color(0xFF4CAF50),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'See Booking Status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Terms & Conditions
              Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF666666),
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(text: 'By clicking "Booking Online" you agree to\nOn Journey\'s '),
                      TextSpan(
                        text: 'Terms & Conditions',
                        style: TextStyle(
                          color: Color(0xFF2196F3),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(text: ' & '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(
                          color: Color(0xFF2196F3),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCountdownTimer() {
    int hours = remainingTime.inHours;
    int minutes = remainingTime.inMinutes.remainder(60);
    int seconds = remainingTime.inSeconds.remainder(60);

    return Row(
      children: [
        Expanded(child: _buildTimerBox(hours.toString().padLeft(2, '0'), 'hours')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            ':',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black.withOpacity(0.3),
            ),
          ),
        ),
        Expanded(child: _buildTimerBox(minutes.toString().padLeft(2, '0'), 'minutes')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            ':',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black.withOpacity(0.3),
            ),
          ),
        ),
        Expanded(child: _buildTimerBox(seconds.toString().padLeft(2, '0'), 'seconds')),
      ],
    );
  }

  Widget _buildTimerBox(String value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE0B2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
                height: 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF999999),
          ),
        ),
      ],
    );
  }

  Widget _buildSubtotalSection() {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Column(
      children: [
        _buildSubtotalRow(
          widget.paymentData.tourName,
          formatter.format(widget.paymentData.tourPrice),
        ),
        const SizedBox(height: 10),

        _buildSubtotalRow(
          'Insurance A (x2)',
          formatter.format(widget.paymentData.insurance),
        ),
        const SizedBox(height: 10),

        _buildSubtotalRow(
          'Service Fee',
          widget.paymentData.serviceFee,
        ),
        const SizedBox(height: 10),

        _buildSubtotalRow(
          'Payment Method Fee',
          formatter.format(widget.paymentData.paymentMethodFee),
        ),

        const Divider(height: 24, color: Color(0xFFE0E0E0)),

        _buildSubtotalRow(
          'Total',
          formatter.format(widget.paymentData.total),
          isBold: true,
        ),
        const SizedBox(height: 10),

        _buildSubtotalRow(
          'Total Deposit',
          formatter.format(widget.paymentData.totalDeposit),
          isBold: true,
          isHighlight: true,
        ),
      ],
    );
  }

  Widget _buildSubtotalRow(String label, String value, {bool isBold = false, bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
              color: isHighlight ? const Color(0xFF2196F3) : const Color(0xFF666666),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isHighlight ? const Color(0xFF2196F3) : const Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSuccessSection() {
    String lastFourDigits = '****';
    if (widget.selectedPaymentInfo.cardNumber != null &&
        widget.selectedPaymentInfo.cardNumber!.length >= 4) {
      String cleanNumber = widget.selectedPaymentInfo.cardNumber!.replaceAll(' ', '');
      lastFourDigits = cleanNumber.substring(cleanNumber.length - 4);
    }

    String transactionId = 'TRX${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x1A4CAF50),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Color(0xFF4CAF50),
              size: 64,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Payment Approved',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4CAF50),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Your payment has been successfully processed',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF666666),
            ),
          ),

          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildDetailRow('Payment Method', 'Credit/Debit Card'),
                const Divider(height: 24),
                _buildDetailRow('Card Number', '**** **** **** $lastFourDigits'),
                const Divider(height: 24),
                _buildDetailRow('Cardholder', widget.selectedPaymentInfo.cardName ?? '-'),
                const Divider(height: 24),
                _buildDetailRow('Amount', 'Rp ${NumberFormat('#,###', 'id_ID').format(widget.paymentData.totalDeposit + widget.paymentData.paymentMethodFee)}'),
                const Divider(height: 24),
                _buildDetailRow('Transaction ID', transactionId),
                const Divider(height: 24),
                _buildDetailRow('Status', 'Success', valueColor: const Color(0xFF4CAF50)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.info_outline,
                  color: Color(0xFF2196F3),
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'A confirmation email has been sent to your registered email address',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // TAMBAHAN: See Booking Status Button
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                // Navigate ke Booking Status Screen atau Homepage
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Navigating to Booking Status...'),
                    backgroundColor: Color(0xFF2196F3),
                    duration: Duration(seconds: 2),
                  ),
                );
                // TODO: Implement navigation ke booking status screen
                // Navigator.pushReplacement(
                //   context,
                //   MaterialPageRoute(builder: (context) => BookingStatusScreen()),
                // );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24), // Rounded button
                ),
                elevation: 2,
              ),
              child: const Text(
                'See Booking Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEWalletInstructionSection() {
    String ewalletName = 'E-Wallet';
    String assetPath = '';
    Color brandColor = const Color(0xFF333333);

    if (widget.selectedPaymentInfo.selectedEWallet != null) {
      switch (widget.selectedPaymentInfo.selectedEWallet!) {
        case EWalletOption.ovo:
          ewalletName = 'OVO';
          assetPath = 'assets/ewallets/ovo.png';
          brandColor = const Color(0xFF4C3494);
          break;
        case EWalletOption.dana:
          ewalletName = 'Dana';
          assetPath = 'assets/ewallets/dana.png';
          brandColor = const Color(0xFF118EEA);
          break;
        case EWalletOption.shopeePay:
          ewalletName = 'ShopeePay';
          assetPath = 'assets/ewallets/shopeepay.png';
          brandColor = const Color(0xFFEE4D2D);
          break;
        case EWalletOption.gopay:
          ewalletName = 'GoPay';
          assetPath = 'assets/ewallets/gopay.png';
          brandColor = const Color(0xFF00AED6);
          break;
      }
    }

    String phoneNumber = widget.selectedPaymentInfo.phoneNumber ?? '-';
    if (phoneNumber.isNotEmpty && phoneNumber != '-') {
      phoneNumber = '+62 $phoneNumber';
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.phone_android,
              color: brandColor,
              size: 48,
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Open your $ewalletName app',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'A payment request has been sent to',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF666666),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            phoneNumber,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: brandColor,
            ),
          ),

          const SizedBox(height: 32),

          if (assetPath.isNotEmpty)
            Image.asset(
              assetPath,
              height: 60,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Text(
                  ewalletName,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: brandColor,
                  ),
                );
              },
            ),

          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Steps to complete payment:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 16),
                _buildInstructionStep('1', 'Open your $ewalletName app'),
                const SizedBox(height: 12),
                _buildInstructionStep('2', 'Check the notification'),
                const SizedBox(height: 12),
                _buildInstructionStep('3', 'Review the payment details'),
                const SizedBox(height: 12),
                _buildInstructionStep('4', 'Approve the payment'),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFFF9800),
                width: 1,
              ),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.access_time,
                  color: Color(0xFFFF9800),
                  size: 20,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Waiting for your approval...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFE65100),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildDetailRow('Amount', 'Rp ${NumberFormat('#,###', 'id_ID').format(widget.paymentData.totalDeposit + widget.paymentData.paymentMethodFee)}'),
                const Divider(height: 24),
                _buildDetailRow('Status', 'Pending Approval', valueColor: const Color(0xFFFF9800)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionStep(String number, String instruction) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFF2196F3),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            instruction,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF333333),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF666666),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? const Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildVirtualAccountSection() {
    String bankName = 'BCA';
    Color bankColor = const Color(0xFF0066CC);
    String assetPath = 'assets/banks/bca.png';

    if (widget.selectedPaymentInfo.selectedBank != null) {
      switch (widget.selectedPaymentInfo.selectedBank!) {
        case BankOption.bca:
          bankName = 'BCA';
          bankColor = const Color(0xFF0066CC);
          assetPath = 'assets/banks/bca.png';
          break;
        case BankOption.bni:
          bankName = 'BNI';
          bankColor = const Color(0xFFFF6600);
          assetPath = 'assets/banks/bni.png';
          break;
        case BankOption.mandiri:
          bankName = 'Mandiri';
          bankColor = const Color(0xFF003D79);
          assetPath = 'assets/banks/mandiri.png';
          break;
        case BankOption.permata:
          bankName = 'Permata Bank';
          bankColor = const Color(0xFF00A859);
          assetPath = 'assets/banks/permatabank.png';
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                assetPath,
                height: 32,
                width: 80,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      bankName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: bankColor,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          const Text(
            'Virtual Account Number',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '8277-9431-6412-5517',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2196F3),
                  letterSpacing: 0.5,
                ),
              ),
              TextButton(
                onPressed: () {
                  Clipboard.setData(
                    const ClipboardData(text: '8277943164125517'),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Virtual Account Number copied!'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Color(0xFF4CAF50),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  backgroundColor: const Color(0xFFE3F2FD),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Copy',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),

          const Divider(height: 32),

          const Text(
            'Transfer Amount',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rp ${NumberFormat('#,###', 'id_ID').format(widget.paymentData.totalDeposit + widget.paymentData.paymentMethodFee)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2196F3),
                ),
              ),
              TextButton(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: '${widget.paymentData.totalDeposit + widget.paymentData.paymentMethodFee}'),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Transfer Amount copied!'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Color(0xFF4CAF50),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  backgroundColor: const Color(0xFFE3F2FD),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Copy',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: const Text('Payment Instructions'),
                  content: const SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('1. Login to your mobile banking or ATM', style: TextStyle(fontSize: 13, height: 1.6)),
                        Text('2. Select Transfer menu', style: TextStyle(fontSize: 13, height: 1.6)),
                        Text('3. Select Virtual Account', style: TextStyle(fontSize: 13, height: 1.6)),
                        Text('4. Enter the Virtual Account number', style: TextStyle(fontSize: 13, height: 1.6)),
                        Text('5. Verify the payment details', style: TextStyle(fontSize: 13, height: 1.6)),
                        Text('6. Complete the transaction', style: TextStyle(fontSize: 13, height: 1.6)),
                        Text('7. Save the receipt', style: TextStyle(fontSize: 13, height: 1.6)),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Show payment instruction',
                  style: TextStyle(
                    color: Color(0xFF2196F3),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF2196F3),
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCodeSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Scan QR Code to Pay',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: QrImageView(
              data: 'QRIS_PAYMENT_DEMO_8277943164125517_${widget.paymentData.totalDeposit + widget.paymentData.paymentMethodFee}',
              version: QrVersions.auto,
              size: 200.0,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Color(0xFF333333),
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Color(0xFF333333),
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Total Amount',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 8),

          Text(
            'Rp ${NumberFormat('#,###', 'id_ID').format(widget.paymentData.totalDeposit + widget.paymentData.paymentMethodFee)}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2196F3),
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Use any e-wallet or mobile banking app that supports QRIS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF666666),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
