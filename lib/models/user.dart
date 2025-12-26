class User {
  final String id;
  final String name;
  final String role;
  final String avatar;
  final int level;
  final String badge;
  final int walletBalance;
  final int followersCount;
  final double distance;
  final String? email;
  final String? phone;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.name,
    required this.role,
    required this.avatar,
    required this.level,
    required this.badge,
    required this.walletBalance,
    required this.followersCount,
    required this.distance,
    this.email,
    this.phone,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  User copyWith({
    String? id,
    String? name,
    String? role,
    String? avatar,
    int? level,
    String? badge,
    int? walletBalance,
    int? followersCount,
    double? distance,
    String? email,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        role: role ?? this.role,
        avatar: avatar ?? this.avatar,
        level: level ?? this.level,
        badge: badge ?? this.badge,
        walletBalance: walletBalance ?? this.walletBalance,
        followersCount: followersCount ?? this.followersCount,
        distance: distance ?? this.distance,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'avatar': avatar,
        'level': level,
        'badge': badge,
        'wallet_balance': walletBalance,
        'followers_count': followersCount,
        'phone': phone,
        'email': email,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        avatar: json['avatar'] as String,
        level: json['level'] as int,
        badge: json['badge'] as String,
        walletBalance: json['wallet_balance'] as int,
        followersCount: json['followers_count'] as int,
        distance: 0.0,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );
}
