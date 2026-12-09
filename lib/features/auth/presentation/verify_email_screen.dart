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
  final _tokenCtrl = TextEditingController();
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
    _tokenCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyToken() async {
    final token = _tokenCtrl.text.trim();
    if (token.isEmpty || _verifying) {
      setState(() => _errorMessage = 'Colle le jeton reçu dans ton e-mail d’activation.');
      return;
    }

    setState(() {
      _verifying = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final user = await ref.read(authRepositoryProvider).verifyEmail(token);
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

  Future<void> _resendEmail() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@') || _resending) {
      setState(() => _errorMessage = 'Indique ton e-mail pour renvoyer le lien.');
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
              const Align(
                alignment: Alignment.centerLeft,
                child: HorizonStatusBadge(
                  label: 'Activation gratuite par e-mail',
                  kind: HorizonStatusKind.pending,
                ),
              ),
              const SizedBox(height: 14),
              Text('Vérifie ta boîte e-mail', style: textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                'Copie le code (token) reçu dans l’e-mail de confirmation puis '
                'valide-le ci-dessous pour activer ton compte.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: HorizonColors.errorBg,
                    borderRadius: BorderRadius.circular(14),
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
                    borderRadius: BorderRadius.circular(14),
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
                      const HorizonStatusBadge(
                        label: 'Compte activé',
                        kind: HorizonStatusKind.eligible,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ton adresse ${_verifiedEmail ?? _emailCtrl.text} est confirmée.',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 52,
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
                        key: const Key('verify_token_field'),
                        controller: _tokenCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Code d’activation (token)',
                          hintText: 'Colle le jeton reçu par e-mail',
                        ),
                      ),
                      const SizedBox(height: 16),
                      HorizonPressable(
                        haptic: HorizonHapticKind.light,
                        onTap: _verifying ? null : _verifyToken,
                        child: SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            key: const Key('verify_submit_button'),
                            onPressed: _verifying ? null : _verifyToken,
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
                const SizedBox(height: 16),
                HorizonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tu n’as rien reçu ?',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('verify_resend_email_field'),
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Ton e-mail',
                          hintText: 'moussa.ali@example.td',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('verify_resend_button'),
                        onPressed: _resending ? null : _resendEmail,
                        child: _resending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Renvoyer l’e-mail d’activation'),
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
