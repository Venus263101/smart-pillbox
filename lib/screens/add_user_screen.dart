import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'face_instruction_screen.dart';

class AddUserScreen extends StatefulWidget {
  @override
  _AddUserScreenState createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {

  String name = "";
  String assistance = "Independent";
  String usage = "Home";

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void proceedToFaceRegistration() async {

    if (name.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter user name")),
      );
      return;
    }

    User user = User(
      name: name,
      assistanceType: assistance,
      usageArea: usage,
    );

    // 👉 Navigate to face instruction screen FIRST
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FaceInstructionScreen(
          user: user,
        ),
      ),
    );

    // 👉 Only save if face registration successful
    if (result != null && result == true) {
      Navigator.pop(context, user);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add User")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            sectionTitle("User Name"),
            TextField(
              decoration: InputDecoration(
                hintText: "Enter name",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => name = val,
            ),

            sectionTitle("Assistance Type"),
            DropdownButtonFormField<String>(
              value: assistance,
              items: ["Independent", "Caretaker Assistance"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => assistance = val!),
            ),

            sectionTitle("Usage Area"),
            DropdownButtonFormField<String>(
              value: usage,
              items: ["Home", "Hospital"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => usage = val!),
            ),

            SizedBox(height: 30),

            Center(
              child: ElevatedButton(
                onPressed: proceedToFaceRegistration,
                child: Text("Proceed to Face Registration"),
              ),
            )
          ],
        ),
      ),
    );
  }
}