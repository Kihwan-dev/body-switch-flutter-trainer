import 'package:body_switch_flutter_trainer/core/di/providers.dart';
import 'package:body_switch_flutter_trainer/core/presentation/main_screen.dart';
import 'package:body_switch_flutter_trainer/features/auth/presentation/viewmodels/login_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  final bool _isPasswordVisible = false;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 상단 여백 (로고를 약간 위로)
                      SizedBox(height: constraints.maxHeight * 0.3),

                      // Body Switch 로고

                      SvgPicture.asset(
                        'assets/icons/ic_main_text_logo.svg',
                        height: 30,
                        fit: BoxFit.contain,
                      ),
                      // Image.asset(
                      //   'assets/images/ic_main_logo.png',
                      //   height: 40,
                      //   fit: BoxFit.contain,
                      //   errorBuilder: (context, error, stackTrace) {
                      //     return Text(
                      //       'Body Switch',
                      //       style: TextStyle(
                      //         fontSize: 32,
                      //         fontWeight: FontWeight.bold,
                      //         color: AppColors.primary,
                      //       ),
                      //     );
                      //   },
                      // ),

                      // 로고와 입력 필드 사이 여백
                      SizedBox(height: constraints.maxHeight * 0.2),

                      // 입력 필드와 버튼
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 아이디 입력
                            TextFormField(
                              controller: _idController,
                              decoration: InputDecoration(
                                hintText: '아이디를 입력하여 주세요.',
                                hintStyle: TextStyle(color: AppColors.color94, fontSize: 16),
                                filled: true,
                                fillColor: AppColors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: AppColors.colorDe, width: 0.7),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: AppColors.colorDe, width: 0.7),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: AppColors.primary, width: 1),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                suffixIcon: _idController.text.isNotEmpty
                                    ? IconButton(
                                        icon: SvgPicture.asset(
                                          'assets/icons/ic_clear_text.svg',
                                          width: 20,
                                          height: 20,
                                        ),
                                        onPressed: () {
                                          _idController.clear();
                                          setState(() {});
                                        },
                                      )
                                    : null,
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                            ),
                            const SizedBox(height: 10),

                            // 비밀번호 입력
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible,
                              decoration: InputDecoration(
                                hintText: '비밀번호를 입력하여 주세요.',
                                hintStyle: TextStyle(color: AppColors.color94, fontSize: 16),
                                filled: true,
                                fillColor: AppColors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: AppColors.colorDe, width: 0.7),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: AppColors.colorDe, width: 0.7),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: AppColors.primary, width: 1),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                suffixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_passwordController.text.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(Icons.clear, size: 20, color: AppColors.color94),
                                        onPressed: () {
                                          _passwordController.clear();
                                          setState(() {});
                                        },
                                      ),
                                  ],
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                            ),
                            const SizedBox(height: 16),

                            // 로그인 버튼
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final router = GoRouter.of(context);
                                  final messenger = ScaffoldMessenger.of(context);
                                  if (!(_formKey.currentState?.validate() ?? false)) return;

                                  final ok = await ref.read(loginViewModelProvider.notifier).login(
                                        username: _idController.text.trim(),
                                        password: _passwordController.text.trim(),
                                      );

                                  if (!mounted) return;

                                  if (ok) {
                                    ref.read(postLoginHomeRefreshProvider.notifier).state = true;
                                    ref.read(selectedTabIndexProvider.notifier).state = 0;
                                    router.go("/main");
                                    return;
                                  }

                                  final error = ref.read(loginViewModelProvider).error;
                                  if (error != null) {
                                    messenger.showSnackBar(
                                      SnackBar(content: Text(error)),
                                    );
                                    ref.read(loginViewModelProvider.notifier).clearError();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  '로그인',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 하단 여백
                      SizedBox(height: constraints.maxHeight * 0.3),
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
}
