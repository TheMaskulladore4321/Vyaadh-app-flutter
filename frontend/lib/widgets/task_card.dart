import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final bool showDuration;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    this.showDuration = false,
  });

  String _dateLabel() {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour = task.dateTime.hour % 12 == 0 ? 12 : task.dateTime.hour % 12;
    final minute = task.dateTime.minute.toString().padLeft(2, '0');
    final period = task.dateTime.hour >= 12 ? 'PM' : 'AM';
    return '${task.dateTime.day} ${months[task.dateTime.month - 1]} '
        '${task.dateTime.year}  ·  $hour:$minute $period';
  }

  String _durationLabel() {
    final hours = task.duration.inHours;
    final minutes = task.duration.inMinutes % 60;
    if (minutes == 0) return '$hours ${hours == 1 ? 'hour' : 'hours'}';
    if (hours == 0) return '$minutes min';
    return '$hours h $minutes min';
  }

  String get _statusLabel => switch (task.status) {
    TaskStatus.open => 'Open',
    TaskStatus.allotted => 'Allotted',
    TaskStatus.done => 'Completed',
  };

  Color _statusColor(BuildContext context) => switch (task.status) {
    TaskStatus.open => Theme.of(context).colorScheme.primary,
    TaskStatus.allotted => Colors.orange.shade800,
    TaskStatus.done => Colors.green.shade800,
  };

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall?.color ??
        Colors.grey.shade700;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      task.profession,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(context).withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusLabel,
                      style: TextStyle(
                        color: _statusColor(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _InfoLine(
                icon: Icons.calendar_today_outlined,
                text: _dateLabel(),
                color: muted,
              ),
              const SizedBox(height: 7),
              _InfoLine(
                icon: Icons.location_on_outlined,
                text: task.location,
                color: muted,
              ),
              if (showDuration) ...[
                const SizedBox(height: 7),
                _InfoLine(
                  icon: Icons.schedule_outlined,
                  text: _durationLabel(),
                  color: muted,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'View details',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
