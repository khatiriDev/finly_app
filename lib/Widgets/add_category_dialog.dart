import 'package:financial_app/Constants/categories.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddCategoryDialog extends StatefulWidget {
  final bool isIncome;
  final Function(String?) onCategoryAdded;

  const AddCategoryDialog({
    super.key,
    required this.isIncome,
    required this.onCategoryAdded,
  });

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  late TextEditingController categoryController;

  @override
  void initState() {
    super.initState();
    categoryController = TextEditingController();
  }

  @override
  void dispose() {
    categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text(
          "افزودن دسته‌بندی جدید",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
            color: theme.colorScheme.secondary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: categoryController,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: theme.colorScheme.secondary),
              maxLength: 20,
              decoration: InputDecoration(
                hintText: "نام دسته‌بندی...",
                hintStyle: TextStyle(color: Colors.blueGrey.withOpacity(0.6)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: widget.isIncome
                        ? theme.primaryColor
                        : theme.colorScheme.error,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: widget.isIncome
                        ? theme.primaryColor
                        : theme.colorScheme.error,
                  ),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 8.h,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              "دسته‌بندی‌های سفارشی (${widget.isIncome ? customIncomeIndices.length : customCostIndices.length}/5)",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
                color: theme.colorScheme.secondary,
              ),
            ),
            SizedBox(height: 8.h),
            if (widget.isIncome
                ? customIncomeIndices.isEmpty
                : customCostIndices.isEmpty)
              Text(
                "هنوز دسته‌بندی سفارشی اضافه نشده",
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.colorScheme.secondary.withOpacity(0.6),
                ),
              )
            else
              Container(
                constraints: BoxConstraints(maxHeight: 150.h),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.isIncome
                      ? customIncomeIndices.length
                      : customCostIndices.length,
                  itemBuilder: (context, index) {
                    final customIndices = widget.isIncome
                        ? customIncomeIndices.toList()
                        : customCostIndices.toList();
                    customIndices.sort();
                    final catIndex = customIndices[index];
                    final categoryName = widget.isIncome
                        ? incomeCategories[catIndex]
                        : costCategories[catIndex];

                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            categoryName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete,
                            size: 20.sp,
                            color: Colors.blueGrey,
                          ),
                          onPressed: () {
                            if (widget.isIncome) {
                              removeIncomeCategory(catIndex);
                            } else {
                              removeCostCategory(catIndex);
                            }
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'دسته‌بندی "$categoryName" حذف شد.',
                                  style: TextStyle(color: Colors.white),
                                ),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: theme.colorScheme.error,
                              ),
                            );
                            widget.onCategoryAdded(null);
                          },
                          constraints: BoxConstraints(),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "بستن",
              style: TextStyle(
                color: theme.colorScheme.secondary,
                fontSize: 14.sp,
              ),
            ),
          ),
          if ((widget.isIncome
                  ? customIncomeIndices.length
                  : customCostIndices.length) <
              MAX_CUSTOM_CATEGORIES)
            TextButton(
              onPressed: () {
                final categoryName = categoryController.text.trim();
                if (categoryName.isNotEmpty) {
                  if (widget.isIncome) {
                    addIncomeCategory(categoryName);
                  } else {
                    addCostCategory(categoryName);
                  }

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'دسته‌بندی "$categoryName" اضافه شد.',
                        style: TextStyle(color: Colors.white),
                      ),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: widget.isIncome
                          ? theme.primaryColor
                          : theme.colorScheme.error,
                    ),
                  );
                  widget.onCategoryAdded(categoryName);
                }
              },
              child: Text(
                "افزودن",
                style: TextStyle(
                  color: widget.isIncome
                      ? theme.primaryColor
                      : theme.colorScheme.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
