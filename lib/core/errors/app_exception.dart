import 'failures.dart';

/// Carries a [Failure] across the layer boundaries.
///
/// Repositories and use cases throw this; cubits catch it and turn
/// `failure.message` into the text the user sees. That is the single path from a
/// plugin error to a friendly message, which is how the brief's "no unhandled
/// exceptions" requirement is met.
class AppException implements Exception {
  const AppException(this.failure);

  final Failure failure;

  String get message => failure.message;

  @override
  String toString() =>
      'AppException(${failure.runtimeType}: ${failure.message})';
}
