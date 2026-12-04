import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:essivivi/data/api_exception.dart';
import 'package:essivivi/state/auth_controller.dart';
import 'package:essivivi/theme/app_colors.dart';

import 'widgets/auth_error_banner.dart';
import 'widgets/custom_underline_field.dart';
import 'widgets/primary_auth_button.dart';
import 'widgets/wave_header.dart';

/// Validation du code à 6 chiffres envoyé après l'inscription.
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key, required this.email});

  final String email;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();

  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String? _validateCode(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) {
      return 'Veuillez saisir le code reçu par e-mail.';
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

    try {
      await AuthController.instance.verifyEmail(
        email: widget.email,
        code: _codeController.text.trim(),
      );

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
    final waveHeight = (size.height * 0.28).clamp(200.0, 290.0).toDouble();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            WaveHeader(
              height: waveHeight,
              title: 'Vérification',
              profile: WaveProfile.signUp,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Vérifiez votre e-mail',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Un code à 6 chiffres vient de vous être envoyé. '
                      "Pensez à vérifier vos courriers indésirables.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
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
                      hintText: 'Code à 6 chiffres',
                      prefixIcon: Icons.mark_email_read_outlined,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      maxLength: 6,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: _validateCode,
                      onSubmitted: (_) => _submit(),
                      autofocus: true,
                    ),
                    const SizedBox(height: 20),

                    AuthErrorBanner(message: _error),
                    PrimaryAuthButton(
                      label: 'Vérifier mon e-mail',
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),

                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).popUntil((route) => route.isFirst),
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
