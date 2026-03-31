import 'package:flutter/material.dart';
import '../models/prescription_model.dart';

class AddPrescriptionScreen extends StatefulWidget {
  final List existingPrescriptions;
  final Prescription? editPrescription;

  AddPrescriptionScreen({
    required this.existingPrescriptions,
    this.editPrescription,
  });

  @override
  _AddPrescriptionScreenState createState() =>
      _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {

  String type = "Pill";
  String medicine = "Paracetamol";
  int dosage = 1;
  int duration = 1;
  String instruction = "After food";

  List<String> timings = [];

  TextEditingController medicineController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  TextEditingController rightEyeController = TextEditingController();
  TextEditingController leftEyeController = TextEditingController();

  List<String> allMedicines = ["Paracetamol", "Vitamin D", "Dolo"];
  List<String> availableMedicines = [];

  @override
  void initState() {
    super.initState();

    if (widget.editPrescription != null) {
      var p = widget.editPrescription!;

      type = p.type;
      dosage = p.dosagePerDay;
      duration = p.duration;
      instruction = p.instruction;
      timings = List.from(p.timings);

      quantityController.text = p.quantity.toString();
      rightEyeController.text = p.rightEyeDrops.toString();
      leftEyeController.text = p.leftEyeDrops.toString();

      if (type == "Pill") {
        medicine = p.medicineName;
      } else {
        medicineController.text = p.medicineName;
      }
    }

    List used = widget.existingPrescriptions
        .where((p) => p.type == "Pill")
        .map((p) => p.medicineName)
        .toList();

    if (widget.editPrescription != null &&
        widget.editPrescription!.type == "Pill") {
      used.remove(widget.editPrescription!.medicineName);
    }

    availableMedicines =
        allMedicines.where((m) => !used.contains(m)).toList();

    if (availableMedicines.isNotEmpty && type == "Pill") {
      if (!availableMedicines.contains(medicine)) {
        medicine = availableMedicines[0];
      }
    }
  }

  Future<void> pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        timings.add(picked.format(context));
      });
    }
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editPrescription == null
            ? "Add Prescription"
            : "Edit Prescription"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              sectionTitle("Medication Type"),
              DropdownButtonFormField<String>(
                value: type,
                items: ["Pill", "Syrup", "Eye Drops"].map((e) {
                  return DropdownMenuItem(value: e, child: Text(e));
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    type = val!;
                    timings.clear();
                  });
                },
              ),

              if (type == "Pill") ...[
                sectionTitle("Select Medicine"),
                DropdownButtonFormField<String>(
                  value: medicine,
                  items: availableMedicines.map((e) {
                    return DropdownMenuItem(value: e, child: Text(e));
                  }).toList(),
                  onChanged: (val) {
                    setState(() => medicine = val!);

                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text("Placement Guide"),
                        content: Text(
                          "$medicine → Put in compartment ${allMedicines.indexOf(medicine) + 1}",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text("OK"),
                          )
                        ],
                      ),
                    );
                  },
                ),
              ],

              if (type != "Pill") ...[
                sectionTitle("Medicine Name"),
                TextField(
                  controller: medicineController,
                  decoration: InputDecoration(
                    hintText: "Enter medicine name",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],

              if (type == "Syrup") ...[
                sectionTitle("Dosage Quantity"),
                TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "ml per dose",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],

              if (type == "Eye Drops") ...[
                sectionTitle("Eye Drop Dosage"),
                TextField(
                  controller: rightEyeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Right Eye Drops",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: leftEyeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Left Eye Drops",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],

              sectionTitle("Dosage Per Day"),
              DropdownButtonFormField<int>(
                value: dosage,
                items: [1,2,3,4].map((e) {
                  return DropdownMenuItem(value: e, child: Text("$e times"));
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    dosage = val!;
                    timings.clear();
                  });
                },
              ),

              sectionTitle("Select Timings"),
              Column(
                children: timings.map((t) => Text(t)).toList(),
              ),
              ElevatedButton(
                onPressed: () {
                  if (timings.length < dosage) {
                    pickTime();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Max $dosage timings allowed")),
                    );
                  }
                },
                child: Text("Add Time"),
              ),

              sectionTitle("Duration"),
              TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Enter number of days",
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) =>
                duration = int.tryParse(val) ?? 1,
              ),

              if (type != "Eye Drops") ...[
                sectionTitle("Food Instructions"),
                DropdownButtonFormField<String>(
                  value: instruction,
                  items: ["Before food", "After food", "With food"]
                      .map((e) {
                    return DropdownMenuItem(value: e, child: Text(e));
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => instruction = val!),
                ),
              ],

              SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  onPressed: () {

                    if (timings.length != dosage) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text("Select all timings")),
                      );
                      return;
                    }

                    Prescription p = Prescription(
                      type: type,
                      medicineName: type == "Pill"
                          ? medicine
                          : medicineController.text,
                      dosagePerDay: dosage,
                      timings: timings,
                      duration: duration,
                      instruction: instruction,
                      quantity: type == "Syrup"
                          ? double.tryParse(quantityController.text) ?? 1
                          : 1,
                      rightEyeDrops: type == "Eye Drops"
                          ? int.tryParse(rightEyeController.text) ?? 0
                          : 0,
                      leftEyeDrops: type == "Eye Drops"
                          ? int.tryParse(leftEyeController.text) ?? 0
                          : 0,
                    );

                    Navigator.pop(context, p);
                  },
                  child: Text(widget.editPrescription == null
                      ? "Save Prescription"
                      : "Update Prescription"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}