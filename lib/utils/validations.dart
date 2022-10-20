class Validations {
  static bool isValidUser(String? username){
    return username == null && RegExp(r"!#$%^&*()+$").hasMatch(username!);
  }

  static bool isValidPassword(String? password){
    return password != null && password.length < 6;
  }

  static String validateEmail(String value) {
  String? _msg;
  // ignore: unnecessary_new
  RegExp regex = new RegExp(
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$');
  if (value.isEmpty) {
    _msg = "Your username is required";
  } else if (!regex.hasMatch(value)) {
    _msg = "Please provide a valid email address";
  }
  return _msg!;
}
}