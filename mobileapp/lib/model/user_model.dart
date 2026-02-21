class ProfilePicture {
  final String? url;
  final String? publicId;

  ProfilePicture({this.url, this.publicId});

  factory ProfilePicture.fromJson(Map<String, dynamic> json) {
    return ProfilePicture(
      url: json['url'],
      publicId: json['public_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'url': url,
    'public_id': publicId,
  };
}

class UserModel {
  final String id;
  final String email;
  final String username;
  final String? fullname;
  final int? phoneNumber;
  final ProfilePicture? profilePicture;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.username,
    this.fullname,
    this.phoneNumber,
    this.profilePicture,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      fullname: json['fullname'],
      phoneNumber: json['phoneNumber'],
      profilePicture: json['profilePicture'] != null
          ? ProfilePicture.fromJson(json['profilePicture'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'email': email,
    'username': username,
    'fullname': fullname,
    'phoneNumber': phoneNumber,
    'profilePicture': profilePicture?.toJson(),
  };
}
