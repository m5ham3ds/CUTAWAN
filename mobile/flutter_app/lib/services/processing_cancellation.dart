class ProcessingCancelled implements Exception {
  const ProcessingCancelled();

  @override
  String toString() => 'Processing was cancelled.';
}
