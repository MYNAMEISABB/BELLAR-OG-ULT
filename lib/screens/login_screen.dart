import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/auth/supabase_auth_manager.dart';
import 'package:bento_board/models/user.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/nav.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
 
class _LoginScreenState extends State<LoginScreen> {
  final _auth = SupabaseAuthManager();
  bool _loadingGoogle = false;

  bool _isProfileIncomplete(User user) =>
      user.role == 'PLAYER' && user.avatar == '⚽' && user.level == 0 && user.badge.isEmpty && user.followersCount == 0;

  Future<void> _continueWithGoogle() async {
    // Allow Google sign-in on all platforms. On web, Supabase handles popup/redirect.
    setState(() => _loadingGoogle = true);
    try {
      final user = await _auth.signInWithGoogle(context);
      if (!mounted) return;
        if (user != null) {
          if (_isProfileIncomplete(user)) {
            context.go(AppRoutes.completeProfile);
          } else {
            context.go(AppRoutes.explore);
          }
        } else {
        // For flows that redirect externally, the navigation will happen upon return.
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Conclua o login do Google e volte ao app.'),
          backgroundColor: BentoColors.skyBlue,
        ));
      }
    } catch (e) {
      debugPrint('Google button error: $e');
    } finally {
      if (mounted) setState(() => _loadingGoogle = false);
    }
  }

  @override
  void initState() {
    super.initState();
    // If we're already authenticated (e.g., after Google OAuth redirect),
    // ensure profile is created/backfilled and navigate accordingly.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final user = await _auth.ensureCurrentUserProfile();
        if (!mounted || user == null) return;
        if (_isProfileIncomplete(user)) {
          context.go(AppRoutes.completeProfile);
        } else {
          context.go(AppRoutes.explore);
        }
      } catch (e) {
        debugPrint('Auto-redirect post-auth failed: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Football-themed background
          Image.asset(
            'assets/images/outdoor_football_field_aerial_view_null_1765468484420.jpg',
            fit: BoxFit.cover,
          ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.45),
                  BentoColors.deepCharcoal.withValues(alpha: 0.95),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Text(
                    'Your road to the next match',
                    style: context.textStyles.displaySmall,
                  ),
                  const SizedBox(height: 16),
                  _GooglePrimaryButton(
                    loading: _loadingGoogle,
                    onPressed: _continueWithGoogle,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'By continuing, you agree to our terms of use and privacy policy.',
                    style: context.textStyles.bodySmall?.withColor(Colors.white.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GooglePrimaryButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool loading;
  const _GooglePrimaryButton({required this.onPressed, required this.loading});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.login, color: Colors.black),
                  const SizedBox(width: 10),
                  Text('Continue with Google', style: context.textStyles.titleMedium?.withColor(Colors.black)),
                ],
              ),
      ),
    );
  }
}
 
