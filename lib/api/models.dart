import 'json.dart';

/// The signed-in ERP user (`user` in `/me` and login). Display only: the ERP
/// checks every permission again on every call.
class StaffUser {
  const StaffUser({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.roles = const [],
    this.permissions = const {},
    this.screens = const {},
    this.isSuperAdmin = false,
    this.staff,
    this.companyName,
  });

  final int id;
  final String name;
  final String? email;
  final String? phone;
  final List<String> roles;
  final Set<String> permissions;

  /// Screen keys from `/me`. Empty when the payload had no `screens` list
  /// (older cached profiles). A non-empty list is what the ERP says to draw.
  final Set<String> screens;
  final bool isSuperAdmin;
  final StaffProfile? staff;

  /// `company.name` from `/me`. Shown in the app bar. Display only.
  final String? companyName;

  bool can(String permission) =>
      isSuperAdmin || permissions.contains(permission);

  /// STF-08: the web's `clients.recharge|billing.collect`; the ERP checks the
  /// client's policy again.
  bool get mayRecharge => can('clients.recharge') || can('billing.collect');

  factory StaffUser.fromJson(Object? raw) {
    final root = asMap(raw);
    final nested = root['user'] is Map;
    final user = nested ? asMap(root['user']) : root;
    final staffRaw = user.containsKey('staff') ? user['staff'] : root['staff'];
    return StaffUser(
      id: toNum(user['id'])?.toInt() ?? 0,
      name: pickString(user, const ['name']) ?? '',
      email: pickString(user, const ['email']),
      phone: pickString(user, const ['phone']),
      roles: _strings(root, user, 'roles'),
      permissions: _strings(root, user, 'permissions').toSet(),
      screens: _strings(root, user, 'screens').toSet(),
      isSuperAdmin:
          user['is_super_admin'] == true || root['is_super_admin'] == true,
      staff: staffRaw is Map ? StaffProfile.fromJson(staffRaw) : null,
      companyName: pickString(asMap(root['company']), const ['name']),
    );
  }

  Json toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'roles': roles,
    'permissions': permissions.toList(),
    'screens': screens.toList(),
    'is_super_admin': isSuperAdmin,
    'staff': staff?.toJson(),
    if (companyName != null) 'company': {'name': companyName},
  };
}

/// Roles, permissions and screens live on `user`. The same lists are also
/// at the top of `/me`; use those only when `user` does not carry the key.
List<String> _strings(Json root, Json user, String key) {
  final source = user.containsKey(key) ? asList(user[key]) : asList(root[key]);
  return [
    for (final item in source)
      if (item is String && item.isNotEmpty) item,
  ];
}

class StaffProfile {
  const StaffProfile({
    this.id,
    this.code,
    this.name,
    this.designation,
    this.department,
    this.mobile,
  });

  final int? id;
  final String? code;
  final String? name;
  final String? designation;
  final String? department;
  final String? mobile;

  factory StaffProfile.fromJson(Object? raw) {
    final m = asMap(raw);
    return StaffProfile(
      id: toNum(m['id'])?.toInt(),
      code: pickString(m, const ['code', 'staff_code']),
      name: pickString(m, const ['name']),
      designation: pickString(m, const ['designation']),
      department: pickString(m, const ['department']),
      mobile: pickString(m, const ['mobile']),
    );
  }

  Json toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'designation': designation,
    'department': department,
    'mobile': mobile,
  };
}

/// What `POST /auth/login` (or `/auth/two-factor`) answered.
sealed class LoginOutcome {
  const LoginOutcome();
}

class SignedIn extends LoginOutcome {
  const SignedIn(this.token, this.user);
  final String token;
  final StaffUser user;
}

/// The user has 2FA on: send the code with [challenge] to finish.
class TwoFactorNeeded extends LoginOutcome {
  const TwoFactorNeeded({
    required this.challenge,
    required this.channel,
    this.message,
  });
  final String challenge;

  /// `totp`, `sms` or `telegram`.
  final String channel;
  final String? message;
}

/// Where and how the web view signs in to the ERP (once, within a minute).
class WebSession {
  const WebSession({
    required this.url,
    required this.header,
    required this.code,
  });

  final String url;

  /// The code goes in this request header, never in the address.
  final String header;
  final String code;
}
