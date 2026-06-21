import 'package:intl/intl.dart';

class Helpers {
  static String formatDate(DateTime d) {
    return DateFormat('EEE, MMM d · h:mm a').format(d);
  }

  static String formatDateShort(DateTime d) {
    return DateFormat('MMM d, yyyy').format(d);
  }

  static String formatTime(DateTime d) {
    return DateFormat('h:mm a').format(d);
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.day == end.day &&
        start.month == end.month &&
        start.year == end.year) {
      return '${DateFormat('EEE, MMM d').format(start)} · ${DateFormat('h:mm a').format(start)} – ${DateFormat('h:mm a').format(end)}';
    }
    return '${DateFormat('MMM d').format(start)} – ${DateFormat('MMM d, yyyy').format(end)}';
  }

  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays > 30) return DateFormat('MMM d').format(d);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  static String formatPrice(double price) {
    if (price == 0) return 'Free';
    return 'Rs ${NumberFormat('#,###').format(price)}';
  }

  static String categoryEmoji(String category) {
    const map = {
      'Music': '🎵',
      'Tech': '💻',
      'Art': '🎨',
      'Sports': '⚽',
      'Food': '🍜',
      'Business': '💼',
      'Education': '🎓',
      'Health': '💚',
      'Other': '🎉',
    };
    return map[category] ?? '🎉';
  }

  static String initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isEmpty ? '?' : name[0].toUpperCase();
  }
}
