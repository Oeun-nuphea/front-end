class AuthService {
  // Mock users stored in memory
  final List<Map<String, String>> _users = [];

  // Signup
  Future<bool> signUp(String email, String password) async {
    final exists = _users.any((u) => u['email'] == email);
    if (exists) return false;

    _users.add({'email': email, 'password': password});
    return true;
  }

  // Login
  Future<bool> login(String email, String password) async {
    final user = _users.firstWhere(
        (u) => u['email'] == email && u['password'] == password,
        orElse: () => {});
    return user.isNotEmpty;
  }
}
