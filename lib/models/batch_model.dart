class Batch {
  final String? id;
  final String collegeId;
  final String name;

  Batch({this.id, required this.collegeId, required this.name});

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      id: json['id'],
      collegeId: json['college_id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'college_id': collegeId,
      'name': name,
    };
  }
}