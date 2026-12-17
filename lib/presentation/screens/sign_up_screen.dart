import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/firebase_config.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../blocs/auth_cubit.dart';
import '../blocs/auth_state.dart';
import '../widgets/app_text_field.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';

/// Sign-up with the brief's four validated fields.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    final AuthCubit cubit = context.read<AuthCubit>();
    await cubit.signUpWithEmail(
      fullName: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) {
      return;
    }
    if (cubit.state.status == AuthStatus.authenticated) {
      // The gate under this route now shows Home, so drop the form.
      Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create your account')),
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (BuildContext context, AuthState state) {
            // Same responsive rule as the login form: full width on a phone, a
            // centred readable column on anything wider.
            return Center(
              child: SizedBox(
                width: Responsive.contentWidth(context),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                    vertical: 18,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (!kFirebaseConfigured) ...<Widget>[
                          ErrorBanner(message: kDemoModeNotice),
                          const SizedBox(height: 16),
                        ],
                        AppTextField(
                          controller: _name,
                          label: 'Full name',
                          icon: Icons.person_outline_rounded,
                          textInputAction: TextInputAction.next,
                          validator: Validators.fullName,
                          enabled: !state.isBusy,
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _email,
                          label: 'Email',
                          icon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: Validators.email,
                          enabled: !state.isBusy,
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _password,
                          label: 'Password',
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.next,
                          validator: Validators.password,
                          enabled: !state.isBusy,
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _confirm,
                          label: 'Confirm password',
                          icon: Icons.lock_reset_rounded,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          validator: (String? value) =>
                              Validators.confirmPassword(value, _password.text),
                          enabled: !state.isBusy,
                          onSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 22),
                        PrimaryButton(
                          label: 'Create account',
                          icon: Icons.person_add_alt_1_rounded,
                          isBusy: state.isBusy,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
