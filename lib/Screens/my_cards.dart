import 'package:financial_app/Data/Models/cart.dart';
import 'package:financial_app/Widgets/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:iranian_banks/iranian_banks.dart';

class MyCardsScreen extends StatefulWidget {
  const MyCardsScreen({super.key});

  @override
  State<MyCardsScreen> createState() => _MyCardsScreenState();
}

class _MyCardsScreenState extends State<MyCardsScreen> {
  bool visibleCart = false;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: ElevatedButton(
          onPressed: () {
            showAddCardBottomSheet();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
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
                  'افزودن کارت جدید',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
                Icon(Icons.add, size: 28.sp),
              ],
            ),
          ),
        ),
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          centerTitle: true,
          title: Text(
            "کارت‌های من",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
              color: theme.colorScheme.secondary,
            ),
          ),
          leading: BackButtonWidget(color: theme.colorScheme.secondary),
          actions: [
            Visibility(
              visible: Hive.box<Cart>("carts").isNotEmpty,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    visibleCart = !visibleCart;
                  });
                },
                icon: Icon(
                  visibleCart ? Icons.visibility_off : Icons.visibility,
                  color: theme.colorScheme.secondary,
                  size: 28.sp,
                ),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height / 9,
          ),
          child: ValueListenableBuilder(
            valueListenable: Hive.box<Cart>("carts").listenable(),
            builder: (context, Box<Cart> box, _) {
              if (box.isEmpty) {
                return Center(child: emptyView());
              } else {
                List<MapEntry<int, Cart>> sortedCards = [];
                for (int i = 0; i < box.length; i++) {
                  sortedCards.add(MapEntry(i, box.getAt(i)!));
                }
                sortedCards.sort((a, b) => b.value.isDefault ? 1 : -1);

                return ListView.builder(
                  itemCount: sortedCards.length,
                  itemBuilder: (context, sortedIndex) {
                    int index = sortedCards[sortedIndex].key;
                    Cart card = sortedCards[sortedIndex].value;
                    BankInfoView? bankInfo = IranianBanks.getBankFromCard(
                      card.cartNumber,
                    );
                    return Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 20.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.primary.withOpacity(0.8),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withOpacity(
                                    0.1,
                                  ),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      bankInfo!.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(6.w),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      child: bankInfo.logoBuilder(
                                        width: 26.w,
                                        height: 26.w,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  formatCardNumber(card.cartNumber),
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24.sp,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  card.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            button(
                              Icons.edit_outlined,
                              onPressed: () => editCard(card, index),
                            ),
                            button(
                              card.isDefault ? Icons.star : Icons.star_outline,
                              onPressed: () => setDefaultCard(index),
                              isDefault: card.isDefault,
                            ),
                            button(
                              Icons.delete_outline,
                              onPressed: () => deleteCard(index),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                      ],
                    );
                  },
                );
              }
            },
          ),
        ),
      ),
    );
  }

  String formatCardNumber(String cardNumber) {
    if (visibleCart) {
      String formatted = '';
      for (int i = 0; i < cardNumber.length; i++) {
        formatted += cardNumber[i];
        if ((i + 1) % 4 == 0 && i + 1 != cardNumber.length) {
          formatted += ' ';
        }
      }
      return formatted;
    } else {
      String formatted = cardNumber.replaceAll(' ', '');
      return '${formatted.substring(0, 4)} **** **** ${formatted.substring(12)}';
    }
  }

  GestureDetector button(
    IconData icon, {
    required VoidCallback onPressed,
    bool isDefault = false,
  }) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: isDefault
              ? Colors.amber.withOpacity(0.9)
              : theme.colorScheme.primary.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isDefault ? Colors.amber : theme.colorScheme.primary)
                  .withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24.sp),
      ),
    );
  }

  Widget emptyView() {
    final theme = Theme.of(context).colorScheme.secondary;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset("assets/images/empty-state.svg", width: 250.w),
        SizedBox(height: 12.h),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "هیچ کارتی اضافه نشده است! برای افزودن کارت جدید، روی دکمه زیر کلیک کنید.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
              color: theme.withOpacity(0.8),
            ),
          ),
        ),
      ],
    );
  }

  void showAddCardBottomSheet() {
    final formKey = GlobalKey<FormState>();
    TextEditingController nameCtrl = TextEditingController();
    TextEditingController numberCtrl = TextEditingController();
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              right: 16,
              left: 16,
              top: 20,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "افزودن کارت",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),

                  TextFormField(
                    controller: nameCtrl,
                    maxLength: 22,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "نام صاحب کارت را وارد کنید";
                      }
                      if (value.length < 6) {
                        return "نام صاحب کارت باید حداقل 6 کاراکتر باشد";
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      counterText: "",
                      labelText: "نام صاحب کارت",
                      labelStyle: TextStyle(color: theme.colorScheme.secondary),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.75),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),

                  TextFormField(
                    controller: numberCtrl,
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.number,
                    inputFormatters: [CardNumberFormatter()],
                    validator: (value) {
                      String numeric = value!.replaceAll(" ", "");
                      if (numeric.length != 16) {
                        return "شماره کارت باید 16 رقم باشد";
                      }
                      if (!(IranianBanks.getBankFromCard(numeric) != null)) {
                        return "شماره کارت معتبر نیست";
                      }
                      var box = Hive.box<Cart>("carts");
                      bool exists = box.values.any(
                        (card) => card.cartNumber == numeric,
                      );
                      if (exists) {
                        return "این شماره کارت قبلاً ثبت شده است";
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: "شماره کارت",
                      labelStyle: TextStyle(color: theme.colorScheme.secondary),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.75),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: Size(double.infinity, 48),
                    ),
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        await addCard(
                          nameCtrl.text,
                          numberCtrl.text.replaceAll(" ", ""),
                        );
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      "افزودن",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> addCard(
    String name,
    String cardNumber, {
    bool isDefault = false,
  }) async {
    var box = Hive.box<Cart>("carts");

    if (box.isEmpty) {
      isDefault = true;
    }

    if (isDefault) {
      for (var i = 0; i < box.length; i++) {
        Cart c = box.getAt(i)!;
        c.isDefault = false;
        box.putAt(i, c);
      }
    }

    Cart newCard = Cart(name, cardNumber, isDefault);

    await box.add(newCard);

    setState(() {});
  }

  Future<void> deleteCard(int index) async {
    var box = Hive.box<Cart>("carts");
    Cart deletedCard = box.getAt(index)!;
    await box.deleteAt(index);
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ' کارت ${deletedCard.name} حذف شد',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
            color: Colors.white,
          ),
        ),
        backgroundColor: theme.colorScheme.error,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );

    setState(() {});
  }

  void editCard(Cart card, int index) {
    final theme = Theme.of(context);
    final formKey = GlobalKey<FormState>();
    TextEditingController nameCtrl = TextEditingController(text: card.name);
    TextEditingController numberCtrl = TextEditingController(
      text: formatCardNumberForEdit(card.cartNumber),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              right: 16,
              left: 16,
              top: 20,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "ویرایش کارت",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: nameCtrl,
                    maxLength: 22,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "نام صاحب کارت را وارد کنید";
                      }
                      if (value.length < 6) {
                        return "نام صاحب کارت باید حداقل 6 کاراکتر باشد";
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      counterText: "",
                      labelText: "نام صاحب کارت",
                      labelStyle: TextStyle(color: theme.colorScheme.secondary),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.75),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: numberCtrl,
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.number,
                    inputFormatters: [CardNumberFormatter()],
                    validator: (value) {
                      String numeric = value!.replaceAll(" ", "");
                      if (numeric.length != 16) {
                        return "شماره کارت باید 16 رقم باشد";
                      }
                      if (!(IranianBanks.getBankFromCard(numeric) != null)) {
                        return "شماره کارت معتبر نیست";
                      }
                      var box = Hive.box<Cart>("carts");
                      bool exists = box.values.any(
                        (c) =>
                            c.cartNumber == numeric &&
                            c.cartNumber != card.cartNumber,
                      );
                      if (exists) {
                        return "این شماره کارت قبلاً ثبت شده است";
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: "شماره کارت",
                      labelStyle: TextStyle(color: theme.colorScheme.secondary),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.75),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: Size(double.infinity, 48),
                    ),
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        await updateCard(
                          index,
                          nameCtrl.text,
                          numberCtrl.text.replaceAll(" ", ""),
                        );
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      "ذخیره تغییرات",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> updateCard(int index, String name, String cardNumber) async {
    var box = Hive.box<Cart>("carts");
    Cart updatedCard = Cart(name, cardNumber, box.getAt(index)!.isDefault);
    await box.putAt(index, updatedCard);
    setState(() {});
  }

  String formatCardNumberForEdit(String cardNumber) {
    String formatted = '';
    for (int i = 0; i < cardNumber.length; i++) {
      formatted += cardNumber[i];
      if ((i + 1) % 4 == 0 && i + 1 != cardNumber.length) {
        formatted += ' ';
      }
    }
    return formatted;
  }

  Future<void> setDefaultCard(int index) async {
    final theme = Theme.of(context);
    var box = Hive.box<Cart>("carts");

    for (var i = 0; i < box.length; i++) {
      Cart c = box.getAt(i)!;
      c.isDefault = false;
      await box.putAt(i, c);
    }

    Cart selectedCard = box.getAt(index)!;
    selectedCard.isDefault = true;
    await box.putAt(index, selectedCard);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'کارت ${selectedCard.name} به عنوان کارت اصلی تنظیم شد',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
        backgroundColor: theme.colorScheme.primary,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );

    setState(() {});
  }
}

class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(' ', '');

    String newString = '';
    for (int i = 0; i < digits.length; i++) {
      newString += digits[i];
      if ((i + 1) % 4 == 0 && i + 1 != digits.length) {
        newString += ' ';
      }
    }

    return TextEditingValue(
      text: newString,
      selection: TextSelection.collapsed(offset: newString.length),
    );
  }
}
