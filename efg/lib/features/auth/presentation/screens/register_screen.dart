import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/auth_controller.dart';
import '../../data/auth_repository_impl.dart';
import '../../data/remember_me_storage.dart';
import '../../domain/auth_validators.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  late final _emailController = TextEditingController(text: widget.initialEmail);
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _loading = false;
  bool _awaitingVerification = false;
  String? _error;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final normalizedEmail = _emailController.text.trim().toLowerCase();
      final result = await ref.read(authRepositoryProvider).signUpWithEmail(
            fullName: _fullNameController.text.trim(),
            email: normalizedEmail,
            password: _passwordController.text,
          );

      if (!mounted) return;

      if (result.session != null) {
        await ref
            .read(rememberMeStorageProvider)
            .save(remember: true, email: normalizedEmail);
        await ref.read(authControllerProvider.notifier).setSession(result.session!);
        if (mounted) context.go(AppRoutes.home);
        return;
      }

      setState(() => _awaitingVerification = true);
    } catch (e) {
      if (mounted) {
        setState(() => _error = ApiException.from(e).message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('register_back'),
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: _awaitingVerification
              ? _buildVerificationSent(textTheme)
              : _buildForm(textTheme),
        ),
      ),
    );
  }

  Widget _buildForm(TextTheme textTheme) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidate,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Hesap Oluştur', style: textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Üniversite e-posta adresinle ${AppStrings.appName} topluluğuna katıl.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            TextFormField(
              key: const Key('register_full_name'),
              controller: _fullNameController,
              enabled: !_loading,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(
                hintText: 'Ad Soyad',
                prefixIcon: Icon(LucideIcons.user, size: 20),
              ),
              validator: AuthValidators.fullName,
              onChanged: (_) => _clearError(),
              onFieldSubmitted: (_) => _emailFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('register_email'),
              controller: _emailController,
              focusNode: _emailFocus,
              enabled: !_loading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email, AutofillHints.newUsername],
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
              decoration: const InputDecoration(
                hintText: 'iue.edu.tr e-posta adresi',
                prefixIcon: Icon(LucideIcons.atSign, size: 20),
              ),
              validator: AuthValidators.email,
              onChanged: (_) => _clearError(),
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('register_password'),
              controller: _passwordController,
              focusNode: _passwordFocus,
              enabled: !_loading,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                hintText: 'Şifre (en az 6 karakter)',
                prefixIcon: const Icon(LucideIcons.lock, size: 20),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Şifreyi göster' : 'Şifreyi gizle',
                  icon: Icon(_obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: AuthValidators.password,
              onChanged: (_) => _clearError(),
              onFieldSubmitted: (_) => _confirmPasswordFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('register_confirm_password'),
              controller: _confirmPasswordController,
              focusNode: _confirmPasswordFocus,
              enabled: !_loading,
              obscureText: _obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                hintText: 'Şifre tekrar',
                prefixIcon: const Icon(LucideIcons.lockKeyhole, size: 20),
                suffixIcon: IconButton(
                  tooltip: _obscureConfirmPassword ? 'Şifreyi göster' : 'Şifreyi gizle',
                  icon: Icon(
                    _obscureConfirmPassword ? LucideIcons.eye : LucideIcons.eyeOff,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
              validator: (value) =>
                  AuthValidators.confirmPassword(value, _passwordController.text),
              onChanged: (_) => _clearError(),
              onFieldSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.highBg,
                  borderRadius: AppRadius.input,
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.circleAlert, color: AppColors.high, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _error!,
                        style: textTheme.bodySmall?.copyWith(color: AppColors.high),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              key: const Key('register_submit'),
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(disabledBackgroundColor: AppColors.primary),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : const Text(AppStrings.register),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Zaten hesabın var mı?', style: textTheme.bodyMedium),
                TextButton(
                  key: const Key('register_login_link'),
                  onPressed: _loading ? null : () => context.pop(),
                  child: const Text(AppStrings.login),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationSent(TextTheme textTheme) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xxl),
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(color: AppColors.lowBg, shape: BoxShape.circle),
          child: const Icon(LucideIcons.mailCheck, color: AppColors.low, size: 32),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('E-postanı doğrula', style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${_emailController.text.trim()} adresine doğrulama bağlantısı gönderdik. '
          'Bağlantıya tıkladıktan sonra giriş yapabilirsin.',
          style: textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        ElevatedButton(
          key: const Key('register_back_to_login'),
          onPressed: () => context.pop(),
          child: const Text('Giriş Ekranına Dön'),
        ),
      ],
    );
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }
}
