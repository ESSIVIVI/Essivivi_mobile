import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:essivivi/data/api_exception.dart';
import 'package:essivivi/state/auth_controller.dart';
import 'package:essivivi/theme/app_colors.dart';

import 'email_verification.dart';
import 'widgets/auth_error_banner.dart';
import 'widgets/bottom_auth_link.dart';
import 'widgets/custom_underline_field.dart';
import 'widgets/primary_auth_button.dart';
import 'widgets/wave_header.dart';

/// Inscription d'un client professionnel.
///
/// Les champs correspondent à `POST /auth/register` : un code de vérification
/// est ensuite envoyé par e-mail.
class Insciption extends StatefulWidget {
  const Insciption({super.key});

  @override
  State<Insciption> createState() => _InsciptionState();
}

class _InsciptionState extends State<Insciption> {
  static const Map<String, String> _establishmentTypes = {
    'bar': 'Bar',
    'restaurant': 'Restaurant',
    'cafeteria': 'Cafétéria',
    'boutique': 'Boutique',
    'autre': 'Autre',
  };

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _businessFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  String? _establishmentType;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _businessFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      return 'Veuillez renseigner : $label.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Veuillez saisir votre e-mail.';
    }
    final pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!pattern.hasMatch(text)) {
      return 'Adresse e-mail invalide.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Veuillez choisir un mot de passe.';
    }
    if (text.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères.';
    }
    return null;
  }

  String? _validateConfirm(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Veuillez confirmer le mot de passe.';
    }
    if (value != _passwordController.text) {
      return 'Les mots de passe ne correspondent pas.';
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

    final email = _emailController.text.trim();

    try {
      await AuthController.instance.register(
        email: email,
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmController.text,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        businessName: _businessNameController.text.trim(),
        establishmentType: _establishmentType ?? 'autre',
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EmailVerificationScreen(email: email),
        ),
      );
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
    final waveHeight = (size.height * 0.24).clamp(180.0, 260.0).toDouble();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            WaveHeader(
              height: waveHeight,
              title: 'Inscription',
              profile: WaveProfile.signUp,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      'Bienvenue !',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Créez votre compte professionnel.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 24),

                    CustomUnderlineField(
                      controller: _firstNameController,
                      hintText: 'Prénom',
                      prefixIcon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.givenName],
                      textCapitalization: TextCapitalization.words,
                      validator: (value) => _required(value, 'le prénom'),
                      onSubmitted: (_) => _lastNameFocus.requestFocus(),
                    ),
                    const SizedBox(height: 14),

                    CustomUnderlineField(
                      controller: _lastNameController,
                      focusNode: _lastNameFocus,
                      hintText: 'Nom',
                      prefixIcon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.familyName],
                      textCapitalization: TextCapitalization.words,
                      validator: (value) => _required(value, 'le nom'),
                      onSubmitted: (_) => _emailFocus.requestFocus(),
                    ),
                    const SizedBox(height: 14),

                    CustomUnderlineField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      hintText: 'E-mail',
                      prefixIcon: Icons.alternate_email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: _validateEmail,
                      onSubmitted: (_) => _phoneFocus.requestFocus(),
                    ),
                    const SizedBox(height: 14),

                    CustomUnderlineField(
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      hintText: 'Téléphone',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+\s().-]'),
                        ),
                      ],
                      validator: (value) => _required(value, 'le téléphone'),
                      onSubmitted: (_) => _businessFocus.requestFocus(),
                    ),
                    const SizedBox(height: 14),

                    CustomUnderlineField(
                      controller: _businessNameController,
                      focusNode: _businessFocus,
                      hintText: "Nom de l'établissement",
                      prefixIcon: Icons.storefront_outlined,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.organizationName],
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          _required(value, "le nom de l'établissement"),
                      onSubmitted: (_) => _passwordFocus.requestFocus(),
                    ),
                    const SizedBox(height: 14),

                    CustomUnderlineDropdown(
                      hintText: "Type d'établissement",
                      prefixIcon: Icons.category_outlined,
                      value: _establishmentType,
                      items: _establishmentTypes.entries
                          .map(
                            (entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _establishmentType = value);
                      },
                      validator: (value) => value == null
                          ? "Veuillez choisir le type d'établissement."
                          : null,
                    ),
                    const SizedBox(height: 14),

                    CustomUnderlineField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      hintText: 'Mot de passe (8 caractères minimum)',
                      prefixIcon: Icons.lock,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: _validatePassword,
                      onSubmitted: (_) => _confirmFocus.requestFocus(),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Afficher le mot de passe'
                            : 'Masquer le mot de passe',
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.muted,
                          size: 18,
                        ),
                        onPressed: () {
                          setState(
                            () => _obscurePassword = !_obscurePassword,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    CustomUnderlineField(
                      controller: _confirmController,
                      focusNode: _confirmFocus,
                      hintText: 'Confirmer le mot de passe',
                      prefixIcon: Icons.lock,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: _validateConfirm,
                      onSubmitted: (_) => _submit(),
                      suffixIcon: IconButton(
                        tooltip: _obscureConfirm
                            ? 'Afficher le mot de passe'
                            : 'Masquer le mot de passe',
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.muted,
                          size: 18,
                        ),
                        onPressed: () {
                          setState(() => _obscureConfirm = !_obscureConfirm);
                        },
                      ),
                    ),
                    const SizedBox(height: 28),

                    AuthErrorBanner(message: _error),
                    PrimaryAuthButton(
                      label: 'Créer mon compte',
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 18),

                    BottomAuthLink(
                      promptText: 'Vous avez déjà un compte ? ',
                      actionText: 'Se connecter',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 30),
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
