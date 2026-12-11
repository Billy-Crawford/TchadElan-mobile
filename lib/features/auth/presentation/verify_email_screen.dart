import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../data/auth_repository.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _codeCtrl = TextEditingController();
  late final TextEditingController _emailCtrl;

  bool _verifying = false;
  bool _resending = false;
  bool _verified = false;
  String? _verifiedEmail;
  String? _infoMessage;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    final email = _emailCtrl.text.trim();
    final code = _codeCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Indique l’adresse e-mail de ton compte.');
      return;
    }
    if (code.length != 6 || _verifying) {
      setState(
        () => _errorMessage = 'Saisis le code à 6 chiffres reçu par e-mail.',
      );
      return;
    }

    setState(() {
      _verifying = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final user = await ref.read(authRepositoryProvider).verifyEmail(
            email: email,
            code: code,
          );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      setState(() {
        _verified = true;
        _verifiedEmail = user.email;
      });
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resendCode() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@') || _resending) {
      setState(() => _errorMessage = 'Indique ton e-mail pour recevoir un nouveau code.');
      return;
    }

    setState(() {
      _resending = true;
      _errorMessage = null;
    });

    try {
      final msg = await ref.read(authRepositoryProvider).resendVerification(email);
      HapticFeedback.selectionClick();
      if (!mounted) return;
      setState(() => _infoMessage = msg);
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Activer mon compte')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Code de vérification', style: textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                'Saisis le code à 6 chiffres envoyé par e-mail '
                '(valable 15 minutes).',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: HorizonColors.errorBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: HorizonColors.errorFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_infoMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: HorizonColors.infoBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _infoMessage!,
                    style: const TextStyle(
                      color: HorizonColors.infoFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_verified)
                HorizonCard(
                  highlightBorder: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            CupertinoIcons.checkmark_circle_fill,
                            color: HorizonColors.successFg,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          HorizonStatusBadge(
                            label: 'Compte activé',
                            kind: HorizonStatusKind.eligible,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ton adresse ${_verifiedEmail ?? _emailCtrl.text} est confirmée.',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          key: const Key('verify_go_login_button'),
                          onPressed: () {
                            final id = _verifiedEmail ?? _emailCtrl.text.trim();
                            context.go('/auth/login?email=${Uri.encodeComponent(id)}');
                          },
                          child: const Text('Se connecter maintenant'),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                HorizonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const Key('verify_email_field'),
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'Adresse e-mail',
                          hintText: 'moussa.ali@example.td',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('verify_code_field'),
                        controller: _codeCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 10,
                          color: HorizonColors.primary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Code à 6 chiffres',
                          hintText: '000000',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 16),
                      HorizonPressable(
                        haptic: HorizonHapticKind.light,
                        onTap: _verifying ? null : _verifyCode,
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            key: const Key('verify_submit_button'),
                            onPressed: _verifying ? null : _verifyCode,
                            child: _verifying
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Activer mon compte'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      Text(
                        'Tu n’as pas reçu le code ?',
                        style: textTheme.bodyMedium?.copyWith(
                          color: HorizonColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        key: const Key('verify_resend_button'),
                        onPressed: _resending ? null : _resendCode,
                        child: _resending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Renvoyer un code'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
