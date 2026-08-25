class Lecture {
  final String? id;
  final String courseId;
  final String title;
  final int orderNumber;

  Lecture({
    this.id,
    required this.courseId,
    required this.title,
    this.orderNumber = 1,
  });

  factory Lecture.fromJson(Map<String, dynamic> json) {
    return Lecture(
      id: json['id'],
      courseId: json['course_id'],
      title: json['title'],
      orderNumber: json['order_number'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'title': title,
      'order_number': orderNumber,
    };
  }
}