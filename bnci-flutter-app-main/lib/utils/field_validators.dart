class FieldValidators {
  FieldValidators._();

  static final emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static String? required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? email(String? value, {bool required = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Please enter email' : null;
    }
    if (!emailRegExp.hasMatch(trimmed)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? phone10(String? value, {bool required = true}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return required ? 'Please enter phone number' : null;
    }
    return null;
  }

  static String? postCode(String? value, {bool required = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Please enter post code' : null;
    }
    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(trimmed) &&
        !RegExp(r'^[A-Za-z0-9][A-Za-z0-9 \-]{2,11}$').hasMatch(trimmed)) {
      return 'Please enter a valid post code';
    }
    return null;
  }
}
