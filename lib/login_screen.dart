import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_root_page.dart';
import 'brand_logo.dart';
import 'firebase_options.dart';
import 'responsive.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  bool isLogin = true;
  final emailCon = TextEditingController();
  final passwordCon = TextEditingController();
  final nameCon = TextEditingController();
  String? _firebaseInitError;

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'invalid-login-credentials':
      case 'wrong-password':
      case 'user-not-found':
        return 'И-мэйл эсвэл нууц үг буруу байна.';
      case 'invalid-email':
        return 'И-мэйл хаягийн формат буруу байна.';
      case 'email-already-in-use':
        return 'Энэ и-мэйл аль хэдийн бүртгэлтэй байна.';
      case 'weak-password':
        return 'Нууц үг сул байна.';
      case 'operation-not-allowed':
        return 'Firebase дээр Email/Password нэвтрэлт идэвхгүй байна.';
      case 'too-many-requests':
        return 'Хэт олон оролдлого хийсэн байна. Түр хүлээгээд дахин оролдоно уу.';
      case 'network-request-failed':
        return 'Сүлжээний алдаа гарлаа. Интернэтээ шалгаад дахин оролдоно уу.';
      default:
        return e.message ?? 'Нэвтрэх үед тодорхойгүй алдаа гарлаа.';
    }
  }

  Future<bool> _ensureFirebaseReady() async {
    if (Firebase.apps.isNotEmpty) return true;
    _firebaseInitError = null;

    try {
      if (kIsWeb) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } else {
        try {
          await Firebase.initializeApp();
        } catch (nativeError) {
          debugPrint(
            'Firebase native initialize failed in login: $nativeError',
          );
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        }
      }
    } catch (initError) {
      debugPrint('Firebase initialize failed in login: $initError');
      _firebaseInitError = initError.toString();
      return false;
    }

    return Firebase.apps.isNotEmpty;
  }

  Future<void> submit() async {
    final firebaseReady = await _ensureFirebaseReady();
    if (!firebaseReady) {
      if (!mounted) return;

      const setupHint = kIsWeb
          ? 'Web Firebase тохиргоогоо шалгана уу.'
          : 'FlutterFire configure ажиллуулаад native Firebase config '
              '(google-services.json / GoogleService-Info.plist)-ээ нэмнэ үү.';
      final detail =
          _firebaseInitError == null ? '' : '\nАлдаа: $_firebaseInitError';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Firebase эхлүүлэхэд алдаа гарлаа.\n$setupHint$detail',
          ),
        ),
      );
      return;
    }

    if (!mounted) return;

    final email = emailCon.text.trim();
    final password = passwordCon.text.trim();
    final name = nameCon.text.trim();

    if (email.isEmpty || password.isEmpty || (!isLogin && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Бүх талбарыг бөглөнө үү')),
      );
      return;
    }

    try {
      if (isLogin) {
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        if (!mounted) return;

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AppRootPage()),
          (route) => false,
        );
      } else {
        if (!_isStrongPassword(password)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Нууц үг дор хаяж 10 тэмдэгт, том үсэг, жижиг үсэг, тоо, '
                'тусгай тэмдэгт агуулсан байх ёстой.',
              ),
            ),
          );
          return;
        }

        final cred = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

        await FirebaseFirestore.instance
            .collection('users')
            .doc(cred.user!.uid)
            .set({
          'name': name,
          'email': email,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });

        await FirebaseAuth.instance.signOut();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Бүртгэл амжилттай! Одоо и-мэйл болон нууц үгээрээ нэвтэрнэ үү.',
            ),
          ),
        );

        setState(() {
          isLogin = true;
          emailCon.clear();
          passwordCon.clear();
          nameCon.clear();
        });
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth error [${e.code}]: ${e.message}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_authErrorMessage(e))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Алдаа: $e')),
      );
    }
  }

  bool _isStrongPassword(String password) {
    final hasMinLength = password.length >= 10;
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(password);

    return hasMinLength &&
        hasUppercase &&
        hasLowercase &&
        hasDigit &&
        hasSpecial;
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final palette = AppPalette.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final responsive = context.responsive;
    final screenPadding = responsive.spacing(responsive.isSmallPhone ? 16 : 24);
    final cardPadding = responsive.spacing(responsive.isSmallPhone ? 20 : 28);
    final titleSize = responsive.scale(26, maxFactor: 1.08);
    final buttonFontSize = responsive.scale(17, maxFactor: 1.06);
    final logoWidth = responsive.scale(
      responsive.isSmallPhone ? 200 : 240,
      minFactor: 0.88,
      maxFactor: 1.0,
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Container(
          decoration: BoxDecoration(
            gradient: palette.landingGradient,
          ),
          child: SafeArea(
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.fromLTRB(
                screenPadding,
                responsive.spacing(18),
                screenPadding,
                responsive.spacing(18) + (bottomInset * 0.25),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: responsive.isTablet ? 440 : 420,
                  ),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        decoration: palette.softCard(
                          radius: 22,
                          lightBorder: true,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(cardPadding),
                          child: AutofillGroup(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BrandLogo(
                                  heroTag: 'brand_logo',
                                  width: logoWidth,
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        responsive.isSmallPhone ? 14 : 16,
                                    vertical: responsive.isSmallPhone ? 12 : 14,
                                  ),
                                  borderRadius: 24,
                                ),
                                SizedBox(height: responsive.spacing(12)),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        palette.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'D Studio Access',
                                    style: TextStyle(
                                      color: palette.primaryDeep,
                                      fontSize: responsive.scale(
                                        12,
                                        maxFactor: 1.0,
                                      ),
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                                SizedBox(height: responsive.spacing(18)),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  switchInCurve: Curves.easeOut,
                                  switchOutCurve: Curves.easeIn,
                                  child: Text(
                                    isLogin ? 'Нэвтрэх' : 'Бүртгүүлэх',
                                    key: ValueKey(isLogin),
                                    style: TextStyle(
                                      fontSize: titleSize,
                                      fontWeight: FontWeight.bold,
                                      color: palette.ink,
                                    ),
                                  ),
                                ),
                                SizedBox(height: responsive.spacing(24)),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  child: Column(
                                    children: [
                                      if (!isLogin) ...[
                                        _inputField(
                                          controller: nameCon,
                                          label: 'Нэр',
                                          icon: Icons.person,
                                          keyboardType: TextInputType.name,
                                          autofillHints: const [
                                            AutofillHints.name,
                                          ],
                                          textInputAction: TextInputAction.next,
                                        ),
                                        SizedBox(
                                          height: responsive.spacing(16),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                _inputField(
                                  controller: emailCon,
                                  label: 'И-мэйл',
                                  icon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  textInputAction: TextInputAction.next,
                                ),
                                SizedBox(height: responsive.spacing(16)),
                                _inputField(
                                  controller: passwordCon,
                                  label: 'Нууц үг',
                                  icon: Icons.lock_outline_rounded,
                                  obscureText: true,
                                  autofillHints: isLogin
                                      ? const [AutofillHints.password]
                                      : const [AutofillHints.newPassword],
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: submit,
                                ),
                                SizedBox(height: responsive.spacing(22)),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primary,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shadowColor:
                                          primary.withValues(alpha: 0.16),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: responsive.spacing(18),
                                        vertical: responsive.spacing(15),
                                      ),
                                    ),
                                    onPressed: submit,
                                    icon: Icon(
                                      isLogin
                                          ? Icons.login_rounded
                                          : Icons.person_add_alt_1_rounded,
                                      size: 22,
                                    ),
                                    label: Text(
                                      isLogin ? 'Нэвтрэх' : 'Бүртгүүлэх',
                                      style: TextStyle(
                                        fontSize: buttonFontSize,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: responsive.spacing(16)),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      isLogin
                                          ? 'Шинэ хэрэглэгч үү?'
                                          : 'Бүртгэлтэй хэрэглэгч үү?',
                                      style: TextStyle(
                                        color: palette.ink.withValues(
                                          alpha: 0.84,
                                        ),
                                        height: 1.3,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        FocusScope.of(context).unfocus();
                                        setState(() => isLogin = !isLogin);
                                      },
                                      style: TextButton.styleFrom(
                                        minimumSize: Size.zero,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        isLogin ? 'Бүртгүүлэх' : 'Нэвтрэх',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    TextInputAction? textInputAction,
    Future<void> Function()? onSubmitted,
  }) {
    final palette = AppPalette.of(context);

    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      onSubmitted: (_) => onSubmitted?.call(),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: palette.primaryDeep),
        labelText: label,
      ),
    );
  }
}
