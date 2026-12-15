import 'package:intl/intl.dart';

class Helpers {
  static String formatPrice(num amount) {
    return 'Rs. ${NumberFormat('#,##0').format(amount)}';
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd MMM, hh:mm a').format(date);
  }

  static String orderStatusLabel(String status) {
    switch (status) {
      case 'received':
        return 'Received';
      case 'preparing':
        return 'Preparing';
      case 'ready':
        return 'Ready';
      case 'delivered':
        return 'Delivered';
      default:
        return status;
    }
  }

  static bool isValidEmail(String email) {
    return RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(email);
  }

  static bool isValidPhone(String phone) {
    return RegExp(r'^03\d{9}$').hasMatch(phone);
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static num calculateCartTotal(List<Map<String, dynamic>> items) {
    return items.fold<num>(
      0,
          (sum, item) => sum + ((item['price'] as num) * (item['quantity'] as num)),
    );
  }
}