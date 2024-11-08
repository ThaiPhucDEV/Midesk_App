class MyValidator {
  static bool isValidEmail(String email) {
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    RegExp regExp = RegExp(emailPattern);
    return regExp.hasMatch(email);
  }

  //check value contain character
  static bool containsNonNumeric(String text) {
    final numberOnlyRegex = RegExp(r'^[0-9]+$');
    return !numberOnlyRegex.hasMatch(text);
  }

  // static
  static bool isCharacter(String input) {
    final numberOnlyRegex = RegExp(r'^[0-9]+$');
    return numberOnlyRegex.hasMatch(input); //RegExp(r'[a-zA-Z]').hasMatch(input)
  }
}
