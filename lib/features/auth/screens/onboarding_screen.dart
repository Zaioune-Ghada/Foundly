import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/language_cubit.dart';
import '../../../core/theme/app_colors.dart';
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
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      final isLoggedIn = AuthService.instance.currentUserId != null;
      context.go(isLoggedIn ? '/community' : '/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFD9ECFF),
              Color(0xFFF4F8FE),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
            child: Column(
              children: [
                const Spacer(),
                Align(
                  alignment: Alignment.center,
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 230,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  S.t('tagline'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: FoundlyColors.mutedText,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 96,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      value: 0.45,
                      minHeight: 4,
                      backgroundColor: FoundlyColors.border,
                      color: FoundlyColors.electric,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(
      AuthService.instance.currentUserId != null ? '/community' : '/login',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      bloc: LanguageCubit.instance,
      builder: (context, state) {
        final currentCode = state.code;
        return Scaffold(
          backgroundColor: FoundlyColors.ice,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => _back(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: FoundlyColors.mist,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: FoundlyColors.midnight,
                            size: 22,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: FoundlyColors.mist,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.language,
                          color: FoundlyColors.electric,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    S.t('choose_lang'),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    S.t('change_anytime'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _LanguageOptionCard(
                    badge: 'ع',
                    title: 'العربية',
                    subtitle: S.t('lang_ar_sub'),
                    selected: currentCode == 'ar',
                    onTap: () => LanguageCubit.instance.select('ar'),
                  ),
                  const SizedBox(height: 12),
                  _LanguageOptionCard(
                    badge: 'FR',
                    title: 'Français',
                    subtitle: S.t('lang_fr_sub'),
                    selected: currentCode == 'fr',
                    onTap: () => LanguageCubit.instance.select('fr'),
                  ),
                  const SizedBox(height: 12),
                  _LanguageOptionCard(
                    badge: 'EN',
                    title: 'English',
                    subtitle: S.t('lang_en_sub'),
                    selected: currentCode == 'en',
                    onTap: () => LanguageCubit.instance.select('en'),
                  ),
                  const Spacer(),
                  const SizedBox(height: 8),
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
          color: selected ? FoundlyColors.mist.withValues(alpha: 0.65) : Colors.white,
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
                color: selected ? FoundlyColors.mist : FoundlyColors.ice,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: FoundlyColors.border),
              ),
              alignment: Alignment.center,
              child: Text(
                badge,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: selected ? FoundlyColors.electric : FoundlyColors.midnight,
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
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected ? FoundlyColors.electric : FoundlyColors.border,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
