class Prescription {
  String type;
  String medicineName;
  int dosagePerDay;
  List<String> timings;
  int duration;
  String instruction;

  double quantity; // for syrup
  int rightEyeDrops; // NEW
  int leftEyeDrops;  // NEW

  Prescription({
    required this.type,
    required this.medicineName,
    required this.dosagePerDay,
    required this.timings,
    required this.duration,
    required this.instruction,
    required this.quantity,
    required this.rightEyeDrops,
    required this.leftEyeDrops,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'medicineName': medicineName,
      'dosagePerDay': dosagePerDay,
      'timings': timings,
      'duration': duration,
      'instruction': instruction,
      'quantity': quantity,
      'rightEyeDrops': rightEyeDrops,
      'leftEyeDrops': leftEyeDrops,
    };
  }

  factory Prescription.fromMap(Map<String, dynamic> map) {
    return Prescription(
      type: map['type'],
      medicineName: map['medicineName'],
      dosagePerDay: map['dosagePerDay'],
      timings: List<String>.from(map['timings']),
      duration: map['duration'],
      instruction: map['instruction'],
      quantity: (map['quantity'] ?? 1).toDouble(),
      rightEyeDrops: map['rightEyeDrops'] ?? 0,
      leftEyeDrops: map['leftEyeDrops'] ?? 0,
    );
  }
}