/// Sign-in, registration and password recovery.
///
/// Milestone 1 uses fake answers after a short delay.
/// Milestone 2 replaces the bodies with Firebase Authentication calls;
/// the view-model does not need to change.
///
/// Each method returns an error message, or `null` when it succeeded.
class AuthRepository {
  static const _fakeDelay = Duration(milliseconds: 600);

  /// Nicknames already used by other players (sample data).
  static const _takenNicknames = {'admin', 'quizmaster', 'triviaking'};

  Future<String?> login(String email, String password) async {
    await Future<void>.delayed(_fakeDelay);
    return null;
  }

  Future<String?> register({
    required String nickname,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_fakeDelay);
    if (_takenNicknames.contains(nickname.trim().toLowerCase())) {
      return 'That nickname is already taken';
    }
    return null;
  }

  Future<String?> sendPasswordReset(String email) async {
    await Future<void>.delayed(_fakeDelay);
    return null;
  }
}
