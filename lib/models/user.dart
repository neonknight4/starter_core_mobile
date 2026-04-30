class User {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final bool active;
  final bool mustChangePassword;
  final bool hasAvatar;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.active,
    required this.mustChangePassword,
    required this.hasAvatar,
  });

  // Derived status — maps backend booleans to UI labels
  String get status {
    if (!active) return 'suspended';
    if (mustChangePassword) return 'invited';
    return 'active';
  }

  String get initials {
    final parts = fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> json) => User(
    id:                 json['id']                 as int,
    fullName:           json['fullName']           as String? ?? '',
    email:              json['email']              as String,
    role:               json['role']               as String? ?? 'user',
    active:             json['active']             as bool? ?? false,
    mustChangePassword: json['mustChangePassword'] as bool? ?? false,
    hasAvatar:          json['hasAvatar']          as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id':                 id,
    'fullName':           fullName,
    'email':              email,
    'role':               role,
    'active':             active,
    'mustChangePassword': mustChangePassword,
    'hasAvatar':          hasAvatar,
  };
}
