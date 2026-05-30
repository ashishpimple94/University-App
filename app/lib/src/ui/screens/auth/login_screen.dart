import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _focus = FocusNode();
  bool _isPhone = true;
  bool _autoValidate = false;
  String? _errorText;

  @override
  void dispose() {
    _identifier.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      scheme.primary.withValues(alpha: 0.18),
                      scheme.secondary.withValues(alpha: 0.10),
                      scheme.surface,
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.22,
                  child: CustomPaint(
                    painter: _LoginBgPainter(
                      c1: scheme.primary.withValues(alpha: 0.55),
                      c2: scheme.tertiary.withValues(alpha: 0.45),
                      c3: scheme.secondary.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Header(
                                title: 'Welcome back',
                                subtitle: 'Sign in with mobile or email',
                                iconColor: scheme.onPrimaryContainer,
                                iconBg: scheme.primaryContainer,
                              ),
                              const SizedBox(height: 14),
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Sign in',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(fontWeight: FontWeight.w800),
                                      ),
                                      const SizedBox(height: 12),
                                      SegmentedButton<bool>(
                                        segments: const [
                                          ButtonSegment(value: true, label: Text('Mobile')),
                                          ButtonSegment(value: false, label: Text('Email')),
                                        ],
                                        selected: {_isPhone},
                                        onSelectionChanged: (v) {
                                          setState(() {
                                            _isPhone = v.first;
                                            _errorText = null;
                                            _identifier.clear();
                                            _autoValidate = false;
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 14),
                                      if (_errorText != null) ...[
                                        _ErrorBanner(
                                          text: _errorText!,
                                          onClose: () => setState(() => _errorText = null),
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                      Form(
                                        key: _formKey,
                                        autovalidateMode: _autoValidate
                                            ? AutovalidateMode.onUserInteraction
                                            : AutovalidateMode.disabled,
                                        child: TextFormField(
                                          controller: _identifier,
                                          focusNode: _focus,
                                          keyboardType: _isPhone
                                              ? TextInputType.phone
                                              : TextInputType.emailAddress,
                                          textInputAction: TextInputAction.done,
                                          decoration: InputDecoration(
                                            labelText:
                                                _isPhone ? 'Mobile number' : 'Email address',
                                            hintText: _isPhone
                                                ? 'e.g. 9876543210'
                                                : 'e.g. name@email.com',
                                            prefixIcon: Icon(_isPhone
                                                ? Icons.phone_iphone
                                                : Icons.alternate_email),
                                            prefixText: _isPhone ? '+91  ' : null,
                                          ),
                                          validator: (v) {
                                            final value = (v ?? '').trim();
                                            if (value.isEmpty) return 'Required';
                                            if (_isPhone) {
                                              final digitsOnly = RegExp(r'^[0-9]{10}$');
                                              if (!digitsOnly.hasMatch(value)) {
                                                return 'Enter 10-digit mobile number';
                                              }
                                            } else {
                                              final email =
                                                  RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                                              if (!email.hasMatch(value)) {
                                                return 'Enter valid email';
                                              }
                                            }
                                            return null;
                                          },
                                          onFieldSubmitted: auth.isLoading
                                              ? null
                                              : (_) async {
                                                  await _submit(ref);
                                                },
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      FilledButton(
                                        onPressed: auth.isLoading
                                            ? null
                                            : () async {
                                                await _submit(ref);
                                              },
                                        child: auth.isLoading
                                            ? const SizedBox(
                                                height: 18,
                                                width: 18,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              )
                                            : const Text('Continue'),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          TextButton(
                                            onPressed: () => context.go('/register'),
                                            child: const Text('Create account'),
                                          ),
                                          const Spacer(),
                                          TextButton(
                                            onPressed: () => context.go('/forgot-password'),
                                            child: const Text('Forgot password?'),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'This is a demo login. Firebase OTP / email sign-in can be added next.',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: scheme.onSurfaceVariant),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'By continuing, you agree to the Terms and Privacy Policy.',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: scheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            if (auth.isLoading)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.25),
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(WidgetRef ref) async {
    setState(() {
      _autoValidate = true;
      _errorText = null;
    });
    FocusScope.of(context).unfocus();
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) {
      setState(() => _errorText = _isPhone ? 'Please enter a valid mobile number.' : 'Please enter a valid email.');
      return;
    }
    await ref.read(authControllerProvider.notifier).signIn(_identifier.text.trim());
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.iconBg,
  });

  final String title;
  final String subtitle;
  final Color iconColor;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 52,
          width: 52,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(Icons.school_rounded, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.text, required this.onClose});

  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: Icon(Icons.close, color: scheme.onErrorContainer),
            visualDensity: VisualDensity.compact,
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }
}

class _LoginBgPainter extends CustomPainter {
  const _LoginBgPainter({required this.c1, required this.c2, required this.c3});

  final Color c1;
  final Color c2;
  final Color c3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    paint.color = c1;
    canvas.drawCircle(Offset(w * 0.18, h * 0.22), w * 0.42, paint);

    paint.color = c2;
    canvas.drawCircle(Offset(w * 1.02, h * 0.18), w * 0.36, paint);

    paint.color = c3;
    canvas.drawCircle(Offset(w * 0.78, h * 0.88), w * 0.48, paint);
  }

  @override
  bool shouldRepaint(covariant _LoginBgPainter oldDelegate) {
    return oldDelegate.c1 != c1 || oldDelegate.c2 != c2 || oldDelegate.c3 != c3;
  }
}

