import 'package:flutter/material.dart';

const expenseCategories = <String>[
  'Food',
  'Fuel',
  'Rent',
  'Shopping',
  'Entertainment',
  'Medical',
  'Travel',
  'EMI',
  'Education',
  'Bills',
  'Others',
];

const incomeCategories = <String>[
  'Salary',
  'Freelance',
  'Bonus',
  'Business',
  'Other income',
];

const paymentMethods = <String>[
  'UPI',
  'Credit Card',
  'Debit Card',
  'Cash',
  'Bank Transfer',
];

const categoryColors = <String, Color>{
  'Food': Color(0xFFFFB648),
  'Fuel': Color(0xFF8C7CF0),
  'Rent': Color(0xFF4E8DF5),
  'Shopping': Color(0xFFFF6F91),
  'Entertainment': Color(0xFFE76FCE),
  'Medical': Color(0xFFEF6461),
  'Travel': Color(0xFF23B5D3),
  'EMI': Color(0xFF6C63FF),
  'Education': Color(0xFF2BB673),
  'Bills': Color(0xFF00A896),
  'Others': Color(0xFF9AA4B2),
};

const categoryIcons = <String, IconData>{
  'Food': Icons.restaurant_rounded,
  'Fuel': Icons.local_gas_station_rounded,
  'Rent': Icons.home_work_rounded,
  'Shopping': Icons.shopping_bag_rounded,
  'Entertainment': Icons.movie_filter_rounded,
  'Medical': Icons.medical_services_rounded,
  'Travel': Icons.flight_takeoff_rounded,
  'EMI': Icons.account_balance_rounded,
  'Education': Icons.school_rounded,
  'Bills': Icons.receipt_long_rounded,
  'Others': Icons.category_rounded,
  'Salary': Icons.payments_rounded,
  'Freelance': Icons.laptop_mac_rounded,
  'Bonus': Icons.workspace_premium_rounded,
  'Business': Icons.storefront_rounded,
  'Other income': Icons.add_card_rounded,
};
