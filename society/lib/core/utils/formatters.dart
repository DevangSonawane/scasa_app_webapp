import 'package:intl/intl.dart';

class AppFormatters {
  // Currency Formatter (with Indian number format)
  static String currency(double amount) {
    final formatter = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
      locale: 'en_IN',
    );
    return formatter.format(amount);
  }
  
  // Number Formatter (with Indian number format)
  static String number(double number) {
    final formatter = NumberFormat('#,##,###', 'en_IN');
    return formatter.format(number);
  }
  
  // Date Formatter
  static String date(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }
  
  static String dateShort(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
  
  // Time Formatter
  static String time(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }
  
  // DateTime Formatter
  static String dateTime(DateTime date) {
    return DateFormat('MMM d, yyyy, h:mm a').format(date);
  }
  
  // Relative Time Formatter
  static String relativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  // Name Formatter (Title Case)
  static String name(String name) {
    if (name.isEmpty) return name;
    
    // Split by spaces and format each word
    final words = name.trim().split(RegExp(r'\s+'));
    final formattedWords = words.map((word) {
      if (word.isEmpty) return word;
      // Capitalize first letter, lowercase the rest
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();
    
    return formattedWords.join(' ');
  }
}

