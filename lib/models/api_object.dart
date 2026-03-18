class ApiObject {
  final String id;
  final String name;
  final Map<String, dynamic>? data;
  final String? createdAt;

  const ApiObject({
    required this.id,
    required this.name,
    this.data,
    this.createdAt,
  });

  bool get isOwned => createdAt != null;

  factory ApiObject.fromJson(Map<String, dynamic> json) => ApiObject(
        id: json['id'].toString(),
        name: json['name'] as String,
        data: json['data'] as Map<String, dynamic>?,
        createdAt: json['createdAt']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        if (data != null) 'data': data,
      };

  ApiObject copyWith(
          {String? id,
          String? name,
          Map<String, dynamic>? data,
          String? createdAt}) =>
      ApiObject(
        id: id ?? this.id,
        name: name ?? this.name,
        data: data ?? this.data,
        createdAt: createdAt ?? this.createdAt,
      );
}
