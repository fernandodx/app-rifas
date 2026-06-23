import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                title: Text("Test"),
                trailing: ElevatedButton(onPressed: null, child: Text("Test")),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
