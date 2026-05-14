String formatCurrency(int amount) => '¥$amount';

String formatDate(DateTime date) {
  const weeks = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  return '${date.month}月${date.day}日 ${weeks[date.weekday - 1]}';
}

String formatDateTime(DateTime date) {
  final minute = date.minute.toString().padLeft(2, '0');
  return '${formatDate(date)} ${date.hour}:$minute';
}
