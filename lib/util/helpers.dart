String formatDateForDisplay(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);
  
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
  if (difference.inHours < 24) return '${difference.inHours}h ago';
  if (difference.inDays == 1) return 'Yesterday';
  if (difference.inDays < 7) return '${difference.inDays}d ago';
  return '${date.day}/${date.month}/${date.year}';
}

String extractTagsFromText(String text) {
  final tagRegex = RegExp(r'#(\w+)');
  final matches = tagRegex.allMatches(text);
  final tags = matches.map((match) => match.group(0)).whereType<String>().toList();
  return tags.join(' ');
}

bool isToday(DateTime date) {
  final now = DateTime.now();
  return date.year == now.year && date.month == now.month && date.day == now.day;
}

bool isYesterday(DateTime date) {
  final yesterday = DateTime.now().subtract(const Duration(days: 1));
  return date.year == yesterday.year && 
         date.month == yesterday.month && 
         date.day == yesterday.day;
}