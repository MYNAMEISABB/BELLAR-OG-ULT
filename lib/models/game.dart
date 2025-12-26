class Game {
  final String id;
  final String title;
  final String category;
  final String format;
  final String location;
  final DateTime dateTime;
  final int price;
  final bool isFree;
  final int currentPlayers;
  final int maxPlayers;
  final String organizerId;
  final String organizerName;
  final String organizerAvatar;
  final String description;
  final String venueImage;
  final bool isPublic;
  final List<String> playerIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  Game({
    required this.id,
    required this.title,
    required this.category,
    required this.format,
    required this.location,
    required this.dateTime,
    required this.price,
    required this.isFree,
    required this.currentPlayers,
    required this.maxPlayers,
    required this.organizerId,
    required this.organizerName,
    required this.organizerAvatar,
    required this.description,
    required this.venueImage,
    required this.isPublic,
    required this.playerIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Game copyWith({
    String? id,
    String? title,
    String? category,
    String? format,
    String? location,
    DateTime? dateTime,
    int? price,
    bool? isFree,
    int? currentPlayers,
    int? maxPlayers,
    String? organizerId,
    String? organizerName,
    String? organizerAvatar,
    String? description,
    String? venueImage,
    bool? isPublic,
    List<String>? playerIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Game(
        id: id ?? this.id,
        title: title ?? this.title,
        category: category ?? this.category,
        format: format ?? this.format,
        location: location ?? this.location,
        dateTime: dateTime ?? this.dateTime,
        price: price ?? this.price,
        isFree: isFree ?? this.isFree,
        currentPlayers: currentPlayers ?? this.currentPlayers,
        maxPlayers: maxPlayers ?? this.maxPlayers,
        organizerId: organizerId ?? this.organizerId,
        organizerName: organizerName ?? this.organizerName,
        organizerAvatar: organizerAvatar ?? this.organizerAvatar,
        description: description ?? this.description,
        venueImage: venueImage ?? this.venueImage,
        isPublic: isPublic ?? this.isPublic,
        playerIds: playerIds ?? this.playerIds,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'format': format,
        'location': location,
        'date_time': dateTime.toIso8601String(),
        'price': price,
        'is_free': isFree,
        'current_players': currentPlayers,
        'max_players': maxPlayers,
        'organizer_id': organizerId,
        'organizer_name': organizerName,
        'organizer_avatar': organizerAvatar,
        'description': description,
        'venue_image': venueImage,
        'is_public': isPublic,
        'player_ids': playerIds,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory Game.fromJson(Map<String, dynamic> json) => Game(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        format: json['format'] as String,
        location: json['location'] as String,
        dateTime: DateTime.parse(json['date_time'] as String),
        price: json['price'] as int,
        isFree: json['is_free'] as bool,
        currentPlayers: json['current_players'] as int,
        maxPlayers: json['max_players'] as int,
        organizerId: json['organizer_id'] as String,
        organizerName: json['organizer_name'] as String,
        organizerAvatar: json['organizer_avatar'] as String,
        description: json['description'] as String,
        venueImage: json['venue_image'] as String,
        isPublic: json['is_public'] as bool,
        playerIds: List<String>.from(json['player_ids'] as List),
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );
}
