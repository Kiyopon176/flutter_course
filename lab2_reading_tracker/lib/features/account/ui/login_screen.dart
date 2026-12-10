import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/app/routes.dart';
import '../../../core/widgets/busy_button.dart';
import '../state/auth_model.dart';

/// Sign in. Validation beside the fields, a disabled button while the
/// request is in flight, and the server's own error under the form.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthModel>().signIn(
      _username.text,
      _password.text,
    );
    if (!ok || !mounted) return;
    await Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthModel, bool>((m) => m.busy);
    final error = context.select<AuthModel, ApiException?>((m) => m.error);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.auto_stories, size: 64),
                  const SizedBox(height: 8),
                  Text(
                    'Shelf Life',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 32),
                  ..._fields(),
                  const SizedBox(height: 16),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        apiErrorText(error),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  BusyButton(busy: busy, onPressed: _submit, label: 'Sign in'),
                  const SizedBox(height: 12),
                  const Text(
                    'Demo account: emilys / emilyspass',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => [
    TextFormField(
      controller: _username,
      decoration: const InputDecoration(labelText: 'Username'),
      autofillHints: const [AutofillHints.username],
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (v) =>
          (v == null || v.trim().length < 3) ? 'At least 3 characters' : null,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _password,
      decoration: const InputDecoration(labelText: 'Password'),
      obscureText: true,
      autofillHints: const [AutofillHints.password],
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submit(),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (v) =>
          (v == null || v.length < 6) ? 'At least 6 characters' : null,
    ),
  ];
}
