class AuthService {
  static String? registeredName;
  static String? registeredEmail;
  static String? registeredPassword;

  static bool register(String name, String email, String password) {
    registeredName = name;
    registeredEmail = email;
    registeredPassword = password;

    return true;
  }

  static bool login(String email, String password) {
    if (email == registeredEmail && password == registeredPassword) {
      return true;
    }

    return false;
  }
}
