/// Base class for all domain-specific exceptions.
abstract class DomainException implements Exception {
  const DomainException(this.message);
  final String message;

  @override
  String toString() => 'DomainException: $message';
}

/// Thrown when an AI operation fails (e.g., no valid moves, computation error).
class AIException extends DomainException {
  const AIException(super.message);

  @override
  String toString() => 'AIException: $message';
}
