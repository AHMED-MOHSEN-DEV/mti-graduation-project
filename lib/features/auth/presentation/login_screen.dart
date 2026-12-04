import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_repository.dart';
import '../providers/auth_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/brand.dart';
import '../../../core/widgets/language_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  static final _codePattern = RegExp(r'^[A-Za-z0-9._-]+$');

  bool _obscurePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(
            code: _codeController.text,
            password: _passwordController.text,
          );
      // التوجيه للـ Home بيحصل تلقائيًا من الـ router
    } on NoProfileException {
      _setError(l10n.theAccountIsNotActive);
    } on AuthRetryableFetchException {
      _setError(l10n.couldntReachTheServerCheck);
    } on AuthException catch (e) {
      _setError(
        e.code == 'invalid_credentials' || e.statusCode == '400'
            ? l10n.theUniversityCodeOrPassword
            : l10n.couldntSignInPleaseTry,
      );
    } catch (_) {
      _setError(l10n.couldntReachTheServerCheck);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _setError(String message) {
    if (mounted) setState(() => _error = message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // شريط الحبر فوق بنقشة الخاتم، والكارت نازل عليه زي ورقة على مكتب
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 260,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.brand.inkDeep,
                  border: Border(
                    bottom: BorderSide(color: context.brand.seal, width: 3),
                  ),
                ),
                child: CustomPaint(
                  painter: KhatamPattern(
                    color: context.brand.onInk.withValues(
                      alpha: context.brand.patternOpacity + 0.02,
                    ),
                    cell: 52,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: IconTheme(
                data: IconThemeData(color: context.brand.onInk),
                child: const LanguageButton(),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    shape: Brand.shape(
                      size: Brand.cutLarge + 6,
                      side: BorderSide(color: context.brand.hairline),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                      child: Form(
                        key: _formKey,
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(child: BrandMark.full(size: 88)),
                              const SizedBox(height: 12),
                              Text(
                                context.l10n.courseRegistrationSystem,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: context.brand.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context
                                    .l10n
                                    .facultyOfEngineeringModernUniversity,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 24),
                              TextFormField(
                                controller: _codeController,
                                enabled: !_loading,
                                autofocus: true,
                                textDirection: TextDirection.ltr,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.username],
                                decoration: InputDecoration(
                                  labelText: context.l10n.universityCode,
                                  prefixIcon: Icon(Icons.badge_outlined),
                                ),
                                validator: (v) {
                                  final code = v?.trim() ?? '';
                                  if (code.isEmpty) {
                                    return context.l10n.enterTheUniversityCode;
                                  }
                                  if (!_codePattern.hasMatch(code)) {
                                    return context.l10n.enterTheCodeOnlyWithout;
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (_) =>
                                    _passwordFocus.requestFocus(),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                enabled: !_loading,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                decoration: InputDecoration(
                                  labelText: context.l10n.password,
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? context.l10n.showPassword
                                        : context.l10n.hidePassword,
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                ),
                                validator: (v) => (v ?? '').isEmpty
                                    ? context.l10n.enterThePassword
                                    : null,
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 16),
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                              FilledButton(
                                onPressed: _loading ? null : _submit,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                child: _loading
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(context.l10n.signIn),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
