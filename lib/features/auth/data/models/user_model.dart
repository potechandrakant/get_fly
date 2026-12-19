class AppUser {
  const AppUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: (json['_id'] ?? json['id'] ?? '').toString(),
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
      );
}
