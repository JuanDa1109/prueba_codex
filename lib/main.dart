import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'controllers/session_controller.dart';
import 'screens/appointment_home.dart';
import 'screens/onboarding_screen.dart';
import 'screens/sign_in_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sessionController = SessionController();
  await sessionController.initialize();
  await sessionController.loadOnboardingState();

  runApp(AgendaApp(sessionController: sessionController));
}

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key, required this.sessionController});

  final SessionController sessionController;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: sessionController,
      child: MaterialApp(
        title: 'Agenda negocios',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5E60CE)),
          useMaterial3: true,
        ),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: const [
          Locale('es'),
          Locale('en'),
        ],
        home: const SessionGate(),
      ),
    );
  }
}

class SessionGate extends StatelessWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionController>(
      builder: (context, controller, _) {
        if (!controller.isReady) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (controller.initializationError != null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      controller.initializationError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: controller.retryInitialization,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    )
                  ],
                ),
              ),
            ),
          );
        }

        if (!controller.onboardingCompleted) {
          return OnboardingScreen(
            onFinish: () async {
              await controller.completeOnboarding();
            },
          );
        }

        if (!controller.isSignedIn) {
          return SignInScreen(
            isLoading: controller.isLoading,
            error: controller.errorMessage,
            onSignIn: () => controller.signInWithGoogle(),
          );
        }

        return AppointmentHome(
          controller: controller,
        );
      },
    );
  }
}
