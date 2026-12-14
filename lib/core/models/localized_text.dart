/// Короткий текст на двух языках.
///
/// Демо-данные заполняют оба поля. То, что человек добавляет сам,
/// сохраняется одинаково в ru и en — так пункт не пропадает при смене языка.
class LocalizedText {
  const LocalizedText({required this.ru, required this.en});

  factory LocalizedText.both(String value) {
    final trimmed = value.trim();
    return LocalizedText(ru: trimmed, en: trimmed);
  }

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    final ru = json['ru'] as String? ?? '';
    final en = json['en'] as String? ?? ru;
    return LocalizedText(ru: ru, en: en);
  }

  final String ru;
  final String en;

  String resolve(String languageCode) {
    if (languageCode == 'en') {
      return en.isEmpty ? ru : en;
    }
    return ru.isEmpty ? en : ru;
  }

  Map<String, dynamic> toJson() => {'ru': ru, 'en': en};
}
