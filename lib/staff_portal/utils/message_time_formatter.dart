String formatMessageTimestamp(String rawTimestamp, {DateTime? now}) {
  final timestamp = DateTime.tryParse(rawTimestamp.trim());
  if (timestamp == null) return '—';

  final difference = (now ?? DateTime.now()).difference(timestamp.toLocal());
  if (difference.isNegative) {
    final future = difference.abs();
    if (future < const Duration(minutes: 1)) return 'Just now';
    return 'in ${_formatDuration(future)}';
  }
  if (difference < const Duration(minutes: 1)) return 'Just now';
  return '${_formatDuration(difference)} ago';
}

String _formatDuration(Duration duration) {
  if (duration.inMinutes < 60) {
    return _pluralize(duration.inMinutes, 'minute');
  }
  if (duration.inHours < 24) {
    return _pluralize(duration.inHours, 'hour');
  }
  if (duration.inDays < 30) {
    return _pluralize(duration.inDays, 'day');
  }
  if (duration.inDays < 365) {
    return _pluralize(duration.inDays ~/ 30, 'month');
  }
  return _pluralize(duration.inDays ~/ 365, 'year');
}

String _pluralize(int count, String unit) {
  return '$count $unit${count == 1 ? '' : 's'}';
}
