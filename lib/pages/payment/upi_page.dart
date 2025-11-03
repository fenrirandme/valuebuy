import 'package:flutter/material.dart';
import 'package:valuebuyin/services/payment_service.dart';
import '../order_status_page.dart';

class UpiPage extends StatefulWidget {
  final double amount;
  const UpiPage({Key? key, required this.amount, required String orderId, required paymentSessionId, required String fullName, required String phoneNumber, required String address}) : super(key: key);

  @override
  _UpiPageState createState() => _UpiPageState();
}

class _UpiPageState extends State<UpiPage> {
  final _formKey = GlobalKey<FormState>();
  String upiId = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(title: const Text('UPI Payment')),
      body: Padding(
        padding: EdgeInsets.all(w * 0.04),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'UPI ID'),
                onChanged: (v) => upiId = v,
                validator: (v) => !RegExp(r'^[\w.-]+@[\w]+$').hasMatch(v!) ? 'Invalid UPI ID' : null,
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
                      bool success = await PaymentService().payWithUpi(upiId, widget.amount);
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
