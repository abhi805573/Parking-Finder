import 'package:flutter/material.dart';
import 'package:parkme/constant.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BookingSuccessful extends StatefulWidget {
  final Map<String, dynamic> data;

  const BookingSuccessful(
      {Key? key, required this.data})
      : super(key: key);

  @override
  State<BookingSuccessful> createState() =>
      _BookingSuccessfulState();
}

class _BookingSuccessfulState
    extends State<BookingSuccessful> {

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: kprimaryBgColor,

      body: Column(
        children: [

          const SizedBox(height: 20),

          const Text(
            'Your parking is reserved!',
            style: TextStyle(fontSize: 24),
          ),

          QrImageView(
            data: widget.data['ticketID'],
            size: 150,
          ),

          Text('Ticket ID: ${widget.data['ticketID']}'),

          SuccessTokens(
            label: 'Location',
            value: widget.data['centre'],
          ),

          SuccessTokens(
            label: 'Vehicle',
            value: widget.data['vehicleNumber'],
          ),
        ],
      ),
    );
  }
}

class SuccessTokens extends StatelessWidget {

  final String label, value;

  const SuccessTokens(
      {Key? key,
      required this.label,
      required this.value})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Text(value),
      ],
    );
  }
}
