/// Age filter categories as specified in the assignment:
/// Above 60 -> Older, Below 60 -> Younger.
enum AgeCategory {
  all,
  younger,
  older;

  String get label {
    switch (this) {
      case AgeCategory.all:
        return 'All';
      case AgeCategory.younger:
        return 'Age: Below 60 (Younger)';
      case AgeCategory.older:
        return 'Age: Above 60 (Older)';
    }
  }

  /// Checks whether a given [age] belongs to this category.
  bool matches(int age) {
    switch (this) {
      case AgeCategory.all:
        return true;
      case AgeCategory.younger:
        return age < 60;
      case AgeCategory.older:
        return age >= 60;
    }
  }
}
