import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:repsync/database/repsync_database.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/resources/paths/resource_path.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isCheckingSession = true;
  bool _isSigningIn = false;
  final bool _isCreateAccount = true;

  @override
  void initState() {
    super.initState();
    _restoreSessionIfLoggedIn();
  }

  /// Restores an existing cached Firebase + SQLite session offline without needing internet
  Future<void> _restoreSessionIfLoggedIn() async {
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        if (mounted) setState(() => _isCheckingSession = false);
        return;
      }

      final localProfile =
          await RepsyncDatabase.instance.getUserProfile(firebaseUser.uid);
      if (!mounted) return;

      if (localProfile == null) {
        setState(() => _isCheckingSession = false);
        return;
      }

      final userProvider = context.read<UserProvider>();
      userProvider.restoreOfflineSession(
        firebaseUid: firebaseUser.uid,
        profileMap: localProfile,
      );

      await context.read<LogProvider>().loadLogs(
        firebaseUser.uid,
        accountCreatedAt: userProvider.createdAt,
      );

      if (!mounted) return;
      context.go('/dashboard');
    } catch (_) {
      if (mounted) setState(() => _isCheckingSession = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSigningIn = true);

    try {
      // 1. Authenticate with Google & exchange token with Firebase Auth
      final GoogleSignInAccount account =
          await GoogleSignIn.instance.authenticate();
      final String? idToken = account.authentication.idToken;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );
      final UserCredential userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final String firebaseUid = userCred.user!.uid;

      // 2. Check local SQLite first; if empty (e.g. fresh install), restore from Firestore
      var existingProfile =
          await RepsyncDatabase.instance.getUserProfile(firebaseUid);

      if (existingProfile == null) {
        await RepsyncDatabase.instance.syncFromCloud(firebaseUid);
        existingProfile =
            await RepsyncDatabase.instance.getUserProfile(firebaseUid);
      }
      if (!mounted) return;

      final userProvider = context.read<UserProvider>();
      userProvider.setGoogleAccount(account, firebaseUid: firebaseUid);

      if (existingProfile != null) {
        userProvider.loadProfileFromMap(existingProfile);

        await context.read<LogProvider>().loadLogs(
          firebaseUid,
          accountCreatedAt: userProvider.createdAt,
        );

        if (!mounted) return;
        context.go('/dashboard');
      } else {
        context.go('/onboard');
      }
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Google Sign-In failed: ${e.description ?? e.code.name}',
            ),
            backgroundColor: const Color(0xFFFFB4AB),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unexpected error: $error'),
          backgroundColor: const Color(0xFFFFB4AB),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgDark = AppColors.primary;
    const cardDark = Color(0xFF14161A);
    const borderDark = Color(0xFF23262E);
    const neonLime = Color(0xFFC3F400);
    const textMuted = Color(0xFF9CA3AF);

    if (_isCheckingSession) {
      return const Scaffold(
        backgroundColor: bgDark,
        body: Center(
          child: CircularProgressIndicator(color: neonLime),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgDark,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),

                  // Brand Logo Mark
                  Center(
                    child: SvgPicture.asset(
                      ResourcePath.logo,
                      width: 200,
                      colorFilter: ColorFilter.mode(
                        AppColors.mainTextColor3,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // REPSYNC • Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'REPSYNC',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: neonLime,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Section Heading
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: neonLime,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _isCreateAccount ? 'Join' : 'Resume',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isCreateAccount
                        ? 'Initiate physiological calibration & progressive load tracking.'
                        : 'Sync your calorie targets and macro telemetry via Gmail.',
                    style: const TextStyle(
                      color: textMuted,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Instant Athlete Profile Sync Card (Gmail-Only)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderDark, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              color: neonLime,
                              size: 16,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Profile Sync',
                              style: TextStyle(
                                color: AppColors.mainTextColor3,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Primary Neon Lime Gmail CTA Button
                        SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _isSigningIn
                                ? null
                                : _handleGoogleSignIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: neonLime,
                              foregroundColor: bgDark,
                              disabledBackgroundColor: neonLime.withValues(
                                alpha: 0.65,
                              ),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSigningIn
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: bgDark,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const _GoogleLogoMark(size: 20),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Continue With Google',
                                        style: const TextStyle(
                                          color: bgDark,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.1,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Legal / Protocol Notice
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: const TextStyle(
                              color: textMuted,
                              fontSize: 12,
                              height: 1.5,
                            ),
                            children: [
                              TextSpan(
                                text: _isCreateAccount
                                    ? "By signing up with Gmail, you agree to RepSync's\n"
                                    : "By signing in with Gmail, you agree to RepSync's\n",
                              ),
                              const TextSpan(
                                text: 'Biometric Data Protocol',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: ' and '),
                              const TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: '.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleLogoMark extends StatelessWidget {
  final double size;

  const _GoogleLogoMark({this.size = 20});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = size.width * 0.2;
    final rect = Rect.fromCircle(
      center: center,
      radius: radius - strokeWidth / 2,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.4, 1.85, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.55, 1.35, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 1.0, 1.55, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.05, 1.05, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(size.width - strokeWidth * 0.15, center.dy),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}