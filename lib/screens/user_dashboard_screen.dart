import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';
import '../models/prescription_model.dart';
import 'add_prescription_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  final User user;

  UserDashboardScreen({required this.user});

  @override
  _UserDashboardScreenState createState() =>
      _UserDashboardScreenState();
}

class _UserDashboardScreenState
    extends State<UserDashboardScreen> {
  List<Prescription> prescriptions = [];
  var prescriptionBox = Hive.box('prescriptions');

  @override
  void initState() {
    super.initState();
    loadPrescriptions();
  }

  void loadPrescriptions() {
    var allData = prescriptionBox.values;

    prescriptions = allData
        .where((p) => p['user'] == widget.user.name)
        .map((p) =>
        Prescription.fromMap(Map<String, dynamic>.from(p)))
        .toList();

    setState(() {});
  }

  void addPrescription(Prescription p) {
    prescriptionBox.add({
      'user': widget.user.name,
      ...p.toMap(),
    });

    loadPrescriptions();
  }

  void deletePrescription(int index) {
    var allKeys = prescriptionBox.keys.toList();

    int count = -1;
    for (int i = 0; i < prescriptionBox.length; i++) {
      var data = prescriptionBox.get(allKeys[i]);

      if (data['user'] == widget.user.name) {
        count++;
        if (count == index) {
          prescriptionBox.delete(allKeys[i]);
          break;
        }
      }
    }

    loadPrescriptions();
  }

  void editPrescription(int index) async {
    Prescription oldPrescription = prescriptions[index];

    final updatedPrescription = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPrescriptionScreen(
          existingPrescriptions: prescriptions,
          editPrescription: oldPrescription,
        ),
      ),
    );

    if (updatedPrescription != null) {
      int pillCount = prescriptions
          .where((p) => p.type == "Pill")
          .length;

      if (updatedPrescription.type == "Pill" &&
          pillCount >= 3 &&
          oldPrescription.type != "Pill") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
              Text("Maximum 3 pill prescriptions allowed")),
        );
        return;
      }

      deletePrescription(index);
      addPrescription(updatedPrescription);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user.name),
      ),
      body: Column(
        children: [

          SizedBox(height: 10),

          Text("Assistance: ${widget.user.assistanceType}"),
          Text("Usage: ${widget.user.usageArea}"),

          SizedBox(height: 20),

          Expanded(
            child: prescriptions.isEmpty
                ? Center(child: Text("No prescriptions added"))
                : ListView.builder(
              itemCount: prescriptions.length,
              itemBuilder: (context, index) {

                var p = prescriptions[index];

                String quantityText = "";

                if (p.type == "Syrup") {
                  quantityText = " | ${p.quantity} ml";
                } else if (p.type == "Eye Drops") {
                  quantityText =
                  " | Right:${p.rightEyeDrops} Left:${p.leftEyeDrops}";
                }

                return ListTile(
                  title: Text(p.medicineName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${p.type} | ${p.dosagePerDay} times/day | ${p.timings.join(", ")}$quantityText",
                  ),
                  trailing: PopupMenuButton(
                    onSelected: (value) {
                      if (value == "delete") {
                        deletePrescription(index);
                      } else if (value == "edit") {
                        editPrescription(index);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                          value: "edit",
                          child: Text("Edit")),
                      PopupMenuItem(
                          value: "delete",
                          child: Text("Delete")),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {

          final newPrescription = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddPrescriptionScreen(
                existingPrescriptions: prescriptions,
              ),
            ),
          );

          if (newPrescription != null) {
            int pillCount = prescriptions
                .where((p) => p.type == "Pill")
                .length;

            if (newPrescription.type == "Pill" &&
                pillCount >= 3) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        "Maximum 3 pill prescriptions allowed")),
              );
              return;
            }

            addPrescription(newPrescription);
          }
        },
      ),
    );
  }
}