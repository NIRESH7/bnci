class MobileAppAccess {
  static const Set<String> allowedRoles = {
    'member',
    'attendancemonitor',
  };

  static const String deniedMessage =
      "You don't have access to this app. Only members and attendance monitors can login.";

  static String normalizeRole(String? role) {
    return (role ?? '')
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\s_-]+'), '');
  }

  static bool isAllowedRole(String? role) {
    return allowedRoles.contains(normalizeRole(role));
  }

  static bool isAccessDeniedMessage(String? message) {
    final normalized = (message ?? '').toLowerCase();
    return normalized.contains("don't have access") ||
        normalized.contains('only members');
  }
}
