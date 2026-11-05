class UpdatesRateLimitedException implements Exception {
  const UpdatesRateLimitedException({required this.retryAt, required this.details});

  final DateTime? retryAt;
  final String details;

  @override
  String toString() {
    return 'UpdatesRateLimitedException(retryAt: $retryAt): $details';
  }
}
