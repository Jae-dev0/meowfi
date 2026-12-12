String formatUptime(Duration uptime) {
  if (uptime.inMinutes < 1) return 'Less than a minute';
  final days = uptime.inDays;
  final hours = uptime.inHours.remainder(24);
  final minutes = uptime.inMinutes.remainder(60);

  if (days > 0) {
    if (hours > 0) return '$days d $hours h';
    return '$days d';
  }
  if (hours > 0) {
    if (minutes > 0) return '$hours h $minutes m';
    return '$hours h';
  }
  return '$minutes min';
}

String formatRelative(DateTime time, DateTime now) {
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 30) return '${diff.inDays} d ago';
  return '${(diff.inDays / 30).floor()} mo ago';
}

String formatLeaseExpiry(DateTime expiresAt, DateTime now) {
  final diff = expiresAt.difference(now);
  if (diff.isNegative) return 'Expired';
  if (diff.inMinutes < 60) return 'in ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'in ${diff.inHours} h';
  return 'in ${diff.inDays} d';
}

String formatClock(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String truncateMiddle(String value, int maxLength) {
  if (value.length <= maxLength) return value;
  final keep = (maxLength - 1) ~/ 2;
  return '${value.substring(0, keep)}…${value.substring(value.length - keep)}';
}
