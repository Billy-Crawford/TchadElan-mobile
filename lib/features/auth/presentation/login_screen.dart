import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../application/auth_session_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.initialIdentifier});

  final String? initialIdentifier;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _identifierCtrl;
  final _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _submitting = false;
  String? _errorMessage;
  bool _needsActivation = false;

  @override
  void initState() {
    super.initState();
    _identifierCtrl = TextEditingController(text: widget.initialIdentifier ?? '');
  }

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) {
      return;
    }
    setState(() {
      _submitting = true;
      _errorMessage = null;
      _needsActivation = false;
    });

    try {
      await ref.read(authSessionProvider.notifier).login(
            identifier: _identifierCtrl.text,
            password: _passwordCtrl.text,
            rememberMe: _rememberMe,
          );
      HapticFeedback.mediumImpact();
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _needsActivation =
            e.statusCode == 403 || e.code == 'email_not_verified';
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: ShapeDecoration(
                      color: HorizonColors.surface,
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                        side: const BorderSide(color: HorizonColors.cardBorder),
                      ),
                    ),
                    child: Image.asset(
                      'assets/images/icon_tchadelan.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Content de te revoir', style: textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Connecte-toi avec ton e-mail ou ton numéro tchadien (+235).',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                if (_errorMessage != null) ...[
                  _AuthErrorBanner(
                    message: _errorMessage!,
                    actionLabel:
                        _needsActivation ? 'Activer mon compte / Renvoyer le lien' : null,
                    onAction: _needsActivation
                        ? () {
                            final emailParam = _identifierCtrl.text.contains('@')
                                ? '?email=${Uri.encodeComponent(_identifierCtrl.text.trim())}'
                                : '';
                            context.push('/auth/verify-email$emailParam');
                          }
                        : null,
                  ),
                  const SizedBox(height: 16),
                ],
                HorizonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('login_identifier_field'),
                        controller: _identifierCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username],
                        decoration: const InputDecoration(
                          labelText: 'E-mail ou téléphone',
                          hintText: 'ex. moussa@example.td ou 66123456',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Saisis ton e-mail ou ton numéro.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('login_password_field'),
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'Mot de passe',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword ? 'Afficher' : 'Masquer',
                            onPressed: () {
                              setState(() => _obscurePassword = !_obscurePassword);
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Saisis ton mot de passe.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: HorizonColors.surfaceLow,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SwitchListTile.adaptive(
                          key: const Key('login_remember_me_switch'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          value: _rememberMe,
                          activeThumbColor: HorizonColors.primary,
                          title: const Text(
                            'Rester connecté sur cet appareil',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: HorizonColors.textPrimary,
                            ),
                          ),
                          subtitle: const Text(
                            'Laisse désactivé si ce téléphone est partagé.',
                            style: TextStyle(
                              fontSize: 12,
                              color: HorizonColors.textSecondary,
                            ),
                          ),
                          onChanged: (val) {
                            HapticFeedback.selectionClick();
                            setState(() => _rememberMe = val);
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      HorizonPressable(
                        haptic: HorizonHapticKind.light,
                        onTap: _submitting ? null : _submit,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              key: const Key('login_submit_button'),
                              onPressed: _submitting ? null : _submit,
                              child: _submitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Se connecter'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Pas encore de compte ?', style: textTheme.bodyMedium),
                    TextButton(
                      onPressed: () => context.pushReplacement('/auth/register'),
                      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                      child: const Text('Créer un compte'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthErrorBanner extends StatelessWidget {
  const _AuthErrorBanner({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HorizonColors.errorBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HorizonColors.errorFg.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline_rounded, color: HorizonColors.errorFg, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: HorizonColors.errorFg,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: HorizonColors.primary,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
