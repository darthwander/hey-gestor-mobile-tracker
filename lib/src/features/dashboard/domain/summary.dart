class SummaryTotals {
  const SummaryTotals({
    required this.totalHours,
    required this.totalMinutes,
    required this.projects,
  });

  final int totalHours;
  final int totalMinutes;
  final List<ProjectSummary> projects;
}

class ProjectSummary {
  const ProjectSummary({
    required this.projectName,
    required this.totalMinutes,
  });

  final String projectName;
  final int totalMinutes;
}

