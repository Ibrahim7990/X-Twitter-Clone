import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth_state.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';
import '../home/home_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends ConsumerState<RegisterScreen> {

  final _formKey = GlobalKey<FormState>();

  final usernameController =
      TextEditingController();

  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();

    usernameController.addListener(_clearError);
    emailController.addListener(_clearError);
    passwordController.addListener(_clearError);
  }

  void _clearError() {
    ref
        .read(authViewModelProvider.notifier)
        .clearError();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final authState =
        ref.watch(authViewModelProvider);

    final isLoading =
        authState is AuthLoading;

    final String? authError =
        authState is AuthError
            ? authState.message
            : null;

    ref.listen<AuthState>(
      authViewModelProvider,
      (previous, next) {

        if (!mounted) return;

        if (next is AuthAuthenticated) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const HomeScreen(),
            ),
            (_) => false,
          );
        }
      },
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 20,
            ),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: 420,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [

                    Row(
                      children: [

                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(
                            Icons.arrow_back,
                          ),
                        ),

                        const Spacer(),

                        Image.asset(
                          "assets/images/x_logo.jpg",
                          height: 34,
                        ),

                        const Spacer(),

                        const SizedBox(
                          width: 48,
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    Text(
                      "Create your account",
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight:
                                FontWeight.w800,
                            fontSize: 33,
                          ),
                    ),

                    const SizedBox(height: 24),

                    AnimatedSwitcher(
                      duration:
                          const Duration(
                        milliseconds: 250,
                      ),
                      child: authError == null
                          ? const SizedBox
                              .shrink()
                          : Container(
                              key: ValueKey(
                                  authError),
                              padding:
                                  const EdgeInsets
                                      .all(14),
                              decoration:
                                  BoxDecoration(
                                color: Colors.red
                                    .withOpacity(.12),
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            14),
                                border:
                                    Border.all(
                                  color:
                                      Colors.red,
                                ),
                              ),
                              child: Row(
                                children: [

                                  const Icon(
                                    Icons
                                        .error_outline,
                                    color:
                                        Colors.red,
                                  ),

                                  const SizedBox(
                                      width: 10),

                                  Expanded(
                                    child: Text(
                                      authError,
                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),

                    const SizedBox(height: 28),

                    CustomTextField(
                      controller:
                          usernameController,
                      hintText: "Username",
                      textInputAction:
                          TextInputAction.next,
                      validator: (value) {

                        if (value == null ||
                            value.trim().isEmpty) {
                          return "Please enter a username";
                        }

                        if (value.trim().length < 3) {
                          return "Username must be at least 3 characters";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    CustomTextField(
                      controller:
                          emailController,
                      hintText: "Email",
                      keyboardType:
                          TextInputType.emailAddress,
                      textInputAction:
                          TextInputAction.next,
                      validator: (value) {

                        if (value == null ||
                            value.trim().isEmpty) {
                          return "Please enter your email";
                        }

                        if (!EmailValidator.validate(
                            value.trim())) {
                          return "Please enter a valid email";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    CustomTextField(
                      controller:
                          passwordController,
                      hintText: "Password",
                      obscureText:
                          obscurePassword,

                      textInputAction:
                          TextInputAction.done,

                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword =
                                !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons
                                  .visibility_off
                              : Icons.visibility,
                        ),
                      ),

                      validator: (value) {

                        if (value == null ||
                            value.isEmpty) {
                          return "Please enter a password";
                        }

                        if (value.length < 6) {
                          return "Password must be at least 6 characters";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 24),
                                        RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Color(0xff71767B),
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                        children: [
                          const TextSpan(
                            text:
                                "By signing up, you agree to the ",
                          ),
                          WidgetSpan(
                            alignment:
                                PlaceholderAlignment.middle,
                            child: InkWell(
                              child: const Text(
                                "Terms of Service",
                                style: TextStyle(
                                  color: Color(0xff1D9BF0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(
                            text: ", ",
                          ),
                          WidgetSpan(
                            alignment:
                                PlaceholderAlignment.middle,
                            child: InkWell(
                              onTap: () {},
                              child: const Text(
                                "Privacy Policy",
                                style: TextStyle(
                                  color: Color(0xff1D9BF0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(
                            text:
                                ", and ",
                          ),
                          WidgetSpan(
                            alignment:
                                PlaceholderAlignment.middle,
                            child: InkWell(
                              onTap: () {},
                              child: const Text(
                                "Cookie Use",
                                style: TextStyle(
                                  color: Color(0xff1D9BF0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(
                            text: ".",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      text: "Create account",
                      isLoading: isLoading,
                      onPressed: () async {
                        FocusScope.of(context).unfocus();

                        if (!_formKey.currentState!
                            .validate()) {
                          return;
                        }

                        await ref
                            .read(
                              authViewModelProvider
                                  .notifier,
                            )
                            .register(
                              username:
                                  usernameController.text
                                      .trim(),
                              email: emailController.text
                                  .trim(),
                              password:
                                  passwordController.text,
                            );
                      },
                    ),

                    const SizedBox(height: 36),

                    Center(
                      child: RichText(
                        textAlign:
                            TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            color: Color(0xff71767B),
                            fontSize: 15,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  "Already have an account? ",
                            ),
                            WidgetSpan(
                              alignment:
                                  PlaceholderAlignment
                                      .middle,
                              child: InkWell(
                                onTap: () {
                                  Navigator.pop(
                                      context);
                                },
                                child: const Text(
                                  "Sign in",
                                  style: TextStyle(
                                    color: Color(
                                        0xff1D9BF0),
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}