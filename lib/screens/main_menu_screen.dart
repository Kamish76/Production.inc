import 'dart:io' show Platform;
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  /// Permanent Discord community invite URL
  static const String discordInviteUrl = 'https://discord.gg/7yH3jgMnhf';

  /// Launch Discord via Android OS Intent, preserving 100% offline gameplay integrity
  static Future<void> launchDiscordIntent({
    BuildContext? context,
    String url = discordInviteUrl,
    Future<void> Function(AndroidIntent intent)? customLauncher,
  }) async {
    try {
      if (customLauncher != null || (!kIsWeb && Platform.isAndroid)) {
        final intent = AndroidIntent(
          action: 'android.intent.action.VIEW',
          data: url,
        );
        if (customLauncher != null) {
          await customLauncher(intent);
        } else {
          await intent.launch();
        }
      } else {
        if (context != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Join Discord Community: $url'),
              backgroundColor: const Color(0xFF5865F2),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open Discord. Community link: $url'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    // Top spacer
                    const Spacer(flex: 2),

                    // Version pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.amber.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Text(
                        'INDUSTRIAL EDITION • v3.0',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: Color(0xFFFBBF24),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Game Title
                    const Text(
                      'Production.INC',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Buy • Build • Sell • Automate',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFFCBD5E1),
                        letterSpacing: 0.4,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    // Middle spacer
                    const Spacer(flex: 2),

                    // Menu buttons
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [
                          // Primary CTA
                          _buildPrimaryButton(
                            context,
                            'Start Game',
                            Icons.play_arrow_rounded,
                            () => context.go('/game'),
                          ),
                          const SizedBox(height: 14),

                          // Secondary actions (quieter, cohesive hierarchy)
                          _buildSecondaryButton(
                            context,
                            'Join Discord Community',
                            Icons.forum_outlined,
                            () => launchDiscordIntent(context: context),
                            accentColor: const Color(0xFF818CF8),
                          ),
                          const SizedBox(height: 12),

                          _buildSecondaryButton(
                            context,
                            'Instructions',
                            Icons.help_outline,
                            () => _showInstructionsDialog(context),
                            accentColor: const Color(0xFF60A5FA),
                          ),
                          const SizedBox(height: 12),

                          _buildSecondaryButton(
                            context,
                            'About',
                            Icons.info_outline,
                            () => _showAboutDialog(context),
                            accentColor: const Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                    ),

                    // Bottom spacer
                    const Spacer(flex: 3),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(
    BuildContext context,
    String text,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 26),
        label: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEA580C),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.45),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(
    BuildContext context,
    String text,
    IconData icon,
    VoidCallback onPressed, {
    required Color accentColor,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: accentColor),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFF1A2236),
          side: BorderSide(
            color: accentColor.withValues(alpha: 0.4),
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  void _showInstructionsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          title: const Text(
            'How to Play',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const SingleChildScrollView(
            child: Text(
              '🏭 Production.INC - Your Business Empire Awaits!\n\n'
              '💰 BUY: Purchase raw materials to start production\n'
              '⚙️ BUILD: Create products from your materials\n'
              '💵 SELL: Market your products for profit\n'
              '🔄 AUTOMATE: Grow your business empire!\n\n'
              'Start with buying materials, then build products, and finally sell them for profit. '
              'Use your earnings to expand and automate your production lines!',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Got it!',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          title: const Text(
            'About Production.INC',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Production.INC v3.0.0\n\n'
            'A business simulation game where you build and manage your production empire.\n\n'
            'Developed with Flutter\n\n'
            '© 2026 Production.INC Game Studio',
            style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Close',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }
}
