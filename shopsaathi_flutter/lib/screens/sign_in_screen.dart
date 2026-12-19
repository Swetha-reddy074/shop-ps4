// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/status_widgets.dart';

/// Auth gate wrapping the main app. Shows ShopSaathi's warm branded sign-in
/// experience when signed out and renders [child] when authenticated.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.child});

  final Widget child;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    client.auth.authInfoListenable.addListener(_updateSignedInState);
    _isSignedIn = client.auth.isAuthenticated;
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_updateSignedInState);
    super.dispose();
  }

  void _updateSignedInState() {
    if (!mounted) return;
    setState(() {
      _isSignedIn = client.auth.isAuthenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isSignedIn) {
      return widget.child;
    }

    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    return Scaffold(
      backgroundColor: ShopColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 880 : 440),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(child: _BrandIntroPanel()),
                        const SizedBox(width: 32),
                        SizedBox(
                          width: 400,
                          child: _AuthCard(theme: theme),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _BrandIntroPanel(compact: true),
                        const SizedBox(height: 20),
                        _AuthCard(theme: theme),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandIntroPanel extends StatelessWidget {
  const _BrandIntroPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: ShopColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
              SizedBox(width: 8),
              Text(
                'ShopSaathi',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Your calm, voice-first shop copilot.',
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: compact ? 24 : 30,
            height: 1.18,
            color: ShopColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Turn Hinglish voice notes and messy WhatsApp orders into verified drafts. Confirm once to update orders, stock, and customer khata together — with instant Undo.',
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: ShopColors.inkSecondary,
            height: 1.5,
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 22),
          const _FeaturePoint(
            icon: Icons.mic_none_rounded,
            text: 'Speak Hinglish or paste WhatsApp chats in seconds',
          ),
          const SizedBox(height: 10),
          const _FeaturePoint(
            icon: Icons.verified_user_outlined,
            text: 'Draft-first safety: live stock & udhaar checks before saving',
          ),
          const SizedBox(height: 10),
          const _FeaturePoint(
            icon: Icons.sync_rounded,
            text: 'Live multi-device sync + polite WhatsApp reminders',
          ),
        ],
      ],
    );
  }
}

class _FeaturePoint extends StatelessWidget {
  const _FeaturePoint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: ShopColors.primarySoft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: ShopColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: ShopColors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sign in to your shop',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'New accounts automatically start with a ready-to-explore demo kirana store (Sharma General Store).',
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 16),
          SignInWidget(
            client: client,
            onAuthenticated: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Signed in to ShopSaathi.'),
                  backgroundColor: ShopColors.primary,
                ),
              );
            },
            onError: (error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sign-in failed: $error'),
                  backgroundColor: ShopColors.terracotta,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
