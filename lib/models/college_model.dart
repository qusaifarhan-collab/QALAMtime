class College {
  final String? id;
  final String institutionId;
  final String name;

  College({this.id, required this.institutionId, required this.name});

  factory College.fromJson(Map<String, dynamic> json) {
    return College(
      id: json['id'],
      institutionId: json['institution_id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'institution_id': institutionId,
      'name': name,
    };
  }
}