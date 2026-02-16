import 'package:financial_app/Data/Services/biometric.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SecurityBottomSheet extends StatefulWidget {
  final bool isFingerprintEnabled;
  final Function(bool) onFingerprintChanged;

  const SecurityBottomSheet({
    super.key,
    required this.isFingerprintEnabled,
    required this.onFingerprintChanged,
  });

  @override
  State<SecurityBottomSheet> createState() => _SecurityBottomSheetState();
}

class _SecurityBottomSheetState extends State<SecurityBottomSheet> {
  late bool _localFingerprintEnabled;
  final BiometricServices _biometricServices = BiometricServices();
  bool _isBiometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _localFingerprintEnabled = widget.isFingerprintEnabled;
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    final available = await _biometricServices.isBiometricAvailable();
    setState(() {
      _isBiometricAvailable = available;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value && _isBiometricAvailable) {
      // Try to authenticate
      try {
        final isAuthenticated = await _biometricServices.authenticate();
        if (isAuthenticated) {
          await _biometricServices.enableBiometric(true);
          if (mounted) {
            setState(() {
              _localFingerprintEnabled = true;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _localFingerprintEnabled = false;
            });
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('خطا در احراز هویت: $e')));
          setState(() {
            _localFingerprintEnabled = false;
          });
        }
      }
    } else {
      await _biometricServices.enableBiometric(false);
      if (mounted) {
        setState(() {
          _localFingerprintEnabled = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Text(
                "تنظیمات امنیتی",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                  color: theme.colorScheme.secondary,
                ),
              ),
              SizedBox(height: 24.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: theme.colorScheme.surface.withOpacity(0.6),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.fingerprint,
                        color: theme.colorScheme.primary,
                        size: 24.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "احراز هویت با اثر انگشت",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                          if (!_isBiometricAvailable)
                            Text(
                              "دستگاه شما از اثر انگشت پشتیبانی نمی‌کند",
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: theme.colorScheme.error,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Transform.scale(
                      scale: 0.85,
                      child: CupertinoSwitch(
                        value: _isBiometricAvailable
                            ? _localFingerprintEnabled
                            : false,
                        onChanged: _isBiometricAvailable
                            ? _toggleBiometric
                            : null,
                        activeColor: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                  onPressed: () {
                    widget.onFingerprintChanged(_localFingerprintEnabled);
                    Navigator.pop(context);
                  },
                  child: Text(
                    "تایید",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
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
