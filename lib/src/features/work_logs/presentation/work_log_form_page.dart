import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/application/projects_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/pending_task.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_logs_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';

class WorkLogFormPage extends ConsumerStatefulWidget {
  const WorkLogFormPage({super.key, this.prefillTask, this.initial});

  final PendingTask? prefillTask;
  final WorkLog? initial;

  @override
  ConsumerState<WorkLogFormPage> createState() => _WorkLogFormPageState();
}

class _WorkLogFormPageState extends ConsumerState<WorkLogFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _urlController = TextEditingController();
  DateTime _workDate = DateTime.now();
  TimeOfDay _start = TimeOfDay.now();
  late TimeOfDay _end;
  int? _projectId;

  @override
  void initState() {
    super.initState();
    final now = TimeOfDay.now();
    _end = now.replacing(hour: (now.hour + 1) % 24);
    final initial = widget.initial;
    if (initial != null) {
      _titleController.text = initial.title;
      _descriptionController.text = initial.description ?? '';
      _urlController.text = initial.url ?? '';
      _workDate = initial.workDate;
      _start = TimeOfDay.fromDateTime(initial.startedAt);
      _end = TimeOfDay.fromDateTime(initial.endedAt);
      _projectId = initial.projectId;
    } else if (widget.prefillTask != null) {
      _titleController.text = widget.prefillTask!.title;
      _urlController.text = widget.prefillTask!.url ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsControllerProvider).valueOrNull ?? const [];
    final start = DateTime(_workDate.year, _workDate.month, _workDate.day, _start.hour, _start.minute);
    final end = DateTime(_workDate.year, _workDate.month, _workDate.day, _end.hour, _end.minute);
    final duration = DateTimeUtils.calculateDurationInSeconds(start, end);

    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'Nova atividade' : 'Editar atividade')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _projectId,
              decoration: const InputDecoration(labelText: 'Projeto'),
              items: projects
                  .map((project) => DropdownMenuItem<int>(value: project.id, child: Text(project.name)))
                  .toList(),
              validator: (value) => value == null ? 'Selecione um projeto' : null,
              onChanged: (value) => setState(() => _projectId = value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Titulo'),
              validator: (value) => value == null || value.isEmpty ? 'Informe o titulo' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descricao'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Data de trabalho'),
              subtitle: Text(DateTimeUtils.formatDate(_workDate)),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  initialDate: _workDate,
                );
                if (picked != null) setState(() => _workDate = picked);
              },
            ),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Inicio'),
                    subtitle: Text(_start.format(context)),
                    onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: _start);
                      if (picked != null) setState(() => _start = picked);
                    },
                  ),
                ),
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Fim'),
                    subtitle: Text(_end.format(context)),
                    onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: _end);
                      if (picked != null) setState(() => _end = picked);
                    },
                  ),
                ),
              ],
            ),
            Card(
              child: ListTile(
                title: const Text('Duracao calculada'),
                subtitle: Text('$duration segundos'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _urlController,
              decoration: const InputDecoration(labelText: 'URL opcional'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                if (!end.isAfter(start)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('O horario final deve ser maior que o inicial.')),
                  );
                  return;
                }
                final project = projects.firstWhere((item) => item.id == _projectId);
                final input = WorkLogUpsertInput(
                  localId: widget.initial?.localId,
                  remoteId: widget.initial?.remoteId,
                  projectId: project.id,
                  projectName: project.name,
                  title: _titleController.text.trim(),
                  description: _descriptionController.text.trim().isEmpty
                      ? null
                      : _descriptionController.text.trim(),
                  workDate: _workDate,
                  startedAt: start,
                  endedAt: end,
                  durationSeconds: duration,
                  url: _urlController.text.trim().isEmpty ? null : _urlController.text.trim(),
                );
                await ref.read(workLogsControllerProvider.notifier).save(input);
                if (context.mounted) context.pop();
              },
              child: const Text('Salvar atividade'),
            ),
          ],
        ),
      ),
    );
  }
}
