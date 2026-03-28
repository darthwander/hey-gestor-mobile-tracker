class PendingTask {
  const PendingTask({
    required this.id,
    required this.title,
    required this.projectName,
    this.captureType,
    this.durationSeconds,
    this.url,
  });

  final String id;
  final String title;
  final String projectName;
  final String? captureType;
  final int? durationSeconds;
  final String? url;
}

