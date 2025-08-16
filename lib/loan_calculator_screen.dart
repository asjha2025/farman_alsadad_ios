import 'package:flutter/material.dart';

class LoanCalculatorScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إدارة الموظفين'),
        centerTitle: true,
        backgroundColor: Color(0xFF6FD4A5),
      ),
      body: Center(
        child: Text(
          'شاشة إدارة الموظفين',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}


