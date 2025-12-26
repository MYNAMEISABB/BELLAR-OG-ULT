class Venue {
  final String id;
  final String name;
  final String type;
  final String image;
  final int activeSessions;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;

  Venue({
    required this.id,
    required this.name,
    required this.type,
    required this.image,
    required this.activeSessions,
    required this.location,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Venue copyWith({
    String? id,
    String? name,
    String? type,
    String? image,
    int? activeSessions,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Venue(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        image: image ?? this.image,
        activeSessions: activeSessions ?? this.activeSessions,
        location: location ?? this.location,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'image': image,
        'active_sessions': activeSessions,
        'location': location,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory Venue.fromJson(Map<String, dynamic> json) => Venue(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        image: json['image'] as String,
        activeSessions: json['active_sessions'] as int,
        location: json['location'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );
}
