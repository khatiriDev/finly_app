import 'package:financial_app/Screens/home.dart';
import 'package:financial_app/Screens/onboarding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:financial_app/Data/Services/biometric.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:page_transition/page_transition.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final BiometricServices biometric = BiometricServices();
  bool showFingerButton = false;
  bool loading = true;

  @override
  void initState() {
    _checkOnboardingThenStatus();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.primaryColor,
      body: Center(
        child: loading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  logo(),

                  SpinKitThreeBounce(size: 40.sp, color: Colors.white),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  logo(),

                  GestureDetector(
                    onTap: _authenticate,
                    child: Column(
                      children: [
                        Icon(
                          Icons.fingerprint,
                          size: 64.sp,
                          color: Colors.white,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "ورود با اثرانگشت",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Column logo() {
    double imageSize = MediaQuery.of(context).size.width / 1.75;
    return Column(
      children: [
        Image.asset(
          "assets/images/financial_logo.png",
          height: imageSize,
          width: imageSize,
        ),
        Text(
          "Finly | فینلی",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 28.sp,
            color: Colors.grey.shade300,
            shadows: [Shadow(blurRadius: 100, color: Colors.greenAccent)],
          ),
        ),
      ],
    );
  }

  Future<void> _checkStatus() async {
    bool enabled = await biometric.isEnabled();
    await Future.delayed(const Duration(milliseconds: 1500));
    if (enabled) {
      setState(() {
        showFingerButton = true;
        loading = false;
      });

      _authenticate();
    } else {
      _navigateToHome();
    }
  }

  Future<void> _checkOnboardingThenStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('seenOnboarding') ?? false;
    if (!seen) {
      // show onboarding
      Navigator.of(context).pushReplacement(
        PageTransition(
          type: PageTransitionType.rightToLeft,
          child: const OnboardingScreen(),
        ),
      );
      return;
    }

    await _checkStatus();
  }

  Future<void> _authenticate() async {
    bool success = await biometric.authenticate();
    if (success) {
      _navigateToHome();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              "اثرانگشت به درستی وارد نشد",
              style: TextStyle(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _navigateToHome() {
    context.pushReplacementTransition(
      type: PageTransitionType.bottomToTop,
      child: HomeScreen(),
    );
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarColor: Colors.white,
      ),
    );
  }
}
