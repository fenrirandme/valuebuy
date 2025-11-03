import 'package:flutter/material.dart';
import 'package:valuebuyin/services/payment_service.dart';
import '../order_status_page.dart';

class CreditCardPage extends StatefulWidget {
  final double amount;
  const CreditCardPage({Key? key, required this.amount, required paymentSessionId, required String orderId, required String fullName, required String phoneNumber, required String address}) : super(key: key);

  @override
  _CreditCardPageState createState() => _CreditCardPageState();
}

class _CreditCardPageState extends State<CreditCardPage> {
  final _formKey = GlobalKey<FormState>();
  String name = '', card = '', expiry = '', cvv = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(title: const Text('Credit Card Payment')),
      body: Padding(
        padding: EdgeInsets.all(w * 0.04),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Cardholder Name'),
                onChanged: (v) => name = v,
                validator: (v) => v!.isEmpty ? 'Enter name' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Card Number'),
                keyboardType: TextInputType.number,
                maxLength: 16,
                onChanged: (v) => card = v,
                validator: (v) => v!.length != 16 ? '16 digits required' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Expiry (MM/YY)'),
                maxLength: 5,
                onChanged: (v) => expiry = v,
                validator: (v) => !RegExp(r'^\d{2}/\d{2}$').hasMatch(v!) ? 'Invalid expiry' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'CVV'),
                maxLength: 3,
                obscureText: true,
                onChanged: (v) => cvv = v,
                validator: (v) => v!.length != 3 ? '3 digits required' : null,
              ),
              SizedBox(height: h * 0.04),
              ElevatedButton(
                child: loading
                  ? const CircularProgressIndicator()
                  : Text('Pay Rs.${widget.amount.toStringAsFixed(2)}'),
                onPressed: loading
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      setState(() => loading = true);
                      bool success = await PaymentService().payWithCard(
                        name: name,
                        card: card,
                        expiry: expiry,
                        cvv: cvv,
                        amount: widget.amount,
                        type: "CREDIT",
                      );
                      setState(() => loading = false);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderStatusPage(isSuccess: success),
                        ),
                      );
                    },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
