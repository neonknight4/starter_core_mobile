class User {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String status;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.status,
  });

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final parts = fullName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  bool get isAdmin  => role == 'admin';
  bool get isActive => status == 'active';

  factory User.fromJson(Map<String, dynamic> json) => User(
    id:        json['id']        as int,
    firstName: json['firstName'] as String? ?? '',
    lastName:  json['lastName']  as String? ?? '',
    email:     json['email']     as String,
    role:      json['role']      as String? ?? 'user',
    status:    json['status']    as String? ?? 'active',
  );

  Map<String, dynamic> toJson() => {
    'id':        id,
    'firstName': firstName,
    'lastName':  lastName,
    'email':     email,
    'role':      role,
    'status':    status,
  };
}
