import 'package:material_ui/material_ui.dart';

import '../controllers/task_controller.dart';
import '../services/auth_service.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();
  final durationController = TextEditingController();

  String? selectedProfession;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool submitting = false;

  static const professions = [
    'Electrician',
    'Plumber',
    'Carpenter',
    'Painter',
    'Cleaner',
    'Mechanic',
    'Other',
  ];

  @override
  void dispose() {
    descriptionController.dispose();
    locationController.dispose();
    durationController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (date != null && mounted) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (time != null && mounted) {
      setState(() => selectedTime = time);
    }
  }

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> submitTask() async {
    if (submitting || !_formKey.currentState!.validate()) return;

    if (selectedProfession == null ||
        selectedDate == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete the category, date and time.')),
      );
      return;
    }

    final scheduledAt = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    if (!scheduledAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a future date and time.')),
      );
      return;
    }

    final durationHours = double.parse(durationController.text.trim());
    final taskDuration = Duration(minutes: (durationHours * 60).round());

    setState(() => submitting = true);
    try {
      final created = await TaskController.instance.createTask(
        // The controller derives ownership from the authenticated session.
        clientId: AuthService.instance.userId ?? '',
        dateTime: scheduledAt,
        location: locationController.text.trim(),
        description: descriptionController.text.trim(),
        profession: selectedProfession!,
        duration: taskDuration,
      );

      if (!mounted) return;
      if (created == null) {
        final message = TaskController.instance.error ??
            'Could not post the task. Please try again.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your task has been posted.')),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post a New Task')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tell us what you need.',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Give workers the details they need to understand your task.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 28),
                      _FormSectionTitle(
                        number: '1',
                        title: 'Task details',
                        subtitle: 'What kind of help are you looking for?',
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedProfession,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Profession / Category',
                          prefixIcon: Icon(Icons.work_outline),
                        ),
                        items: professions
                            .map((profession) => DropdownMenuItem(
                                  value: profession,
                                  child: Text(profession),
                                ))
                            .toList(),
                        onChanged: submitting
                            ? null
                            : (value) => setState(
                                  () => selectedProfession = value,
                                ),
                        validator: (value) =>
                            value == null ? 'Select a category' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descriptionController,
                        enabled: !submitting,
                        minLines: 3,
                        maxLines: 5,
                        maxLength: 1000,
                        decoration: const InputDecoration(
                          labelText: 'Task Description',
                          hintText: 'Describe the work, requirements and any useful details...',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) return 'Describe the task';
                          if (text.length < 10) {
                            return 'Please provide a little more detail';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      _FormSectionTitle(
                        number: '2',
                        title: 'Schedule and duration',
                        subtitle: 'When should the work take place?',
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _PickerTile(
                              icon: Icons.calendar_today_outlined,
                              label: 'Date',
                              value: selectedDate == null
                                  ? 'Choose date'
                                  : _dateLabel(selectedDate!),
                              onTap: submitting ? null : pickDate,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _PickerTile(
                              icon: Icons.access_time_rounded,
                              label: 'Start time',
                              value: selectedTime == null
                                  ? 'Choose time'
                                  : selectedTime!.format(context),
                              onTap: submitting ? null : pickTime,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: durationController,
                        enabled: !submitting,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Expected Duration (hours)',
                          hintText: 'e.g. 2 or 1.5',
                          prefixIcon: Icon(Icons.hourglass_bottom),
                        ),
                        validator: (value) {
                          final hours = double.tryParse(value?.trim() ?? '');
                          if (hours == null || !hours.isFinite || hours <= 0) {
                            return 'Enter a valid duration greater than zero';
                          }
                          if (hours > 168) {
                            return 'Duration cannot exceed 168 hours';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      _FormSectionTitle(
                        number: '3',
                        title: 'Location',
                        subtitle: 'Where should the work be done?',
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: locationController,
                        enabled: !submitting,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Task Location',
                          hintText: 'Enter an address or a recognizable area',
                          prefixIcon: Icon(Icons.location_on_outlined),
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) return 'Enter the task location';
                          if (text.length < 3) return 'Enter a more specific location';
                          return null;
                        },
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton.icon(
                        onPressed: submitting ? null : submitTask,
                        icon: submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: Text(
                          submitting ? 'Posting task...' : 'Post Task',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'You can review the task from your home screen after posting.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;

  const _FormSectionTitle({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: TextStyle(color: primary, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          enabled: onTap != null,
        ),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: onTap == null ? Colors.grey : primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
