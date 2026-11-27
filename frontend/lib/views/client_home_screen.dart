import 'package:material_ui/material_ui.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../routes/app_router.dart';
import '../widgets/task_card.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  // Kept for compatibility; TaskController uses the authenticated user ID.
  static const String clientId = '00000000-0000-4000-8000-000000000001';

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  @override
  void initState() {
    super.initState();
    TaskController.instance.loadTasksForClient(ClientHomeScreen.clientId);
  }

  Future<void> _refresh() => TaskController.instance.refreshMyTasks();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vyaadh'),
        actions: [
          IconButton(
            onPressed: () => AppRouter.goToProfile(context, isWorker: false),
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Profile',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: TaskController.instance,
          builder: (context, child) {
            final controller = TaskController.instance;
            final tasks = controller.tasksForClient(ClientHomeScreen.clientId);

            return RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _WelcomePanel(
                            title: 'Hello, there!',
                            subtitle: 'What do you need help with today?',
                            icon: Icons.handshake_outlined,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => AppRouter.goToNewTask(context),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Post a New Task'),
                            ),
                          ),
                          const SizedBox(height: 32),
                          _SectionHeading(
                            title: 'Your Tasks',
                            count: tasks.length,
                          ),
                          const SizedBox(height: 14),
                          _taskContent(
                            context,
                            controller: controller,
                            tasks: tasks,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _taskContent(
    BuildContext context, {
    required TaskController controller,
    required List<Task> tasks,
  }) {
    if (controller.isLoadingMyTasks && tasks.isEmpty) {
      return const _LoadingState();
    }
    if (controller.myTasksError != null && tasks.isEmpty) {
      return _ErrorState(
        message: controller.myTasksError!,
        onRetry: _refresh,
      );
    }
    if (tasks.isEmpty) {
      return const _EmptyState(
        icon: Icons.assignment_outlined,
        title: 'No tasks posted yet',
        message: 'Your posted tasks will appear here.',
      );
    }

    return Column(
      children: [
        if (controller.myTasksError != null)
          _InlineError(message: controller.myTasksError!, onRetry: _refresh),
        if (controller.isLoadingMyTasks)
          const LinearProgressIndicator(minHeight: 2),
        ...tasks.map(
          (task) => TaskCard(
            task: task,
            onTap: () => AppRouter.goToTaskDetails(
              context,
              task: task,
              isWorker: false,
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _WelcomePanel({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 7),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(icon, size: 38, color: primary),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeading({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(width: 9),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 42),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: Colors.grey.shade500),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.cloud_off_outlined, size: 38, color: Colors.grey.shade500),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => onRetry(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _InlineError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          TextButton(onPressed: () => onRetry(), child: const Text('Retry')),
        ],
      ),
    );
  }
}
