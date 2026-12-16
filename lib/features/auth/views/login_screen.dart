import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Authentication screen matching the Total-X Figma design.
/// Responsive across small phones, tablets, landscape, and large font scales.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const Color _brandBlue = Color(0xFF0E5A8A);
  static const Color _linkBlue = Color(0xFF5DA9E9);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.darkStatusBarOverlay,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.errorRed,
                  ),
                );
            }
          },
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: MediaQuery.paddingOf(context).top,
                color: AppColors.primaryBlack,
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: LayoutBuilder(
            builder: (context, constraints) {
              final imageHeight = (constraints.maxHeight * 0.7).clamp(130.0, 230.0);
              final imageWidth = (constraints.maxWidth * .8).clamp(180.0, 300.0);

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.w(context, 22),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: Responsive.maxContentWidth(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: Responsive.h(context, 28)),
                            Text(
                              'Login or create an Account',
                              style: TextStyle(
                                fontSize: Responsive.sp(context, 20),
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Spacer(flex: 2),
                            SizedBox(height: Responsive.h(context, 16)),
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    'Welcome',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(context, 24),
                                      fontWeight: FontWeight.w500,
                                      color: _brandBlue,
                                      height: 1.25,
                                    ),
                                  ),
                                  Text(
                                    'TOTAL-X',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(context, 25),
                                      fontWeight: FontWeight.w600,
                                      color: _brandBlue,
                                      letterSpacing: 0.4,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: Responsive.h(context, 26)),
                            Center(
                              child: Image.asset(
                                'assets/images/login_center_image.png',
                                width: imageWidth,
                                height: imageHeight,
                                fit: BoxFit.contain,
                              ),
                            ),
                            SizedBox(height: Responsive.h(context, 20)),
                            const Spacer(flex: 2),
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final isLoading = state is AuthLoading;
                                final buttonHeight =
                                    Responsive.h(context, 50).clamp(46.0, 58.0);
                                final iconSize =
                                    Responsive.w(context, 20).clamp(18.0, 24.0);

                                return SizedBox(
                                  width: double.infinity,
                                  height: buttonHeight,
                                  child: OutlinedButton(
                                    onPressed: isLoading
                                        ? null
                                        : () => context.read<AuthBloc>().add(
                                              const AuthGoogleSignInRequested(),
                                            ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFDADCE0),
                                        width: 1,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: isLoading
                                        ? SizedBox(
                                            width: iconSize,
                                            height: iconSize,
                                            child:
                                                const CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              color: _brandBlue,
                                            ),
                                          )
                                        : FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Image.asset(
                                                  'assets/images/flat-color-icons_google.png',
                                                  width: iconSize,
                                                  height: iconSize,
                                                ),
                                                SizedBox(
                                                  width:
                                                      Responsive.w(context, 10),
                                                ),
                                                Text(
                                                  'Continue With Google',
                                                  style: TextStyle(
                                                    fontSize: Responsive.sp(
                                                      context,
                                                      14.5,
                                                    ),
                                                    fontWeight: FontWeight.w500,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: Responsive.h(context, 14)),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    fontSize: Responsive.sp(context, 13),
                                    color: const Color(0xFF4B5563),
                                    height: 1.45,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: "By Continuing, I agree to TotalX’s ",
                                    ),
                                    TextSpan(
                                      text: 'Terms and condition',
                                      style: TextStyle(
                                        color: _linkBlue,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    TextSpan(text: ' &\n'),
                                    TextSpan(
                                      text: 'privacy policy',
                                      style: TextStyle(
                                        color: _linkBlue,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: Responsive.h(context, 16)),
                            const Spacer(flex: 2),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
