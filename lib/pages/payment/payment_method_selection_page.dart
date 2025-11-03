import 'package:flutter/material.dart';
import 'debit_card_page.dart';
import 'credit_card_page.dart';
import 'upi_page.dart';

class PaymentMethodSelectionPage extends StatelessWidget {
  final double amount;
  const PaymentMethodSelectionPage({Key? key, required this.amount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(title: const Text("Select Payment Method")),
      body: Padding(
        padding: EdgeInsets.all(w * 0.04),
        child: ListView(
          children: [
            ListTile(
              leading: Icon(Icons.credit_card, size: w * 0.08),
              title: const Text("Debit Card"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DebitCardPage(
                    amount: amount,
                    paymentSessionId: null,
                    orderId: '',
                    fullName: '',
                    phoneNumber: '',
                    address: '',
                  ),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.credit_score, size: w * 0.08),
              title: const Text("Credit Card"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreditCardPage(
                    amount: amount,
                    paymentSessionId: null,
                    orderId: '',
                    fullName: '',
                    phoneNumber: '',
                    address: '',
                  ),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.account_balance_wallet, size: w * 0.08),
              title: const Text("UPI"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpiPage(
                    amount: amount,
                    orderId: '',
                    paymentSessionId: null,
                    fullName: '',
                    phoneNumber: '',
                    address: '',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
