import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth_state.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';
import '../home/home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController =
      TextEditingController();

  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();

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
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(
      authViewModelProvider,
    );

    final isLoading = authState is AuthLoading;

    final String? authError =
        authState is AuthError
            ? authState.message
            : null;

    ref.listen<AuthState>(
      authViewModelProvider,
      (previous, next) {
        if (!mounted) return;

        if (next is AuthAuthenticated) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const HomeScreen(),
            ),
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
              vertical: 24,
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
                      CrossAxisAlignment
                          .stretch,
                  children: [

                    const SizedBox(height: 25),

                    Center(
                      child: Image.asset(
                        "assets/images/x_logo.jpg",
                        height: 42,
                      ),
                    ),

                    const SizedBox(height: 45),

                    Text(
                      "Sign in to X",
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 34,
                          ),
                    ),

                    const SizedBox(height: 18),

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
                                    .withOpacity(
                                        .12),
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            14),
                                border:
                                    Border.all(
                                  color: Colors
                                      .red,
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
                                        color: Colors
                                            .red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),

                    const SizedBox(height: 25),

                    CustomTextField(
                      controller:
                          emailController,
                      hintText: "Email",
                      keyboardType:
                          TextInputType
                              .emailAddress,
                      validator:
                          (value) {
                        if (value == null ||
                            value
                                .trim()
                                .isEmpty) {
                          return "Please enter your email";
                        }

                        if (!EmailValidator
                            .validate(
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
                      hintText:
                          "Password",
                      obscureText:
                          obscurePassword,
                      suffixIcon:
                          IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons
                                  .visibility_off
                              : Icons
                                  .visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword =
                                !obscurePassword;
                          });
                        },
                      ),
                      validator:
                          (value) {
                        if (value == null ||
                            value
                                .isEmpty) {
                          return "Please enter your password";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 32),
                                        PrimaryButton(
                      text: "Log in",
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
                            .login(
                              email: emailController.text
                                  .trim(),
                              password:
                                  passwordController.text,
                            );
                      },
                    ),

                    const SizedBox(height: 20),

                    TextButton(
                      onPressed: () {
                        // TODO: Forgot Password
                      },
                      child: const Text(
                        "Forgot password?",
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xff1D9BF0),
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    Row(
                      children: const [
                        Expanded(
                          child: Divider(
                            color: Color(0xff2F3336),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          child: Text(
                            "OR",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Color(0xff2F3336),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 35),

                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const RegisterScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize:
                            const Size(double.infinity, 54),

                        side: const BorderSide(
                          color: Color(0xff2F3336),
                        ),

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            999,
                          ),
                        ),
                      ),
                      child: const Text(
                        "Create account",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  "Don't have an account? ",
                            ),
                            WidgetSpan(
                              alignment:
                                  PlaceholderAlignment
                                      .middle,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Sign up",
                                  style: TextStyle(
                                    color: Color(
                                      0xff1D9BF0,
                                    ),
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

                    const SizedBox(height: 30),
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