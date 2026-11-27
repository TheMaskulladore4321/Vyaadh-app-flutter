import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vyaadh/routes/app_router.dart';
import 'package:vyaadh/services/api_client.dart';
import 'package:vyaadh/services/auth_service.dart';

const iconAsset = 'assets/images/vyaadh_logo.svg';

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    ApiClient.instance.initialize();
    _restore();
  }

  Future<void> _restore() async {
    await Future.delayed(const Duration(seconds: 1));

    try {
      final restored = await AuthService.instance.restoreSession();

      if (!mounted) return;

      if (restored) {
        AppRouter.goToHome(
          context,
          isWorker: AuthService.instance.isWorker,
        );
      } else {
        AppRouter.goToAuth(context);
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to connect. Please try again.'),
        ),
      );

      AppRouter.goToAuth(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(child: SvgPicture.asset(iconAsset, width: 80, height: 80)),
    );
  }
}
