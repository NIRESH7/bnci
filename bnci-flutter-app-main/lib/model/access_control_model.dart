class AccessControlPermission {
  final String key;
  final String label;
  final String? category;
  final String? reason;
  final List<String> source;

  AccessControlPermission({
    required this.key,
    required this.label,
    this.category,
    this.reason,
    this.source = const [],
  });

  factory AccessControlPermission.fromJson(Map<String, dynamic> json) {
    return AccessControlPermission(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? json['key']?.toString() ?? '',
      category: json['category']?.toString(),
      reason: json['reason']?.toString(),
      source: (json['source'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
    );
  }
}

class AccessControlRole {
  final String key;
  final String label;
  final String storedValue;
  final List<String> aliases;
  final List<AccessControlPermission> permissions;

  AccessControlRole({
    required this.key,
    required this.label,
    required this.storedValue,
    this.aliases = const [],
    this.permissions = const [],
  });

  factory AccessControlRole.fromJson(Map<String, dynamic> json) {
    return AccessControlRole(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? json['key']?.toString() ?? '',
      storedValue: json['storedValue']?.toString() ?? '',
      aliases: (json['aliases'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      permissions: (json['permissions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AccessControlPermission.fromJson)
          .toList(),
    );
  }
}

class CurrentRoleInfo {
  final String key;
  final String label;
  final String storedValue;

  CurrentRoleInfo({
    required this.key,
    required this.label,
    required this.storedValue,
  });

  factory CurrentRoleInfo.fromJson(Map<String, dynamic> json) {
    return CurrentRoleInfo(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? json['key']?.toString() ?? '',
      storedValue: json['storedValue']?.toString() ?? '',
    );
  }
}

class AccessControlData {
  final CurrentRoleInfo? currentRole;
  final List<AccessControlPermission> effectivePermissions;
  final List<AccessControlRole> roles;
  final List<AccessControlPermission> permissions;
  final Map<String, AccessControlRole> rolePermissionMatrix;
  final List<String> commonPermissions;
  final List<AccessControlPermission> suggestedPermissions;

  AccessControlData({
    this.currentRole,
    this.effectivePermissions = const [],
    this.roles = const [],
    this.permissions = const [],
    this.rolePermissionMatrix = const {},
    this.commonPermissions = const [],
    this.suggestedPermissions = const [],
  });

  factory AccessControlData.fromJson(Map<String, dynamic> json) {
    final matrixJson = (json['rolePermissionMatrix'] as Map<String, dynamic>? ?? {});
    return AccessControlData(
      currentRole: json['currentRole'] is Map<String, dynamic>
          ? CurrentRoleInfo.fromJson(json['currentRole'] as Map<String, dynamic>)
          : null,
      effectivePermissions: (json['effectivePermissions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AccessControlPermission.fromJson)
          .toList(),
      roles: (json['roles'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AccessControlRole.fromJson)
          .toList(),
      permissions: (json['permissions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AccessControlPermission.fromJson)
          .toList(),
      rolePermissionMatrix: matrixJson.map(
        (key, value) => MapEntry(
          key,
          AccessControlRole.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      ),
      commonPermissions: (json['commonPermissions'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      suggestedPermissions: (json['suggestedPermissions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AccessControlPermission.fromJson)
          .toList(),
    );
  }
}
