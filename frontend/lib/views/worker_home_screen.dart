import 'package:material_ui/material_ui.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../routes/app_router.dart';
import '../widgets/task_card.dart';

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});

  // Kept for compatibility; TaskController uses the authenticated user ID.
  static const String workerId = '00000000-0000-4000-8000-000000000002';

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  @override
  void initState() {
    super.initState();
    TaskController.instance.loadTasksForWorker(WorkerHomeScreen.workerId);
  }

  Future<void> _refresh() => TaskController.instance.refreshMyTasks();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vyaadh'),
        actions: [
          IconButton(
            onPressed: () => AppRouter.goToProfile(context, isWorker: true),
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
            final tasks = controller.tasksForWorker(WorkerHomeScreen.workerId);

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
                            title: 'Welcome!',
                            subtitle: 'Find work that fits your skills.',
                            icon: Icons.handyman_outlined,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  AppRouter.goToAvailableTasks(context),
                              icon: const Icon(Icons.search_rounded),
                              label: const Text('Find Available Tasks'),
                            ),
                          ),
                          const SizedBox(height: 32),
                          _SectionHeading(title: 'Your Tasks', count: tasks.length),
                          const SizedBox(height: 14),
                          _taskContent(controller, tasks, context),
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
    TaskController controller,
    List<Task> tasks,
    BuildContext context,
  ) {
    if (controller.isLoadingMyTasks && tasks.isEmpty) {
      return const _LoadingState();
    }
    if (controller.myTasksError != null && tasks.isEmpty) {
      return _ErrorState(message: controller.myTasksError!, onRetry: _refresh);
    }
    if (tasks.isEmpty) {
      return const _EmptyState(
        icon: Icons.work_outline_rounded,
        title: 'No active tasks',
        message: 'Tasks you accept will show up here.',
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
            showDuration: true,
            onTap: () => AppRouter.goToTaskDetails(
              context,
              task: task,
              isWorker: true,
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
          child: Text('$count', style: Theme.of(context).textTheme.labelMedium),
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
