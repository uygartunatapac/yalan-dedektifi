import 'package:flutter/material.dart';

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/ad_service.dart';
import '../../services/game_progress_service.dart';
import '../../services/initialization_service.dart';
import '../widgets/onboarding_screen.dart';
import 'character_selection_screen.dart';


/// Uygulama açılış ekranı.
/// Tüm servisleri başlatırken şık bir yükleme animasyonu gösterir.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  String? _statusMessage;
  double _progress = 0.0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    // Logo giriş animasyonu
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // Neon parlama pulse animasyonu
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Animasyonu başlat
    _logoController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _statusMessage ??= AppLocalizations.of(context).initializing;
      _initializeApp();
    }
  }

  Future<void> _initializeApp() async {
    final l10n = AppLocalizations.of(context);

    // Logo animasyonunun tamamlanmasını bekle
    await Future.delayed(const Duration(milliseconds: 800));

    await InitializationService.initialize(
      messages: InitMessages(
        initSound: l10n.initSound,
        initAds: l10n.initAds,
        initGemini: l10n.initGemini,
        initGeminiConnected: l10n.initGeminiConnected,
        initDemoMode: l10n.initDemoMode,
        initReady: l10n.initReady,
      ),
      onProgress: (message, progress) {
        if (mounted) {
          setState(() {
            _statusMessage = message;
            _progress = progress;
          });
        }
      },
    );

    if (!mounted) return;

    // GDPR/Reklam onayı henüz sorulmadıysa göster
    if (!AdService.instance.consentAsked) {
      await _showConsentDialog();
    }

    if (!mounted) return;

    // İlk kez kullanım: onboarding göster, değilse doğrudan ana ekrana git
    final showOnboarding = !GameProgressService.instance.tutorialShown;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            showOnboarding
                ? OnboardingScreen(
                    onComplete: () {
                      GameProgressService.instance.setTutorialShown();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                            builder: (_) => const CharacterSelectionScreen()),
                      );
                    },
                  )
                : const CharacterSelectionScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _showConsentDialog() async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.privacy_tip_rounded,
                color: AppTheme.policeBlue, size: 24),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.consentTitle)),
          ],
        ),
        content: Text(l10n.consentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.consentDecline,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.policeBlue,
            ),
            child: Text(l10n.consentAccept),
          ),
        ],
      ),
    );

    await AdService.instance.setConsentStatus(result == true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navyBlack,
      body: Stack(
        children: [
          // Arka plan gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    Color(0xFF161B22),
                    AppTheme.navyBlack,
                  ],
                ),
              ),
            ),
          ),

          // Neon glow efekti
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.5,
                      colors: [
                        AppTheme.policeBlue
                            .withValues(alpha: _pulseAnimation.value * 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Ana içerik
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // Logo
                FadeTransition(
                  opacity: _logoOpacity,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Column(
                      children: [
                        // Büyük emoji logo
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [
                                Color(0xFF1C2333),
                                AppTheme.navyBlack,
                              ],
                            ),
                            border: Border.all(
                              color: AppTheme.policeBlue.withValues(alpha: 0.4),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.policeBlue
                                    .withValues(alpha: 0.2),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              '🔍',
                              style: TextStyle(fontSize: 56),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Uygulama adı
                        Text(
                          AppLocalizations.of(context).appTitle.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Alt başlık
                        Text(
                          AppLocalizations.of(context).aiDrivenMystery,
                          style: TextStyle(
                            color: AppTheme.policeBlue.withValues(alpha: 0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // İlerleme çubuğu ve durum mesajı
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Column(
                    children: [
                      // İlerleme çubuğu
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _progress),
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                          builder: (context, value, _) {
                            return LinearProgressIndicator(
                              value: value,
                              minHeight: 3,
                              backgroundColor:
                                  const Color(0xFF2D333B).withValues(alpha: 0.5),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.policeBlue.withValues(alpha: 0.8),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Durum mesajı
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          _statusMessage ?? '',
                          key: ValueKey(_statusMessage),
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 1),

                // Versiyon numarası
                Text(
                  'v${ApiConstants.appVersion}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
