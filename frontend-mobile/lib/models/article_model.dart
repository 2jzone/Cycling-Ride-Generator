// class Article {
//   final int userId;
//   final int id;
//   final String title;
//   final String body;

//   Article({
//     required this.userId,
//     required this.id,
//     required this.title,
//     required this.body,
//   });

//   factory Article.fromJson(Map<String, dynamic> json){
//     return Article(
//       userId: json['userId'] ?? 1,
//       id: json['id'] ?? 0,
//       title: json['title'] ?? '',
//       body: json['body'] ?? '',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'userId': userId,
//       'id': id,
//       'title': title,
//       'body': body,
//     };
//   }

//   // Copy with method for easy updates
//   Article copyWith({
//     int? userId,
//     int? id,
//     String? title,
//     String? body,
//   }) {
//     return Article(
//       userId: userId ?? this.userId,
//       id: id ?? this.id,
//       title: title ?? this.title,
//       body: body ?? this.body,
//     );
//   }
// }
class Article {
  final String aid;
  final String name;
  final String title;
  final List<String> content;
  final bool isActive;

  Article({
    required this.aid,
    required this.name,
    required this.title,
    required this.content,
    required this.isActive,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      aid: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content'] != null
          ? List<String>.from(json['content'].map((e) => e.toString()))
          : <String>[],
      isActive: json['isActive'] == true,
    );
  }
}
