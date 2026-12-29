class Validators {
  static String? title(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Title is required';
    if (t.length < 2) return 'Title must be at least 2 characters';
    if (t.length > 50) return 'Title must be at most 50 characters';
    return null;
  }

  static String? description(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Description is required';
    if (t.length < 10) return 'Description must be at least 10 characters';
    if (t.length > 200) return 'Description must be at most 200 characters';
    return null;
  }

  static String? priority(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Priority is required';
    final n = int.tryParse(t);
    if (n == null) return 'Priority must be a number';
    if (n < 1 || n > 5) return 'Priority must be between 1 and 5';
    return null;
  }

  static String? requiredChoice(String? v, String label) =>
      (v == null || v.isEmpty) ? 'Please select a $label' : null;
}