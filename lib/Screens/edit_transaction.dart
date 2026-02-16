import 'dart:io';
import 'package:financial_app/Constants/categories.dart';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Data/Utils/number_formatter.dart';
import 'package:financial_app/Data/Services/image.dart';
import 'package:financial_app/Widgets/add_category_dialog.dart';
import 'package:financial_app/Widgets/back_button.dart';
import 'package:financial_app/Widgets/full_image.dart';
import 'package:financial_app/Widgets/payment_method.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

class EditTransactionScreen extends StatefulWidget {
  final Transaction transaction;
  final dynamic keyId;

  const EditTransactionScreen({
    super.key,
    required this.transaction,
    required this.keyId,
  });

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  String? selectedImagePath;
  String amountInWords = "";
  bool isIncome = true;
  int selectedCategory = 0;
  late Jalali selectedDate;
  late String selectedPaymentMethod;
  late String selectedCartName;

  final box = Hive.box<Transaction>('transactions');

  @override
  void initState() {
    super.initState();

    isIncome = widget.transaction.isIncome;
    selectedPaymentMethod = widget.transaction.paymentMethod;
    selectedCartName = widget.transaction.cartName;

    try {
      final number = widget.transaction.price;
      final formatted = NumberFormat('#,###').format(number).toPersianDigit();
      amountController.text = formatted;
    } catch (_) {
      amountController.text = "";
    }

    descriptionController.text = widget.transaction.description;

    selectedImagePath = widget.transaction.imagePath.isNotEmpty
        ? widget.transaction.imagePath
        : null;

    selectedDate = Jalali.fromDateTime(widget.transaction.date);

    final catList = isIncome ? incomeCategories : costCategories;
    final idx = catList.indexOf(widget.transaction.category);
    selectedCategory = idx >= 0 ? idx : 0;

    try {
      amountInWords = "${widget.transaction.price.toString().toWord()} تومان";
    } catch (_) {
      amountInWords = "";
    }

    amountController.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    amountController.removeListener(_onAmountChanged);
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    String cleanedNumber = amountController.text
        .replaceAll(RegExp(r','), '')
        .toEnglishDigit();
    if (cleanedNumber.isNotEmpty) {
      try {
        int number = int.parse(cleanedNumber);
        setState(() {
          amountInWords = "${number.toString().toWord()} تومان";
        });
      } catch (e) {
        setState(() => amountInWords = "");
      }
    } else {
      setState(() => amountInWords = "");
    }
  }

