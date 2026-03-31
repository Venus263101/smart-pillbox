class User {
  String name;
  String assistanceType;
  String usageArea;

  User({
    required this.name,
    required this.assistanceType,
    required this.usageArea,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'assistanceType': assistanceType,
      'usageArea': usageArea,
    };
  }

  factory User.fromMap(Map map) {
    return User(
      name: map['name'],
      assistanceType: map['assistanceType'],
      usageArea: map['usageArea'],
    );
  }
}