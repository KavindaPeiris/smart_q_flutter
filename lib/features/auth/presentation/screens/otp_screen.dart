import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/models/session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/i18n.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final UserRole role;
  final String email;
  const OtpScreen({super.key, required this.role, required this.email});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otp = TextEditingController(text: '123456'); // dev default (web uses fixed OTP)
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.verifyOtp(
      role: widget.role,
      email: widget.email,
      otp: _otp.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (result.session != null) {
      await ref.read(sessionProvider.notifier).setSession(result.session!);
      if (!mounted) return;
      context.go(result.session!.homeRoute);
    } else {
      setState(() => _error = result.error ?? 'Invalid OTP');
    }
  }

  @override
  Widget build(BuildContext context) {
    const i18n = I18n('en');
    return Scaffold(
      appBar: AppBar(title: Text(i18n.t('otp'))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.sms_outlined, size: 56, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    i18n.t('otp'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.email,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dev OTP: 123456',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                  const SizedBox(height: 24),
                  if (_error != null) ...[
                    Text(_error!, style: const TextStyle(color: AppColors.danger)),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _otp,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      letterSpacing: 8,
                      fontWeight: FontWeight.w700,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: i18n.t('otp'),
                      hintText: '••••••',
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _loading ? null : _verify,
                    child: _loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(i18n.t('verify')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
