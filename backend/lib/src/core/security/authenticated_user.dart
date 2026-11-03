final class AuthenticatedUser {
  const AuthenticatedUser({
    required this.uid,
    required this.claims,
  });

  final String uid;
  final Map<String, Object?> claims;
}

const authenticatedUserContextKey = 'pinyata.authenticated_user';
const correlationIdContextKey = 'pinyata.correlation_id';
