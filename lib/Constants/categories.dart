import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

// Default income categories - immutable
const List<String> _defaultIncomeCategories = [
  "حقوق",
  "پاداش",
  "پروژه",
  "کسب‌وکار",
  "سرمایه‌گذاری",
  "فروش",
  "اجاره",
  "هدیه",
  "مستمری",
  "بازپرداخت",
];

const List<IconData> _defaultIncomeIcons = [
  CupertinoIcons.money_dollar,
  CupertinoIcons.gift,
  CupertinoIcons.briefcase,
  CupertinoIcons.building_2_fill,
  CupertinoIcons.chart_bar,
  CupertinoIcons.shopping_cart,
  CupertinoIcons.lock,
  CupertinoIcons.gift,
  CupertinoIcons.creditcard,
  CupertinoIcons.arrow_turn_down_left,
];

// Default cost categories - immutable
const List<String> _defaultCostCategories = [
  "خوراک",
  "مسکن",
  "رفت‌وآمد",
  "خانه",
  "درمان",
  "ارتباطات",
  "پوشاک",
  "تفریح",
  "آموزش",
  "اقساط",
];

const List<IconData> _defaultCostIcons = [
  CupertinoIcons.cart,
  CupertinoIcons.home,
  CupertinoIcons.bus,
  CupertinoIcons.bed_double,
  CupertinoIcons.heart,
  CupertinoIcons.wifi,
  CupertinoIcons.tag,
  CupertinoIcons.game_controller,
  CupertinoIcons.book,
  CupertinoIcons.creditcard,
];

// Mutable categories
List<String> incomeCategories = List.from(_defaultIncomeCategories);
List<IconData> incomeIconCategories = List.from(_defaultIncomeIcons);

List<String> costCategories = List.from(_defaultCostCategories);
List<IconData> costIconCategories = List.from(_defaultCostIcons);

// Track custom categories (indices)
Set<int> customIncomeIndices = {};
Set<int> customCostIndices = {};

// Constants
const int MAX_CUSTOM_CATEGORIES = 5;

// Functions to manage categories
void addIncomeCategory(String categoryName) {
  if (!incomeCategories.contains(categoryName) &&
      customIncomeIndices.length < MAX_CUSTOM_CATEGORIES) {
    incomeCategories.add(categoryName);
    incomeIconCategories.add(Icons.category);
    customIncomeIndices.add(incomeCategories.length - 1);
    _saveCategoryData();
  }
}

void addCostCategory(String categoryName) {
  if (!costCategories.contains(categoryName) &&
      customCostIndices.length < MAX_CUSTOM_CATEGORIES) {
    costCategories.add(categoryName);
    costIconCategories.add(Icons.category);
    customCostIndices.add(costCategories.length - 1);
    _saveCategoryData();
  }
}

void removeIncomeCategory(int index) {
  if (customIncomeIndices.contains(index)) {
    incomeCategories.removeAt(index);
    incomeIconCategories.removeAt(index);
    customIncomeIndices.remove(index);
    // Update indices after removal
    customIncomeIndices = customIncomeIndices
        .map((i) => i > index ? i - 1 : i)
        .where((i) => i < incomeCategories.length)
        .toSet();
    _saveCategoryData();
  }
}

void removeCostCategory(int index) {
  if (customCostIndices.contains(index)) {
    costCategories.removeAt(index);
    costIconCategories.removeAt(index);
    customCostIndices.remove(index);
    // Update indices after removal
    customCostIndices = customCostIndices
        .map((i) => i > index ? i - 1 : i)
        .where((i) => i < costCategories.length)
        .toSet();
    _saveCategoryData();
  }
}

void _saveCategoryData() {
  try {
    if (!Hive.isBoxOpen('app_data')) {
      return;
    }
    final box = Hive.box<dynamic>('app_data');
    box.put('incomeCategories', incomeCategories);
    box.put('costCategories', costCategories);
    box.put('customIncomeIndices', customIncomeIndices.toList());
    box.put('customCostIndices', customCostIndices.toList());
  } catch (e) {
    // Handle Hive box not opened
  }
}

void loadCategoryData() {
  try {
    if (!Hive.isBoxOpen('app_data')) {
      return;
    }
    final box = Hive.box<dynamic>('app_data');

    // Load categories
    final savedIncome = box.get('incomeCategories') as List<dynamic>?;
    final savedCost = box.get('costCategories') as List<dynamic>?;

    if (savedIncome != null) {
      incomeCategories = List<String>.from(savedIncome);
    } else {
      incomeCategories = List.from(_defaultIncomeCategories);
    }

    if (savedCost != null) {
      costCategories = List<String>.from(savedCost);
    } else {
      costCategories = List.from(_defaultCostCategories);
    }

    // Ensure icon lists match the categories length. Custom categories use a
    // generic category icon. This prevents a mismatch where there are more
    // categories than icons (which caused the UI to show the "add category"
    // button for items that actually exist).
    incomeIconCategories = List<IconData>.from(_defaultIncomeIcons);
    if (incomeCategories.length > incomeIconCategories.length) {
      final diff = incomeCategories.length - incomeIconCategories.length;
      for (int i = 0; i < diff; i++) {
        incomeIconCategories.add(Icons.category);
      }
    } else if (incomeCategories.length < incomeIconCategories.length) {
      incomeIconCategories = incomeIconCategories.sublist(
        0,
        incomeCategories.length,
      );
    }

    costIconCategories = List<IconData>.from(_defaultCostIcons);
    if (costCategories.length > costIconCategories.length) {
      final diff = costCategories.length - costIconCategories.length;
      for (int i = 0; i < diff; i++) {
        costIconCategories.add(Icons.category);
      }
    } else if (costCategories.length < costIconCategories.length) {
      costIconCategories = costIconCategories.sublist(0, costCategories.length);
    }

    // Load custom category indices
    final savedCustomIncome = box.get('customIncomeIndices') as List<dynamic>?;
    final savedCustomCost = box.get('customCostIndices') as List<dynamic>?;

    customIncomeIndices = savedCustomIncome != null
        ? Set<int>.from(savedCustomIncome.cast<int>())
        : {};

    customCostIndices = savedCustomCost != null
        ? Set<int>.from(savedCustomCost.cast<int>())
        : {};
  } catch (e) {
    // Handle Hive box not opened - use defaults
    incomeCategories = List.from(_defaultIncomeCategories);
    costCategories = List.from(_defaultCostCategories);
    customIncomeIndices = {};
    customCostIndices = {};
  }
}
