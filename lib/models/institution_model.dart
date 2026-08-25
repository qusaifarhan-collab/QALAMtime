class Institution {
  final String? id;
  final String name;
  final String type; // 'university' أو 'high_school'

  Institution({this.id, required this.name, required this.type});

  factory Institution.fromJson(Map<String, dynamic> json) {
    return Institution(
      id: json['id'],
      name: json['name'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
    };
  }
}