import 'dart:io';
import '../../core/model_common.dart';

class ProfileSubmitData {
  const ProfileSubmitData({
    this.name,
    this.username,
    this.language,
    this.timezone,
    this.image,
  });
  final String? name;
  final String? username;
  final String? language;
  final String? timezone;
  final File? image;

  bool get isEmpty =>
      name == null &&
      username == null &&
      language == null &&
      timezone == null &&
      image == null;
}

class ChangePasswordSubmitData {
  const ChangePasswordSubmitData({
    required this.currentPassword,
    required this.newPassword,
  });
  final String currentPassword;
  final String newPassword;
}

class GroupRef {
  const GroupRef(this.id, this.name, this.role, {this.isPersonal = false});
  final int id;
  final String name;

  /// leader = trưởng nhóm, member = thành viên
  final String role;

  /// true nếu là nhóm cá nhân ngầm (tự động tạo khi đăng ký), false nếu là nhóm gia đình thực sự
  final bool isPersonal;

  bool get isLeader => role == 'leader';

  /// true nếu user đang ở nhóm gia đình thực sự (không phải nhóm cá nhân)
  bool get isRealGroup => !isPersonal;

  factory GroupRef.fromJson(Json j) => GroupRef(
    toInt(j['id']),
    j['name']?.toString() ?? '',
    j['role']?.toString() ?? 'member',
    isPersonal: j['isPersonal'] == true,
  );
}

enum Language {
  vi('vi', 'Tiếng Việt'),
  en('en', 'English');

  const Language(this.code, this.label);
  final String code;
  final String label;

  static Language of(String? code) => Language.values
      .firstWhere((s) => s.code == code, orElse: () => Language.vi);
}


class User {
  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.username,
    this.language = Language.vi,
    this.timezone = 'Asia/Ho_Chi_Minh',
    this.imageUrl,
    this.systemRole = 'user',
    this.isActive = true,
    this.group,
    this.groupId,
    this.groupRole,
  });

  final int id;
  final String email;
  final String name;
  final String username;
  final Language language;
  final String timezone;
  final String? imageUrl;
  final String systemRole;
  final bool isActive;
  final GroupRef? group;

  /// Chỉ có trong danh sách người dùng của trang quản trị
  final int? groupId;
  final String? groupRole;

  bool get isSystemAdmin => systemRole == 'admin';

  factory User.fromJson(Json j) => User(
        id: toInt(j['id']),
        email: j['email']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
        username: j['username']?.toString() ?? '',
        language: Language.of(j['language']?.toString()),
        timezone: j['timezone']?.toString() ?? 'Asia/Ho_Chi_Minh',
        imageUrl: j['imageUrl']?.toString(),
        systemRole: j['systemRole']?.toString() ?? 'user',
        isActive: j['isActive'] != false,
        group: j['group'] is Map ? GroupRef.fromJson(asJson(j['group'])) : null,
        groupId: j['groupId'] == null ? null : toInt(j['groupId']),
        groupRole: j['groupRole']?.toString(),
      );
}

class Member {
  const Member({required this.id, required this.name, required this.username, this.imageUrl, this.role = 'member'});
  final int id;
  final String name;
  final String username;
  final String? imageUrl;
  final String role;

  bool get isLeader => role == 'leader';

  factory Member.fromJson(Json j) => Member(
        id: toInt(j['id']),
        name: j['name']?.toString() ?? '',
        username: j['username']?.toString() ?? '',
        imageUrl: j['imageUrl']?.toString(),
        role: j['role']?.toString() ?? 'member',
      );
}

class Group {
  const Group({
    required this.id,
    required this.name,
    required this.groupCode,
    required this.createdAt,
    required this.members,
    this.isPersonal = false,
  });
  final int id;
  final String name;

  final String groupCode;
  final DateTime createdAt;
  final List<Member> members;

  /// true nếu là nhóm cá nhân ngầm, false nếu là nhóm gia đình thực sự
  final bool isPersonal;

  Member? get leader {
    for (final m in members) {
      if (m.isLeader) return m;
    }
    return null;
  }

  factory Group.fromJson(Json j) => Group(
        id: toInt(j['id']),
        name: j['name']?.toString() ?? '',
        groupCode: j['groupCode']?.toString() ?? '',
        createdAt: toDate(j['createdAt']) ?? DateTime.now(),
        members: asList(j['members']).map(Member.fromJson).toList(),
        isPersonal: j['isPersonal'] == true,
      );
}

/// Dữ liệu form tạo/đổi tên nhóm.
class GroupSubmitData {
  const GroupSubmitData({required this.name});
  final String name;
}

/// Dữ liệu form tham gia nhóm bằng mã.
class JoinGroupSubmitData {
  const JoinGroupSubmitData({required this.groupCode});
  final String groupCode;
}

/// Dữ liệu form thêm thành viên vào nhóm theo username.
class InviteMemberSubmitData {
  const InviteMemberSubmitData({required this.username});
  final String username;
}

/// Kết quả đăng nhập.
class AuthTokens {
  const AuthTokens(this.accessToken, this.refreshToken, this.user);
  final String accessToken;
  final String refreshToken;
  final User user;
}
