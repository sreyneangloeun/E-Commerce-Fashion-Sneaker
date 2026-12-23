class Address {
  final String id;
  final String label;
  final String name;
  final String phone;
  final String line;
  final String city;
  final bool isDefault;
  const Address({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.line,
    required this.city,
    this.isDefault = false,
  });
  String get full => '$line, $city';
  Address copyWith({
    String? label,
    String? name,
    String? phone,
    String? line,
    String? city,
    bool? isDefault,
  }) => Address(
    id: id,
    label: label ?? this.label,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    line: line ?? this.line,
    city: city ?? this.city,
    isDefault: isDefault ?? this.isDefault,
  );
}

enum UserRole { customer, admin }

class AppUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final UserRole role;
  final bool blocked;
  final DateTime createdAt;
  final List<Address> addresses;
  final String? photoUrl;

  /// 'password' or 'google'.
  final String provider;
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    required this.password,
    this.role = UserRole.customer,
    this.blocked = false,
    required this.createdAt,
    this.addresses = const [],
    this.photoUrl,
    this.provider = 'password',
  });
  bool get isAdmin => role == UserRole.admin;
  String get initials {
    final p = name.trim().split(RegExp(r'\s+'));
    if (p.isEmpty || p.first.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p.last[0] : '')).toUpperCase();
  }

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? password,
    bool? blocked,
    List<Address>? addresses,
    String? photoUrl,
  }) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    password: password ?? this.password,
    role: role,
    blocked: blocked ?? this.blocked,
    createdAt: createdAt,
    addresses: addresses ?? this.addresses,
    photoUrl: photoUrl ?? this.photoUrl,
    provider: provider,
  );
}
