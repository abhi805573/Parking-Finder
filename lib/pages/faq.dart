import 'package:flutter/material.dart';
import 'package:parkme/constant.dart';
import 'package:parkme/models/questions.dart';

class FAQPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kprimaryColor,
        title: const Text('FAQs'),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: DataSource.questionAnswers.length,
        itemBuilder: (context, index) {
          return ExpansionTile(
            title: Text(
              DataSource.questionAnswers[index]['question']!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(DataSource.questionAnswers[index]['answer']!),
              )
            ],
          );
        },
      ),
    );
  }
}
