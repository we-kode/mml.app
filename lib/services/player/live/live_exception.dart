import 'package:mml_app/types/livestreams/live_failure.dart';

/// Thrown, if a livestream can not be played.
class LiveException implements Exception {
  /// Reason of the failure.
  final LiveFailure failure;

  /// Creates the exception.
  const LiveException(this.failure);

  @override
  String toString() => 'LiveException(${failure.name})';
}
