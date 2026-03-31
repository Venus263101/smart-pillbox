import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';
import 'add_user_screen.dart';
import 'user_dashboard_screen.dart';

class UserSelectionScreen extends StatefulWidget {
  @override
  _UserSelectionScreenState createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> {

  var userBox = Hive.box('users');

  void addUser(User user) {
    userBox.add(user.toMap());
    setState(() {});
  }

  void deleteUser(int index) async {
    bool confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete User"),
        content: Text("Are you sure?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("No")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Yes")),
        ],
      ),
    );

    if (confirm) {
      userBox.deleteAt(index);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Select User")),
      body: ListView.builder(
        itemCount: userBox.length,
        itemBuilder: (context, index) {

          var data = userBox.getAt(index);
          User user = User.fromMap(Map<String, dynamic>.from(data));

          return ListTile(
            title: Text(user.name),
            subtitle: Text(user.assistanceType),

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserDashboardScreen(user: user),
                ),
              );
            },

            onLongPress: () => deleteUser(index),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final user = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddUserScreen()),
          );

          if (user != null) {
            addUser(user);
          }
        },
      ),
    );
  }
}