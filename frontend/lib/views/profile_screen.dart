import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  final bool isWorker;

  const ProfileScreen({super.key, required this.isWorker});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final service = ProfileService();

  final name = TextEditingController();
  final phone = TextEditingController();
  final location = TextEditingController();
  final profession = TextEditingController();
  final experience = TextEditingController();

  bool editing = false;
  bool loading = true;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    location.dispose();
    profession.dispose();
    experience.dispose();
    super.dispose();
  }

  String errorText(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['error'] is String) {
        return data['error'] as String;
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return 'Could not reach the server. Check your connection and try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> load() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final result = await service.getProfile();
      final user = Map<String, dynamic>.from(result['user'] as Map);
      final worker = result['workerProfile'] == null
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(result['workerProfile'] as Map);

      name.text = user['name']?.toString() ?? '';
      phone.text = user['phoneNumber']?.toString() ?? '';
      location.text = user['location']?.toString() ?? '';
      profession.text = worker['profession']?.toString() ?? '';
      experience.text = worker['experience']?.toString() ?? '';

      AuthService.instance.updateCachedUser(user);
    } catch (e) {
      error = errorText(e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void cancelEditing() {
    FocusScope.of(context).unfocus();
    // Reload the persisted values so cancelled edits cannot remain in the form.
    setState(() => editing = false);
    load();
  }

  Future<void> save() async {
    FocusScope.of(context).unfocus();
    if (saving || !formKey.currentState!.validate()) return;

    setState(() => saving = true);
    try {
      final result = await service.updateProfile(
        name: name.text.trim(),
        location: location.text.trim(),
        profession: widget.isWorker ? profession.text.trim() : null,
        experience: widget.isWorker ? int.parse(experience.text.trim()) : null,
      );

      final user = Map<String, dynamic>.from(result['user'] as Map);
      AuthService.instance.updateCachedUser(user);

      if (!mounted) return;
      setState(() => editing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorText(e))),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget field(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType type = TextInputType.text,
    bool fixed = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        readOnly: !editing || fixed,
        keyboardType: type,
        validator: validator,
        textCapitalization: type == TextInputType.text
            ? TextCapitalization.words
            : TextCapitalization.none,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: !editing || fixed,
        ),
      ),
    );
  }

  Widget profileContent() {
    final theme = Theme.of(context);
    final roleLabel = widget.isWorker ? 'WORKER ACCOUNT' : 'CLIENT ACCOUNT';

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.person_outline,
                size: 44,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              name.text.isEmpty ? 'Your profile' : name.text,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              roleLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: 1.2,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 28),
          sectionTitle(
            'Personal information',
            'Your basic account details.',
          ),
          field(
            'Full name',
            name,
            Icons.person_outline,
            validator: (value) => value == null || value.trim().length < 2
                ? 'Enter a name with at least 2 characters'
                : null,
          ),
          field(
            'Phone number',
            phone,
            Icons.phone_outlined,
            type: TextInputType.phone,
            fixed: true,
          ),
          field(
            'Location',
            location,
            Icons.location_on_outlined,
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Enter your location' : null,
          ),
          if (widget.isWorker) ...[
            const SizedBox(height: 8),
            sectionTitle(
              'Professional information',
              'Help clients understand the work you offer.',
            ),
            field(
              'Profession',
              profession,
              Icons.work_outline,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your profession'
                  : null,
            ),
            field(
              'Experience (years)',
              experience,
              Icons.timeline_outlined,
              type: TextInputType.number,
              validator: (value) {
                final years = int.tryParse(value?.trim() ?? '');
                return years == null || years < 0
                    ? 'Enter a valid number of years'
                    : null;
              },
            ),
          ],
          const SizedBox(height: 12),
          if (!editing)
            ElevatedButton.icon(
              onPressed: () => setState(() => editing = true),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit profile'),
            )
          else ...[
            ElevatedButton.icon(
              onPressed: saving ? null : save,
              icon: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(saving ? 'Saving...' : 'Save changes'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: saving ? null : cancelEditing,
              child: const Text('Cancel'),
            ),
          ],
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: saving ? null : () => AppRouter.signOut(context),
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_outlined,
                            size: 42,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(error!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: load,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                        child: profileContent(),
                      ),
                    ),
                  ),
      ),
    );
  }
}
