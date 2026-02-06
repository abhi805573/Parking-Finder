import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class RazorpayWebView extends StatefulWidget {
  final int amount;
  final Function(String paymentId) onPaymentSuccess;
  final Function() onPaymentFailure;

  const RazorpayWebView({
    super.key,
    required this.amount,
    required this.onPaymentSuccess,
    required this.onPaymentFailure,
  });

  @override
  State<RazorpayWebView> createState() => _RazorpayWebViewState();
}

class _RazorpayWebViewState extends State<RazorpayWebView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Razorpay Payment")),
      body: InAppWebView(
        initialData: InAppWebViewInitialData(
          data: """
<html>
<head>
<script src="https://checkout.razorpay.com/v1/checkout.js"></script>
</head>
<body>
<script>
var options = {
  "key": "rzp_test_SCkJtxZT2ojwXt",
  "amount": ${widget.amount * 100},
  "name": "ParkMe",
  "description": "Parking Payment",
  "handler": function (response){
    window.flutter_inappwebview.callHandler(
      'success', 
      response.razorpay_payment_id
    );
  }
};
var rzp = new Razorpay(options);
rzp.open();
</script>
</body>
</html>
""",
        ),
        onWebViewCreated: (controller) {
          controller.addJavaScriptHandler(
            handlerName: "success",
            callback: (args) {
              widget.onPaymentSuccess(args[0]);
              Navigator.pop(context);
            },
          );
        },
        onLoadError: (controller, url, code, message) {
          widget.onPaymentFailure();
          Navigator.pop(context);
        },
      ),
    );
  }
}
