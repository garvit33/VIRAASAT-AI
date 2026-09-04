class AppUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String language;
  final String craft;
  final String origin;
  final String bio;
  final String? profileImageUrl;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.language,
    this.craft = '',
    this.origin = '',
    this.bio = '',
    this.profileImageUrl,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      language: json['language']?.toString() ?? 'English',
      craft: json['craft']?.toString() ?? '',
      origin: json['origin']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      profileImageUrl: json['profileImageUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'language': language,
      'craft': craft,
      'origin': origin,
      'bio': bio,
      'profileImageUrl': profileImageUrl,
    };
  }
}