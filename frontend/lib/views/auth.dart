import 'package:material_ui/material_ui.dart';
import 'package:vyaadh/routes/app_router.dart';
import 'package:vyaadh/services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isSignUp = false;
  bool isWorker = false;
  bool obscurePassword = true;
  bool isSubmitting = false;

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final professionController = TextEditingController();
  final experienceController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    professionController.dispose();
    experienceController.dispose();
    super.dispose();
  }

  void toggleMode() {
    setState(() => isSignUp = !isSignUp);
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isSubmitting = true);
    try {
      if (isSignUp) {
        await AuthService.instance.register(
          name: nameController.text,
          phoneNumber: phoneController.text,
          password: passwordController.text,
          isWorker: isWorker,
          profession: isWorker ? professionController.text : null,
          experience: isWorker ? int.tryParse(experienceController.text) ?? 0 : null,
        );
      } else {
        await AuthService.instance.login(
          phoneNumber: phoneController.text,
          password: passwordController.text,
        );
      }
      if (!mounted) return;
      AppRouter.goToHome(context, isWorker: AuthService.instance.isWorker);
    } catch (e) {
      if (!mounted) return;
      String message = 'Could not authenticate. Please try again.';
      try {
        final dynamic error = e;
        final data = error.response?.data;
        if (data is Map && data['error'] is String) message = data['error'] as String;
      } catch (_) {
        if (e is FormatException) message = e.message;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 25),
                Icon(Icons.handyman_outlined, size: 65, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 20),
                Text(isSignUp ? 'Create Account' : 'Welcome Back',
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(isSignUp ? 'Join Vyaadh today' : 'Sign in to continue to Vyaadh',
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 35),
                if (isSignUp) ...[
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                    validator: (v) => v == null || v.trim().length < 2 ? 'Enter your name' : null,
                  ),
                  const SizedBox(height: 18),
                ],
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined), hintText: '10-digit Indian number'),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    return digits.length < 10 || digits.length > 15 ? 'Enter a valid phone number' : null;
                  },
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => obscurePassword = !obscurePassword),
                    ),
                  ),
                  validator: (v) => v == null || v.length < 8 ? 'Password must be at least 8 characters' : null,
                ),
                if (isSignUp) ...[
                  const SizedBox(height: 25),
                  Text('I am a:', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Client'), icon: Icon(Icons.person_outline)),
                      ButtonSegment(value: true, label: Text('Worker'), icon: Icon(Icons.work_outline)),
                    ],
                    selected: {isWorker},
                    onSelectionChanged: (selection) => setState(() => isWorker = selection.first),
                  ),
                  if (isWorker) ...[
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: professionController,
                      decoration: const InputDecoration(labelText: 'Profession', prefixIcon: Icon(Icons.build_outlined)),
                      validator: (v) => isWorker && (v == null || v.trim().isEmpty) ? 'Enter your profession' : null,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: experienceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Experience (years)', prefixIcon: Icon(Icons.timeline)),
                    ),
                  ],
                ],
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: isSubmitting ? null : submit,
                  child: isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(isSignUp ? 'Create Account' : 'Sign In'),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(isSignUp ? 'Already have an account? ' : "Don't have an account? "),
                    TextButton(onPressed: isSubmitting ? null : toggleMode, child: Text(isSignUp ? 'Sign In' : 'Sign Up')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
