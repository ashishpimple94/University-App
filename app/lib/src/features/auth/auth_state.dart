import 'package:collection/collection.dart';

class AuthState {
  const AuthState({
    required this.isSignedIn,
    required this.identifier,
  });

  final bool isSignedIn;
  final String? identifier; // email or phone

  const AuthState.signedOut() : this(isSignedIn: false, identifier: null);

  const AuthState.signedIn({required String identifier})
      : this(isSignedIn: true, identifier: identifier);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          runtimeType == other.runtimeType &&
          isSignedIn == other.isSignedIn &&
          identifier == other.identifier;

  @override
  int get hashCode => const ListEquality<Object?>().hash([isSignedIn, identifier]);
}

