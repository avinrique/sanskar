import 'user_model.dart';

class GroupMember {
  final UserModel user;
  final String role;
  final DateTime? joinedAt;

  GroupMember({
    required this.user,
    required this.role,
    this.joinedAt,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      user: json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'])
          : UserModel(id: json['user'].toString(), email: '', username: ''),
      role: json['role'] ?? 'member',
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : null,
    );
  }
}

class GroupModel {
  final String id;
  final String name;
  final String description;
  final String icon;
  final UserModel? createdBy;
  final List<GroupMember> members;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  GroupModel({
    required this.id,
    required this.name,
    this.description = '',
    this.icon = 'group',
    this.createdBy,
    this.members = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? 'group',
      createdBy: json['createdBy'] is Map<String, dynamic>
          ? UserModel.fromJson(json['createdBy'])
          : null,
      members: json['members'] != null
          ? (json['members'] as List).map((m) => GroupMember.fromJson(m)).toList()
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }
}
