import 'base_model.dart';

class Category extends BaseModel {
  const Category({int? id, required this.key, required this.title}) : super(id);
  final String key, title;
  factory Category.fromMap(Map<String, Object?> m) =>
      Category(id: m['id'] as int?, key: m['key'] as String, title: m['title'] as String);
  @override
  Map<String, Object?> toMap() => {'id': id, 'key': key, 'title': title};
}
