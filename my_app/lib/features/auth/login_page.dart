import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../l10n/l10n.dart';
import 'data/session_repository.dart';
import 'state/session_controller.dart';
import 'auth_service.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, required this.authService});

  final AuthService authService;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isSigningIn = false;
  String? _loginError;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isSigningIn || !_formKey.currentState!.validate()) return;

    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _isSigningIn = true;
      _loginError = null;
    });
    try {
      final user = await widget.authService.authenticate(
        username: username,
        password: password,
      );
      if (!mounted) return;
      if (user == null) {
        setState(() {
          _isSigningIn = false;
          _loginError = context.l10n.wrongPassword;
        });
        return;
      }

      await ref.read(sessionControllerProvider.notifier).signIn(user);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSigningIn = false;
        _loginError = error.message;
      });
    } on SessionPersistenceException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSigningIn = false;
        _loginError = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 24,
                vertical: 28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 1180 : 460),
                  child: isWide
                      ? Row(
                          key: const Key('wide-login-layout'),
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 5,
                              child: SizedBox(
                                height: 520,
                                child: _buildBrandPanel(context),
                              ),
                            ),
                            const SizedBox(width: 72),
                            Expanded(flex: 4, child: _buildLoginForm(context)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 205,
                              child: _buildBrandPanel(context),
                            ),
                            const SizedBox(height: 30),
                            _buildLoginForm(context),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandPanel(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      key: const Key('login-brand-panel'),
      padding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.primary.withValues(alpha: 0.8)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -48,
            top: -72,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.onPrimary.withValues(alpha: 0.06),
              ),
            ),
          ),
          PositionedDirectional(
            end: 18,
            bottom: -96,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.onPrimary.withValues(alpha: 0.05),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.onPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: colors.onPrimary,
                  size: 25,
                ),
              ),
              const Spacer(),
              Text(
                l10n.appTitle.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onPrimary,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                l10n.appTagline,
                style: textTheme.headlineSmall?.copyWith(
                  color: colors.onPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.loginWelcomeBack, style: textTheme.headlineMedium),
        const SizedBox(height: 7),
        Text(l10n.loginSubtitle, style: textTheme.bodyLarge),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('login-username'),
                controller: _usernameController,
                enabled: !_isSigningIn,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.username,
                  hintText: l10n.usernameHint,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.usernameRequired;
                  }
                  return null;
                },
                onChanged: (_) {
                  if (_loginError != null) {
                    setState(() => _loginError = null);
                  }
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                key: const Key('login-password'),
                controller: _passwordController,
                enabled: !_isSigningIn,
                obscureText: !_isPasswordVisible,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _signIn(),
                decoration: InputDecoration(
                  labelText: l10n.password,
                  hintText: l10n.passwordHint,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _isPasswordVisible
                        ? l10n.hidePassword
                        : l10n.showPassword,
                    onPressed: _isSigningIn
                        ? null
                        : () {
                            setState(
                              () => _isPasswordVisible = !_isPasswordVisible,
                            );
                          },
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.passwordRequired;
                  }
                  return null;
                },
                onChanged: (_) {
                  if (_loginError != null) {
                    setState(() => _loginError = null);
                  }
                },
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                child: _loginError == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 18,
                              color: colors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _loginError!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 54,
                child: FilledButton(
                  key: const Key('login-submit'),
                  onPressed: _isSigningIn ? null : _signIn,
                  child: _isSigningIn
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.onPrimary,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l10n.signIn),
                            const SizedBox(width: 9),
                            const Icon(Icons.arrow_forward_rounded, size: 19),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Chip(
            key: const Key('demo-access-hint'),
            avatar: Icon(
              Icons.info_outline,
              size: 18,
              color: colors.onSecondaryContainer,
            ),
            label: Text(l10n.demoAccess),
            labelStyle: textTheme.labelMedium?.copyWith(
              color: colors.onSecondaryContainer,
            ),
            backgroundColor: colors.secondaryContainer.withValues(alpha: 0.55),
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          l10n.demoHint(AppConstants.demoPassword),
          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
