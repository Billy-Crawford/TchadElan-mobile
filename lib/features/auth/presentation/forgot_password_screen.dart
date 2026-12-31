import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../data/auth_repository.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  final _codeCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _codeSent = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _infoMessage;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final msg = await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(_emailCtrl.text);
      HapticFeedback.lightImpact();
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _infoMessage = msg;
      });
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _confirmReset() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final msg = await ref.read(authRepositoryProvider).confirmPasswordReset(
            email: _emailCtrl.text,
            code: _codeCtrl.text,
            newPassword: _passwordCtrl.text,
          );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
      final emailParam = Uri.encodeComponent(_emailCtrl.text.trim());
      context.go('/auth/login?email=$emailParam');
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Mot de passe oublié')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _codeSent ? 'Nouveau mot de passe' : 'Réinitialiser ton accès',
                  style: atelierSerif(
                    color: p.ink,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _codeSent
                      ? 'Saisis le code à 6 chiffres reçu par e-mail puis choisis un nouveau mot de passe.'
                      : 'Indique l’adresse e-mail de ton compte TchadElan pour recevoir un code à 6 chiffres.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                if (_infoMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: p.surfaceSubtle,
                      border: Border(left: BorderSide(color: p.sage, width: 2)),
                    ),
                    child: Text(
                      _infoMessage!,
                      style: TextStyle(fontSize: 13.5, color: p.ink),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: p.errorBg,
                      border: Border(left: BorderSide(color: p.errorFg, width: 2)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: p.errorFg,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  key: const Key('forgot_email_field'),
                  controller: _emailCtrl,
                  enabled: !_codeSent,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction:
                      _codeSent ? TextInputAction.next : TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Adresse e-mail',
                    hintText: 'ex. moussa@example.td',
                  ),
                  validator: (val) {
                    final v = val?.trim() ?? '';
                    if (v.isEmpty || !v.contains('@')) {
                      return 'Saisis une adresse e-mail valide.';
                    }
                    return null;
                  },
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('forgot_code_field'),
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Code à 6 chiffres',
                      hintText: '123456',
                      counterText: '',
                    ),
                    validator: (val) {
                      if ((val?.trim().length ?? 0) != 6) {
                        return 'Saisis les 6 chiffres reçus par e-mail.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('forgot_new_password_field'),
                    controller: _passwordCtrl,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _confirmReset(),
                    decoration: InputDecoration(
                      labelText: 'Nouveau mot de passe',
                      hintText: 'Minimum 8 caractères',
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword ? 'Afficher' : 'Masquer',
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        icon: Icon(
                          _obscurePassword
                              ? CupertinoIcons.eye
                              : CupertinoIcons.eye_slash,
                        ),
                      ),
                    ),
                    validator: (val) {
                      if ((val?.length ?? 0) < 8) {
                        return 'Au moins 8 caractères requis.';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 24),
                HorizonPressable(
                  haptic: HorizonHapticKind.light,
                  onTap: _submitting
                      ? null
                      : (_codeSent ? _confirmReset : _requestCode),
                  child: ElevatedButton(
                    key: const Key('forgot_submit_button'),
                    onPressed: _submitting
                        ? null
                        : (_codeSent ? _confirmReset : _requestCode),
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _codeSent
                                ? 'Enregistrer le nouveau mot de passe'
                                : 'Recevoir le code par e-mail',
                          ),
                  ),
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () {
                            setState(() {
                              _codeSent = false;
                              _codeCtrl.clear();
                              _passwordCtrl.clear();
                              _errorMessage = null;
                            });
                          },
                    child: const Text('Modifier l’adresse e-mail'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
