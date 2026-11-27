import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/locale_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      final isLoggedIn = AuthService.instance.currentUserId != null;
      context.go(isLoggedIn ? '/profile' : '/language');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 220,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              const Text(
                'Scan. Report. Reunite.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: FoundlyColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final currentCode = LocaleService.instance.locale.languageCode;
        return Scaffold(
          backgroundColor: FoundlyColors.ice,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 54,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Choose your language',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'You can change it anytime in Profile.',
                    style: TextStyle(
                      fontSize: 13,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _LanguageOptionCard(
                    badge: 'ع',
                    title: 'العربية',
                    subtitle: 'Arabic · RTL layout',
                    selected: currentCode == 'ar',
                    onTap: () => LocaleService.instance.setLocale('ar'),
                  ),
                  const SizedBox(height: 12),
                  _LanguageOptionCard(
                    badge: 'FR',
                    title: 'Français',
                    subtitle: 'French · LTR',
                    selected: currentCode == 'fr',
                    onTap: () => LocaleService.instance.setLocale('fr'),
                  ),
                  const SizedBox(height: 12),
                  _LanguageOptionCard(
                    badge: 'EN',
                    title: 'English',
                    subtitle: 'English · LTR',
                    selected: currentCode == 'en',
                    onTap: () => LocaleService.instance.setLocale('en'),
                  ),
                  const Spacer(),
                  AppButton(
                    label: 'Continue  >',
                    onPressed: () => context.go('/login'),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? FoundlyColors.mist : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? FoundlyColors.electric : FoundlyColors.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected ? FoundlyColors.electric : FoundlyColors.ice,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                badge,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: selected ? Colors.white : FoundlyColors.midnight,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? FoundlyColors.electric : FoundlyColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }
}
