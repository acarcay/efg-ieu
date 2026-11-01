import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/login_controller.dart';
import '../../data/remember_me_storage.dart';
import '../../domain/auth_validators.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final storage = ref.read(rememberMeStorageProvider);
    try {
      final enabled = await storage.isEnabled();
      final email = await storage.readEmail();
      if (!mounted || !enabled) return;
      setState(() {
        _rememberMe = true;
        if (email != null && _emailController.text.isEmpty) _emailController.text = email;
      });
    } catch (_) {
      // Keychain unavailable — just start with an empty form.
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    final ok = await ref.read(loginControllerProvider.notifier).signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
          rememberMe: _rememberMe,
        );
    if (ok && mounted) context.go(AppRoutes.home);
  }

  Future<void> _signInWithGoogle() async {
    FocusScope.of(context).unfocus();
    final ok = await ref.read(loginControllerProvider.notifier).signInWithGoogle(rememberMe: _rememberMe);
    if (ok && mounted) context.go(AppRoutes.home);
  }

  void _openForgotPassword() {
    context.push(
      AppRoutes.forgotPassword,
      extra: _emailController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    ref.listen(loginControllerProvider.select((s) => s.errorMessage), (_, message) {
      if (message == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(LucideIcons.circleAlert, color: Colors.white, size: 18),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: AppColors.high,
          ),
        );
    });

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.xxl),
                    const Center(child: ClubLogo()),
                    const SizedBox(height: AppSpacing.sm),
                    Text(AppStrings.slogan, style: textTheme.bodyMedium, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.lg),
                    const CampusBanner(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildForm(state),
                    const SizedBox(height: AppSpacing.xl),
                    const Spacer(),
                    const UniversityFooter(),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(LoginState state) {
    final textTheme = Theme.of(context).textTheme;
    final busy = state.isLoading;

    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidate,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('login_email'),
              controller: _emailController,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email, AutofillHints.username],
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
              decoration: const InputDecoration(
                hintText: 'iue.edu.tr e-posta adresi',
                prefixIcon: Icon(LucideIcons.atSign, size: 20),
              ),
              validator: AuthValidators.email,
              onChanged: (_) => ref.read(loginControllerProvider.notifier).clearError(),
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('login_password'),
              controller: _passwordController,
              focusNode: _passwordFocus,
              enabled: !busy,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                hintText: 'Şifreniz',
                prefixIcon: const Icon(LucideIcons.lock, size: 20),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Şifreyi göster' : 'Şifreyi gizle',
                  icon: Icon(_obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: AuthValidators.password,
              onChanged: (_) => ref.read(loginControllerProvider.notifier).clearError(),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: busy ? null : () => setState(() => _rememberMe = !_rememberMe),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 32,
                            height: 32,
                            child: Checkbox(
                              key: const Key('login_remember'),
                              value: _rememberMe,
                              onChanged: busy ? null : (v) => setState(() => _rememberMe = v ?? false),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              'Beni hatırla',
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(color: AppColors.textTitle),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                TextButton(
                  onPressed: busy ? null : _openForgotPassword,
                  child: const Text('Şifremi unuttum?'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              key: const Key('login_submit'),
              onPressed: busy ? null : _submit,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: state.pending == LoginAction.email
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.5),
              ),
              child: state.pending == LoginAction.email
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : const Text(AppStrings.login),
            ),
            const SizedBox(height: AppSpacing.lg),
            const OrDivider(),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              key: const Key('login_google'),
              onPressed: busy ? null : _signInWithGoogle,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (state.pending == LoginAction.google)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  else
                    const GoogleLogo(),
                  const SizedBox(width: AppSpacing.md),
                  const Flexible(child: Text('Google ile giriş yap', overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
