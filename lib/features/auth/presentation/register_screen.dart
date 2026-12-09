import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../data/auth_repository.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _acceptTerms = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    final digits = raw.replaceAll(RegExp(r'[\s\-]'), '');
    final normalized = digits.startsWith('+235')
        ? digits.substring(4)
        : digits.startsWith('235') && digits.length == 11
            ? digits.substring(3)
            : digits;
    if (!RegExp(r'^[679]\d{7}$').hasMatch(normalized)) {
      return 'Numéro tchadien attendu (8 chiffres, ex. 66123456).';
    }
    return null;
  }

  void _openTermsSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HorizonColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Engagement TchadElan & CGU',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const Text(
                '1. Service 100 % gratuit et neutre : aucune école ne paie pour influencer '
                'ton classement d’orientation.\n'
                '2. Confidentialité IA : ton nom, e-mail et téléphone ne sont jamais envoyés '
                'au conseiller IA.\n'
                '3. Protection des mineurs : aucune transmission à un établissement sans '
                'consentement explicite et accord parental si tu as moins de 18 ans.',
                style: TextStyle(color: HorizonColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _acceptTerms = true;
                    _errorMessage = null;
                  });
                  Navigator.of(ctx).pop();
                },
                child: const Text('J’ai compris et j’accepte'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (!_acceptTerms) {
      HapticFeedback.heavyImpact();
      setState(() {
        _errorMessage = 'Tu dois accepter les CGU pour créer ton compte élève.';
      });
      return;
    }
    if (_submitting) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final user = await ref.read(authRepositoryProvider).register(
            email: _emailCtrl.text,
            phone: _phoneCtrl.text,
            password: _passwordCtrl.text,
            firstName: _firstNameCtrl.text,
            lastName: _lastNameCtrl.text,
            acceptTerms: _acceptTerms,
          );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      context.go('/auth/verify-email?email=${Uri.encodeComponent(user.email)}');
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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Bienvenue sur TchadElan', style: textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Inscription gratuite sans carte bancaire ni OTP payant.',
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
                HorizonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('register_first_name_field'),
                        controller: _firstNameCtrl,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Prénom',
                          hintText: 'ex. Moussa',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Prénom requis.' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('register_last_name_field'),
                        controller: _lastNameCtrl,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nom',
                          hintText: 'ex. Ali',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Nom requis.' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('register_email_field'),
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Adresse e-mail',
                          hintText: 'moussa.ali@example.td',
                        ),
                        validator: (v) {
                          final val = v?.trim() ?? '';
                          if (val.isEmpty || !val.contains('@')) {
                            return 'Saisis une adresse e-mail valide.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('register_phone_field'),
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Téléphone Tchad (optionnel)',
                          hintText: '66123456',
                          prefixText: '+235 ',
                        ),
                        validator: _validatePhone,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('register_password_field'),
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Mot de passe (8 caractères min.)',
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
                        validator: (v) {
                          if (v == null || v.length < 8) {
                            return 'Minimum 8 caractères requis.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _acceptTerms = !_acceptTerms);
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            children: [
                              Checkbox(
                                key: const Key('register_terms_checkbox'),
                                value: _acceptTerms,
                                onChanged: (val) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _acceptTerms = val ?? false);
                                },
                              ),
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const Text(
                                      'J’accepte les conditions d’utilisation ',
                                      style: TextStyle(fontSize: 13.5),
                                    ),
                                    GestureDetector(
                                      onTap: _openTermsSheet,
                                      child: const Text(
                                        '(Lire le résumé)',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          color: HorizonColors.primary,
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      HorizonPressable(
                        haptic: HorizonHapticKind.light,
                        onTap: _submitting ? null : _submit,
                        child: SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            key: const Key('register_submit_button'),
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
                                : const Text('Créer mon compte'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Déjà inscrit ?', style: textTheme.bodyMedium),
                    TextButton(
                      onPressed: () => context.pushReplacement('/auth/login'),
                      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                      child: const Text('Se connecter'),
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
