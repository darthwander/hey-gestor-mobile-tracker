class Validators {
  const Validators._();

  static String? requiredField(String? value, {String fieldName = 'Campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName e obrigatorio';
    }
    return null;
  }
}

