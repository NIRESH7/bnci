class MemberSearchFilter {
  static const Set<String> _excludedRoles = {
    'superadmin',
    'countryadmin',
    'stateadmin',
    'districtadmin',
    'regionadmin',
    'chapteradmin',
    'chapter',
    'attendancemonitor',
    'admin',
  };

  /// Legacy member-table copies of org/admin accounts (stored as role=member).
  static const Set<String> _excludedDisplayNames = {
    'bnci india',
    'bnci erode region',
    'bnci',
    'superadmin',
  };

  static String _normalizeRole(String? role) {
    return (role ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
  }

  static String _normalizeName(String? name) {
    return (name ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool isExcludedRole({
    String? role,
    String? roleName,
    String? roleType,
    String? name,
  }) {
    final normalizedRole = _normalizeRole(role);
    if (normalizedRole.isNotEmpty && _excludedRoles.contains(normalizedRole)) {
      return true;
    }

    final normalizedRoleName = _normalizeRole(roleName);
    if (normalizedRoleName.contains('admin') && normalizedRoleName != 'member') {
      return true;
    }

    final normalizedRoleType = _normalizeRole(roleType);
    if (normalizedRoleType.contains('admin') && normalizedRoleType != 'member') {
      return true;
    }

    final normalizedName = _normalizeName(name);
    if (normalizedName.isNotEmpty &&
        _excludedDisplayNames.contains(normalizedName)) {
      return true;
    }

    return false;
  }
}
