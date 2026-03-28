class Project {
  const Project({
    required this.id,
    required this.name,
    this.code,
    this.isActive = true,
  });

  final int id;
  final String name;
  final String? code;
  final bool isActive;
}

