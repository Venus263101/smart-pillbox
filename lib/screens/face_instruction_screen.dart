import 'package:flutter/material.dart';
import '../models/user_model.dart';

class FaceInstructionScreen extends StatelessWidget {

  final User user;

  FaceInstructionScreen({required this.user});

  @override
  Widget build(BuildContext context) {

    String instruction = user.assistanceType == "Independent"
        ? "Add your face"
        : "Add caretaker face";

    return Scaffold(
      appBar: AppBar(title: Text("Face Registration")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            Text(instruction, style: TextStyle(fontSize: 18)),

            SizedBox(height: 20),

            Text("• Look straight at camera\n• Ensure good lighting\n• Keep face centered"),

            SizedBox(height: 40),

            ElevatedButton(
              onPressed: () async {

                // simulate face capture delay
                await Future.delayed(Duration(seconds: 2));

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Face Registered Successfully")),
                );

                Navigator.pop(context, true);
              },
              child: Text("Capture Face"),
            )
          ],
        ),
      ),
    );
  }
}