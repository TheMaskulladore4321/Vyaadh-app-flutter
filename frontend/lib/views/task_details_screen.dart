import 'package:material_ui/material_ui.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../services/auth_service.dart';

class TaskDetailsScreen extends StatefulWidget {
  final Task task;
  final bool isWorker;

  const TaskDetailsScreen({
    super.key,
    required this.task,
    required this.isWorker,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late Task task;
  bool actionInProgress = false;

  @override
  void initState() {
    super.initState();
    task = widget.task;
  }

  String get statusLabel => switch (task.status) {
    TaskStatus.open => 'Open',
    TaskStatus.allotted => 'Allotted',
    TaskStatus.done => 'Completed',
  };

  Color statusColor(BuildContext context) => switch (task.status) {
    TaskStatus.open => Theme.of(context).colorScheme.primary,
    TaskStatus.allotted => Colors.orange.shade800,
    TaskStatus.done => Colors.green.shade800,
  };

  String get dateLabel {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${task.dateTime.day} ${months[task.dateTime.month - 1]} '
        '${task.dateTime.year}';
  }

  String timeLabel(BuildContext context) =>
      TimeOfDay.fromDateTime(task.dateTime).format(context);

  String get durationLabel {
    final hours = task.duration.inHours;
    final minutes = task.duration.inMinutes % 60;
    if (minutes == 0) return '$hours ${hours == 1 ? 'hour' : 'hours'}';
    if (hours == 0) return '$minutes minutes';
    return '$hours h $minutes min';
  }

  Future<bool> confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> acceptTask() async {
    final confirmed = await confirmAction(
      title: 'Accept this task?',
      message: 'This task will be assigned to you. You can mark it as completed once the work is finished.',
      confirmLabel: 'Accept task',
    );
    if (!confirmed || !mounted || actionInProgress) return;

    final workerId = AuthService.instance.userId;
    if (workerId == null || workerId.isEmpty) {
      showMessage('Your session could not be verified. Please sign in again.');
      return;
    }

    setState(() => actionInProgress = true);
    final success = await TaskController.instance.acceptTask(
      task.taskId,
      workerId,
    );

    if (!mounted) return;
    setState(() {
      actionInProgress = false;
      if (success) {
        task = task.copyWith(
          workerId: workerId,
          status: TaskStatus.allotted,
        );
      }
    });

    if (!success) {
      showMessage(
        TaskController.instance.error ??
            'This task could not be accepted. It may have already been taken.',
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task accepted successfully.')),
    );
    // Return to the available-task list; the controller has removed this task.
    Navigator.pop(context);
  }

  Future<void> completeTask() async {
    final confirmed = await confirmAction(
      title: 'Mark task as completed?',
      message: 'Only mark this task as completed once you have finished the work.',
      confirmLabel: 'Mark completed',
    );
    if (!confirmed || !mounted || actionInProgress) return;

    final workerId = AuthService.instance.userId;
    if (workerId == null || workerId.isEmpty) {
      showMessage('Your session could not be verified. Please sign in again.');
      return;
    }

    setState(() => actionInProgress = true);
    final success = await TaskController.instance.completeTask(
      task.taskId,
      workerId,
    );

    if (!mounted) return;
    setState(() {
      actionInProgress = false;
      if (success) {
        task = task.copyWith(status: TaskStatus.done);
      }
    });

    if (!success) {
      showMessage(
        TaskController.instance.error ??
            'Could not mark this task as completed. Please try again.',
      );
      return;
    }

    showMessage('Task marked as completed.');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canAccept = widget.isWorker && task.status == TaskStatus.open;
    final canComplete = widget.isWorker &&
        task.status == TaskStatus.allotted &&
        task.workerId == AuthService.instance.userId;

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            task.profession,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _StatusChip(
                          label: statusLabel,
                          color: statusColor(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Task #${task.taskId.length > 8 ? task.taskId.substring(0, 8) : task.taskId}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _SectionCard(
                      title: 'Description',
                      icon: Icons.description_outlined,
                      child: Text(
                        task.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Task information',
                      icon: Icons.info_outline_rounded,
                      child: Column(
                        children: [
                          _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Date',
                            value: dateLabel,
                          ),
                          _DetailRow(
                            icon: Icons.access_time_rounded,
                            label: 'Start time',
                            value: timeLabel(context),
                          ),
                          _DetailRow(
                            icon: Icons.hourglass_bottom_rounded,
                            label: 'Duration',
                            value: durationLabel,
                          ),
                          _DetailRow(
                            icon: Icons.location_on_outlined,
                            label: 'Location',
                            value: task.location,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (canAccept)
                      ElevatedButton.icon(
                        onPressed: actionInProgress ? null : acceptTask,
                        icon: actionInProgress
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(
                          actionInProgress ? 'Accepting...' : 'Accept Task',
                        ),
                      ),
                    if (canComplete)
                      ElevatedButton.icon(
                        onPressed: actionInProgress ? null : completeTask,
                        icon: actionInProgress
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.task_alt_rounded),
                        label: Text(
                          actionInProgress
                              ? 'Updating...'
                              : 'Mark as Completed',
                        ),
                      ),
                    if (widget.isWorker &&
                        task.status == TaskStatus.allotted &&
                        !canComplete)
                      const _InfoNotice(
                        icon: Icons.lock_outline,
                        message: 'This task has already been assigned to another worker.',
                      ),
                    if (task.status == TaskStatus.done)
                      const _InfoNotice(
                        icon: Icons.check_circle_outline,
                        message: 'This task has been completed.',
                      ),
                    if (!widget.isWorker && task.status == TaskStatus.allotted)
                      const _InfoNotice(
                        icon: Icons.person_outline,
                        message: 'A worker has accepted this task.',
                      ),
                    if (!widget.isWorker && task.status == TaskStatus.open)
                      const _InfoNotice(
                        icon: Icons.hourglass_empty_rounded,
                        message: 'This task is waiting for a worker to accept it.',
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'Task details are provided by the client. Confirm any practical arrangements directly before work begins.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 9),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 11),
          SizedBox(
            width: 94,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoNotice extends StatelessWidget {
  final IconData icon;
  final String message;

  const _InfoNotice({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Colors.grey.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
