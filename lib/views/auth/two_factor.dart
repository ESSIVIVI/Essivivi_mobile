import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:essivivi/data/api_exception.dart';
import 'package:essivivi/state/auth_controller.dart';
import 'package:essivivi/theme/app_colors.dart';

import 'widgets/auth_error_banner.dart';
import 'widgets/custom_underline_field.dart';
import 'widgets/primary_auth_button.dart';
import 'widgets/wave_header.dart';

/// Deuxième étape de connexion : code TOTP ou code de secours.
class TwoFactorScreen extends StatefulWidget {
  const TwoFactorScreen({super.key, required this.email});

  final String email;

  @override
  State<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends State<TwoFactorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();

  bool _useBackupCode = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    FocusScope.of(context).unfocus();
    setState(() {
      _useBackupCode = !_useBackupCode;
      _codeController.clear();
      _error = null;
    });
  }

  String? _validateCode(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) {
      return _useBackupCode
          ? 'Veuillez saisir un code de secours.'
          : 'Veuillez saisir le code à 6 chiffres.';
    }
    if (_useBackupCode) {
      if (code.length < 8 || code.length > 12) {
        return 'Un code de secours contient 8 à 12 caractères.';
      }
      return null;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      return 'Le code doit contenir exactement 6 chiffres.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final code = _codeController.text.trim();

    try {
      if (_useBackupCode) {
        await AuthController.instance.verifyBackupCode(
          email: widget.email,
          code: code,
        );
      } else {
        await AuthController.instance.verifyTwoFactor(
          email: widget.email,
          code: code,
        );
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _error = 'Une erreur inattendue est survenue.');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final waveHeight = (size.height * 0.30).clamp(210.0, 300.0).toDouble();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            WaveHeader(
              height: waveHeight,
              title: 'Vérification',
              profile: WaveProfile.signIn,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Double authentification',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _useBackupCode
                          ? 'Saisissez l\'un de vos codes de secours. '
                                'Chaque code ne peut être utilisé qu\'une fois.'
                          : 'Saisissez le code à 6 chiffres généré par votre '
                                'application d\'authentification.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.email,
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 28),

                    CustomUnderlineField(
                      controller: _codeController,
                      hintText: _useBackupCode
                          ? 'Code de secours'
                          : 'Code à 6 chiffres',
                      prefixIcon: _useBackupCode
                          ? Icons.key_outlined
                          : Icons.security,
                      keyboardType: _useBackupCode
                          ? TextInputType.text
                          : TextInputType.number,
                      textInputAction: TextInputAction.done,
                      textCapitalization: _useBackupCode
                          ? TextCapitalization.characters
                          : TextCapitalization.none,
                      maxLength: _useBackupCode ? 12 : 6,
                      inputFormatters: [
                        if (_useBackupCode)
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z0-9]'),
                          )
                        else
                          FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: _validateCode,
                      onSubmitted: (_) => _submit(),
                      autofocus: true,
                    ),
                    const SizedBox(height: 20),

                    AuthErrorBanner(message: _error),
                    PrimaryAuthButton(
                      label: _useBackupCode
                          ? 'Valider le code de secours'
                          : 'Valider le code',
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),

                    TextButton(
                      onPressed: _toggleMode,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.green,
                      ),
                      child: Text(
                        _useBackupCode
                            ? 'Utiliser le code à 6 chiffres'
                            : 'Utiliser un code de secours',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                      ),
                      child: const Text(
                        'Retour à la connexion',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
