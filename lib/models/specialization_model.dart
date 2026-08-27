class Specialization {
  final String? id;
  final String collegeId; // معرّف الكلية التي يتبع لها هذا التخصص
  final String name;

  Specialization({
    this.id,
    required this.collegeId,
    required this.name,
  });

  // تحويل البيانات القادمة من قاعدة البيانات (Supabase) إلى كائن
  factory Specialization.fromJson(Map<String, dynamic> json) {
    return Specialization(
      id: json['id']?.toString(),
      collegeId: json['college_id']?.toString() ?? '',
      name: json['name'] ?? '',
    );
  }

  // تحويل الكائن إلى بيانات لإرسالها لقاعدة البيانات
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'college_id': collegeId,
      'name': name,
    };
  }
}