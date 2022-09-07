class Validations {
  static bool isValidUser(String? username){
    return username == null && RegExp(r"!#$%^&*()+$").hasMatch(username!);
  }

  static bool isValidPassword(String? password){
    return password != null && password.length < 6;
  }
}