  Future<bool> _validateImage(String path) async {
    final theme = Theme.of(context);
    try {
      final file = File(path);
      if (!file.existsSync()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: isIncome
                ? theme.colorScheme.primary
                : theme.colorScheme.error,
            content: Text(
              'فایل تصویر پیدا نشد.',
              style: TextStyle(color: Colors.white),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }
      final bytes = file.lengthSync();
      const maxSize = 5 * 1024 * 1024;
      if (bytes > maxSize) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: isIncome
                ? theme.colorScheme.primary
                : theme.colorScheme.error,
            content: Text(
              'حجم تصویر نباید بیش از ۵ مگابایت باشد.',
              style: TextStyle(color: Colors.white),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }
      return true;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در پردازش تصویر.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
  }

  Future pickAndSetImage() async {
    String? imagePath = await ImageService().pickAndSaveImageFromGallery();
    if (imagePath == null) return;
    final valid = await _validateImage(imagePath);
    if (!valid) return;
    setState(() {
      selectedImagePath = imagePath;
    });
  }

  Future<void> saveChanges() async {
    String cleaned = amountController.text.replaceAll(',', '').toEnglishDigit();
    if (cleaned.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: isIncome
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
          content: Text(
            'لطفاً مبلغ را وارد کنید.',
            style: TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    int amount = int.tryParse(cleaned) ?? 0;
    if (amount < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: isIncome
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
          content: Text(
            'مبلغ نامعتبر است.',
            style: TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final updated = Transaction(
      widget.transaction.id,
      isIncome,
      amount,
      selectedDate.toDateTime(),
      isIncome
          ? incomeCategories[selectedCategory]
          : costCategories[selectedCategory],
      descriptionController.text,
      selectedImagePath ?? "",
      paymentMethod: selectedPaymentMethod,
      cartName: selectedCartName,
    );

    await box.put(widget.keyId, updated);

    Navigator.pop(context);
    Navigator.pop(context);
  }

  void _showAddCategoryDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AddCategoryDialog(
          isIncome: isIncome,
          onCategoryAdded: (categoryName) {
            setState(() {
              if (categoryName != null) {
                final categories = isIncome ? incomeCategories : costCategories;
                final index = categories.indexOf(categoryName);
                if (index >= 0) {
                  selectedCategory = index;
                }
              }
            });
          },
        );
      },
    );
  }

  Widget categoryItem(int index) {
    final theme = Theme.of(context);
    final categoryCount = isIncome
        ? incomeCategories.length
        : costCategories.length;
    final iconCount = isIncome
        ? incomeIconCategories.length
        : costIconCategories.length;

    if (index >= categoryCount || index >= iconCount) {
      return GestureDetector(
        onTap: () => _showAddCategoryDialog(),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 20.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Icon(Icons.add, size: 22.sp, color: theme.colorScheme.secondary),
              SizedBox(width: 4.w),
              Text(
                "افزودن دسته‌بندی",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final icon = isIncome
        ? incomeIconCategories[index]
        : costIconCategories[index];
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = index),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: selectedCategory == index
              ? (isIncome ? theme.primaryColor : theme.colorScheme.error)
              : theme.colorScheme.surface.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22.sp,
              color: selectedCategory == index
                  ? Colors.white
                  : theme.colorScheme.secondary,
            ),
            SizedBox(width: 8.w),
            Text(
              isIncome ? incomeCategories[index] : costCategories[index],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: selectedCategory == index
                    ? Colors.white
                    : theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarColor: isIncome ? theme.primaryColor : theme.colorScheme.error,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: Visibility(
            visible: MediaQuery.of(context).viewInsets.bottom == 0,
            child: ElevatedButton(
              onPressed: saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: isIncome
                    ? theme.primaryColor
                    : theme.colorScheme.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "ثبت تغییرات",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                      ),
                    ),
                    Icon(Icons.check_rounded, size: 28.sp),
                  ],
                ),
              ),
            ),
          ),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: isIncome
                    ? theme.primaryColor
                    : theme.colorScheme.error,
                centerTitle: true,
                title: Text(
                  "ویرایش تراکنش",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20.sp,
                    color: Colors.white,
                  ),
                ),
                leading: BackButtonWidget(),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'درآمد',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                              Transform.scale(
                                scale: 0.85,
                                child: CupertinoSwitch(
                                  thumbColor: theme.scaffoldBackgroundColor,
                                  trackColor: isIncome
                                      ? theme.primaryColor
                                      : theme.colorScheme.error,
                                  activeColor: isIncome
                                      ? theme.primaryColor
                                      : theme.colorScheme.error,
                                  value: !isIncome,
                                  onChanged: (state) {
                                    setState(() {
                                      isIncome = !state;

                                      selectedCategory = 0;
                                    });
                                  },
                                ),
                              ),
                              Text(
                                'هزینه',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                selectedDate.formatShortDate().toPersianDigit(),
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: theme.colorScheme.secondary
                                      .withOpacity(0.9),
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  Jalali? picked = await showPersianDatePicker(
                                    context: context,
                                    initialDate: selectedDate,
                                    firstDate: Jalali(1390, 1, 1),
                                    lastDate: Jalali.now(),
                                    textDirection: TextDirection.rtl,
                                    initialEntryMode:
                                        PersianDatePickerEntryMode.calendarOnly,
                                    builder: (context, child) {
                                      final Color mainColor = isIncome
                                          ? theme.primaryColor
                                          : theme.colorScheme.error;
                                      return Theme(
                                        data: ThemeData(
                                          fontFamily: "iransans",
                                          datePickerTheme: DatePickerThemeData(
                                            confirmButtonStyle: ButtonStyle(
                                              foregroundColor:
                                                  MaterialStatePropertyAll(
                                                    isIncome
                                                        ? theme.primaryColor
                                                        : theme
                                                              .colorScheme
                                                              .error,
                                                  ),
                                              textStyle: WidgetStatePropertyAll(
                                                TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: "iransans",
                                                ),
                                              ),
                                            ),
                                            backgroundColor:
                                                theme.scaffoldBackgroundColor,
                                            cancelButtonStyle: ButtonStyle(
                                              foregroundColor:
                                                  MaterialStatePropertyAll(
                                                    theme.colorScheme.secondary,
                                                  ),
                                              textStyle: WidgetStatePropertyAll(
                                                TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: "iransans",
                                                ),
                                              ),
                                            ),
                                          ),

                                          colorScheme: ColorScheme.light(
                                            primary: mainColor,
                                            onPrimary: Colors.white,
                                            surface: Colors.white,
                                            onSurface:
                                                theme.colorScheme.secondary,
                                            error: theme.colorScheme.error,
                                          ),
                                          textButtonTheme: TextButtonThemeData(
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  theme.colorScheme.primary,
                                            ),
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );

                                  if (picked != null) {
                                    setState(() {
                                      selectedDate = picked;
                                    });
                                  }
                                },
                                icon: Icon(
                                  Icons.calendar_month_outlined,
                                  size: 28.sp,
                                  color: theme.colorScheme.secondary
                                      .withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      TextField(
                        controller: amountController,
                        onChanged: (value) {},
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [NumberSeparatorFormatter()],
                        maxLength: 15,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp,
                          color: theme.colorScheme.secondary,
                        ),
                        decoration: InputDecoration(
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(
                              color: isIncome
                                  ? theme.primaryColor
                                  : theme.colorScheme.error,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(
                              color: isIncome
                                  ? theme.primaryColor
                                  : theme.colorScheme.error,
                            ),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 4.h,
                          ),
                          suffix: Text(
                            "تومان",
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.blueGrey[400],
                            ),
                          ),
                          hintText: "مبلغ تراکنش",
                          hintStyle: TextStyle(
                            fontSize: 15.sp,
                            color: Colors.blueGrey[300],
                          ),
                          counterText: "",
                        ),
                      ),
                      Visibility(
                        visible: amountInWords != "",
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 8.h, top: 6.h),
                          child: Text(
                            amountInWords,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    "دسته بندی",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    height: 70.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) => categoryItem(index),
                      itemCount:
                          (isIncome
                              ? incomeCategories.length
                              : costCategories.length) +
                          1,
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "توضیحات",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextField(
                        controller: descriptionController,
                        maxLength: 64,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: "توضیحی کوتاه درباره تراکنش...",
                          hintStyle: TextStyle(
                            fontSize: 15.sp,
                            color: Colors.blueGrey.withOpacity(0.8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(
                              color: isIncome
                                  ? theme.primaryColor
                                  : theme.colorScheme.error,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(
                              color: isIncome
                                  ? theme.primaryColor
                                  : theme.colorScheme.error,
                            ),
                          ),
                          counterText: "",
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverVisibility(
                visible: selectedImagePath != null,
                sliver: SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      "رسید یا عکس",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: selectedImagePath == null
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: TextButton(
                          onPressed: pickAndSetImage,
                          style: TextButton.styleFrom(
                            overlayColor: isIncome
                                ? theme.primaryColor
                                : theme.colorScheme.error,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_size_select_actual_outlined,
                                color: theme.colorScheme.secondary.withOpacity(
                                  0.8,
                                ),
                                size: 22.sp,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "افزودن رسید یا عکس",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                  color: theme.colorScheme.secondary
                                      .withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.only(bottom: 24.h),
                        child: GestureDetector(
                          onTap: () async {
                            String? imagePath = await ImageService()
                                .pickAndSaveImageFromGallery();
                            if (imagePath == null) return;
                            final valid = await _validateImage(imagePath);
                            if (!valid) return;
                            setState(() {
                              selectedImagePath = imagePath;
                            });
                          },
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FullImageScreen(selectedImagePath!),
                                ),
                              );
                            },
                            child: Center(
                              child: Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  Container(
                                    width: 160.w,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.r),
                                      color: theme.colorScheme.secondary
                                          .withOpacity(0.08),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12.r),
                                      child: Image.file(
                                        File(selectedImagePath!),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 6.w,
                                    top: 6.h,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(
                                          () => selectedImagePath = null,
                                        );
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(6.w),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.surface
                                              .withOpacity(0.85),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          size: 18.sp,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                sliver: SliverToBoxAdapter(
                  child: GestureDetector(
                    onTap: () async {
                      final res = await showPaymentMethodBottomSheet(
                        context,
                        initialMethod: selectedPaymentMethod,
                        initialCartName: selectedCartName,
                        isIncome: isIncome,
                      );
                      if (res != null) {
                        setState(() {
                          selectedPaymentMethod = res['method'] ?? 'cash';
                          selectedCartName = res['cartName'] ?? '';
                        });
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isIncome
                              ? theme.primaryColor
                              : theme.colorScheme.error,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selectedPaymentMethod == 'cash'
                                ? Icons.attach_money
                                : Icons.credit_card,
                            color: isIncome
                                ? theme.primaryColor
                                : theme.colorScheme.error,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              selectedPaymentMethod == 'cash'
                                  ? 'روش پرداخت: نقدی'
                                  : 'روش پرداخت: $selectedCartName',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.expand_less,
                            color: theme.colorScheme.secondary.withOpacity(0.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.only(bottom: 120.h),
                sliver: SliverToBoxAdapter(child: SizedBox()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
