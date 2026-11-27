import 'package:material_ui/material_ui.dart';

import '../views/auth.dart';
import '../views/client_home_screen.dart';
import '../views/worker_home_screen.dart';
import '../views/profile_screen.dart';
import '../views/new_task_screen.dart';
import '../views/available_tasks_screen.dart';
import '../views/task_details_screen.dart';
import '../models/task.dart';
import '../services/auth_service.dart';

class AppRouter {
  static void goToAuth(BuildContext context) {
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
  }

  static void goToHome(BuildContext context, {required bool isWorker}) {
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => isWorker ? const WorkerHomeScreen() : const ClientHomeScreen()),
      (_) => false);
  }

  static void goToProfile(BuildContext context, {required bool isWorker}) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(isWorker: isWorker)));
  }

  static Future<void> signOut(BuildContext context) async {
    await AuthService.instance.signOut();
    if (!context.mounted) return;
    goToAuth(context);
  }

  static void goToNewTask(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const NewTaskScreen()));
  }

  static void goToAvailableTasks(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AvailableTasksScreen()));
  }

  static void goToTaskDetails(BuildContext context, {required Task task, required bool isWorker}) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task, isWorker: isWorker)));
  }
}
