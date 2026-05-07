class User {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final bool active;
  final bool mustChangePassword;
  final bool hasAvatar;
  final bool locked;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.active,
    required this.mustChangePassword,
    required this.hasAvatar,
    this.locked = false,
  });

  // Normalizes backend enum names to lowercase display roles
  static String normalizeRole(String raw) {
    switch (raw.toUpperCase()) {
      case 'SUPERADMIN':   return 'superadmin';
      case 'ADMIN':        return 'admin';
      default:             return 'user';
    }
  }

  // Converts display role back to backend enum name for API calls
  static String toApiRole(String displayRole) {
    switch (displayRole) {
      case 'superadmin': return 'SUPERADMIN';
      case 'admin':      return 'ADMIN';
      default:           return 'REGULAR_USER';
    }
  }

  String get status {
    if (!active) return 'suspended';
    if (locked) return 'locked';
    if (mustChangePassword) return 'invited';
    return 'active';
  }

  String get initials {
    final parts = fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  bool get isAdmin => role == 'admin' || role == 'superadmin';

  factory User.fromJson(Map<String, dynamic> json) => User(
    id:                 (json['id'] as num).toInt(),
    fullName:           json['fullName']           as String? ?? '',
    email:              json['email']              as String,
    role:               User.normalizeRole(json['role'] as String? ?? ''),
    active:             json['active']             as bool? ?? false,
    mustChangePassword: json['mustChangePassword'] as bool? ?? false,
    hasAvatar:          json['hasAvatar']          as bool? ?? false,
    locked:             json['locked']             as bool? ?? false,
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
