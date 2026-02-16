import 'package:financial_app/Data/Models/cart.dart';
import 'package:financial_app/Screens/my_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:iranian_banks/iranian_banks.dart';
import 'package:page_transition/page_transition.dart';

Future<Map<String, String>?> showPaymentMethodBottomSheet(
  BuildContext context, {
  required String initialMethod,
  required String initialCartName,
  required bool isIncome,
}) {
  final parentContext = context;

  return showModalBottomSheet<Map<String, String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final theme = Theme.of(context);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: DraggableScrollableSheet(
          initialChildSize: 0.46,
          minChildSize: 0.25,
          maxChildSize: 0.7,
          builder: (_, controller) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48.w,
                    height: 6.h,
                    margin: EdgeInsets.symmetric(vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: controller,
                      child: PaymentMethodSelector(
                        selectedMethod: initialMethod,
                        selectedCartName: initialCartName,
                        isIncome: isIncome,
                        onChanged: (method, cartName) {
                          Navigator.of(
                            context,
                          ).pop({'method': method, 'cartName': cartName});
                        },
                      ),
                    ),
                  ),

                  ValueListenableBuilder(
                    valueListenable: Hive.box<Cart>('carts').listenable(),
                    builder: (context, Box<Cart> box, _) {
                      if (box.isEmpty) return SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.only(top: 12.h, bottom: 8.h),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isIncome
                                  ? theme.primaryColor
                                  : theme.colorScheme.error,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                              Navigator.of(parentContext).push(
                                MaterialPageRoute(
                                  builder: (_) => const MyCardsScreen(),
                                ),
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: Text(
                                'افزودن کارت جدید',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

class PaymentMethodSelector extends StatefulWidget {
  final String selectedMethod;
  final String selectedCartName;
  final Function(String method, String cartName) onChanged;
  final bool isIncome;

  const PaymentMethodSelector({
    required this.selectedMethod,
    required this.selectedCartName,
    required this.onChanged,
    this.isIncome = false,
    super.key,
  });

  @override
  State<PaymentMethodSelector> createState() => _PaymentMethodSelectorState();
}

class _PaymentMethodSelectorState extends State<PaymentMethodSelector> {
  late String _selectedMethod;

  @override
  void initState() {
    super.initState();
    _selectedMethod = widget.selectedMethod;
  }

  Color get _mainColor {
    final theme = Theme.of(context);
    return widget.isIncome ? theme.primaryColor : theme.colorScheme.error;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme.secondary;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
          child: Text(
            "روش پرداخت",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: theme,
            ),
          ),
        ),

        _buildPaymentOption("cash", "نقدی", Icons.attach_money),
        SizedBox(height: 6.h),

        _buildCardsSection(),
      ],
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData icon) {
    bool isSelected = _selectedMethod == value;
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = value;
        });
        widget.onChanged(value, "");
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected ? _mainColor.withOpacity(0.08) : Colors.transparent,
          border: Border.all(
            color: isSelected ? _mainColor : theme.colorScheme.secondary,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Container(
              width: 20.w,
              height: 20.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _mainColor : theme.colorScheme.secondary,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _mainColor,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 10.w),
            Icon(icon, size: 18.sp, color: theme.colorScheme.secondary),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
                color: theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardsSection() {
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: Hive.box<Cart>("carts").listenable(),
      builder: (context, Box<Cart> box, _) {
        if (box.isEmpty) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.error.withOpacity(0.08),
              border: Border.all(color: theme.colorScheme.error, width: 1.5),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: GestureDetector(
              onTap: () {
                context.pushTransition(
                  type: PageTransitionType.rightToLeft,
                  child: MyCardsScreen(),
                );
              },
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    size: 18.sp,
                    color: theme.colorScheme.error,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      "هیچ کارتی اضافه نشده - برای افزودن کارت کلیک کنید",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.sp,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: List.generate(box.length, (index) {
            Cart card = box.getAt(index)!;
            BankInfoView? bankInfo = IranianBanks.getBankFromCard(
              card.cartNumber,
            );

            return Column(
              children: [
                _buildCardPaymentOption(
                  card.name,
                  card.cartNumber,
                  bankInfo?.title ?? "نامشخص",
                ),
                if (index < box.length - 1) SizedBox(height: 6.h),
              ],
            );
          }),
        );
      },
    );
  }

  Widget _buildCardPaymentOption(
    String cartName,
    String cartNumber,
    String bankName,
  ) {
    bool isSelected = _selectedMethod == cartNumber;
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = cartNumber;
        });
        widget.onChanged(cartNumber, cartName);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? _mainColor.withOpacity(0.08) : Colors.transparent,
          border: Border.all(
            color: isSelected ? _mainColor : theme.colorScheme.secondary,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Container(
              width: 20.w,
              height: 20.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _mainColor : theme.colorScheme.secondary,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _mainColor,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 10.w),
            Icon(
              Icons.credit_card,
              size: 18.sp,
              color: theme.colorScheme.secondary,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cartName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "$bankName • ${cartNumber.substring(cartNumber.length - 4)}",
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: theme.colorScheme.secondary.withOpacity(0.75),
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
}
