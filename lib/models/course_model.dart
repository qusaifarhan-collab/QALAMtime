class Course {
  final String? id;
  final String batchId;
  final String name;
  final String? description;

  Course({this.id, required this.batchId, required this.name, this.description});

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      batchId: json['batch_id'],
      name: json['name'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batch_id': batchId,
      'name': name,
      if (description != null) 'description': description,
    };
  }
}