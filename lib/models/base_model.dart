/// تجريد: كل نموذج يُحفظ في قاعدة البيانات يطبق toMap
abstract class BaseModel {
  const BaseModel(this.id);
  final int? id;
  Map<String, Object?> toMap();
}
