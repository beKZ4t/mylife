/// Ошибка бизнес-правила — текст показывается пользователю как есть.
class DomainException implements Exception {
  DomainException(this.message);
  final String message;
  @override
  String toString() => message;
}
