import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_docs_clone/auth_repository.dart/auth_repository.dart';
import 'package:google_docs_clone/widget/custom_button.dart';
// import 'package:google_sign_in_web/web_only.dart';
// import 'package:google_sign_in/google_sign_in.dart';

import 'package:routemaster/routemaster.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});
  void signInWithGoogle(WidgetRef ref, BuildContext context) async {
    final sMessenger = ScaffoldMessenger.of(context);
    final navigator = Routemaster.of(context);
    final errorModel = await ref
        .read(authRepositoryProvider)
        .signInWithGoogle();
    if (errorModel.error == null) {
      ref.read(userProvider.notifier).update((state) => errorModel.data);
      navigator.push('/');
    } else {
      // print(errorModel.error);
      sMessenger.showSnackBar(SnackBar(content: Text(errorModel.error!)));
    }
  }

  void signInOnWeb() {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -120,
              left: 250,
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/sphere.png'),
                  ),
                  shape: BoxShape.circle,
                  // gradient: RadialGradient(
                  //   colors: [Colors.white, Colors.deepPurpleAccent[700]!],
                  // ),
                ),
              ),
            ),
            Positioned(
              right: 250,
              bottom: -120,
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/sphere.png'),
                  ),
                  shape: BoxShape.circle,
                  // gradient: RadialGradient(
                  //   colors: [Colors.white, Colors.deepPurpleAccent[700]!],
                  // ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClipRRect(
                // clipBehavior: Clip.none,
                borderRadius: BorderRadiusGeometry.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                  child: Container(
                    constraints: BoxConstraints(maxWidth: 400),
                    height: 350,
                    margin: EdgeInsets.all(16),
                    width: double.infinity,
                    padding: EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      // border: Border.all(color: Colors.white),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/images/google.svg',
                          height: 40,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Sign in to docs',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(color: Colors.blue, blurRadius: 30),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // GoogleSignIn.instance.supportsAuthenticate()?
                        CustomButton(
                          text: 'CONTINUE WITH GOOGLE',
                          onTapped: () {
                            signInWithGoogle(ref, context);
                          },
                        ),
                        // const SizedBox(height: 16),
                        // CustomButton(
                        //   text: 'CONTINUE WITH GITHUB',
                        //   onTapped: () {},
                        // ),
                      ],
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
