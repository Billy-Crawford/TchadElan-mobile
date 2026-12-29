/// Helpers de formatage français TchadElan (montants FCFA, villes, niveaux, dates, fiabilité).
const String compatibilityMethodNote =
    'Niveau indicatif basé sur ton profil RIASEC, ta série et ton budget, '
    'sans garantie d’admission.';

const List<String> _frenchMonths = <String>[
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

String formatFcfa(int amount, {bool perYear = true}) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buf.write(' ');
    }
    buf.write(digits[i]);
  }
  final prefix = isNegative ? '-' : '';
  return perYear ? '$prefix$buf FCFA/an' : '$prefix$buf FCFA';
}

String formatCity(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final key = trimmed
      .toLowerCase()
      .replaceAll("'", '')
      .replaceAll('’', '')
      .replaceAll('-', '')
      .replaceAll(' ', '')
      .replaceAll('é', 'e')
      .replaceAll('è', 'e');
  if (key == 'ndjamena') return "N'Djamena";
  if (key == 'abeche') return 'Abéché';
  if (key == 'moundou') return 'Moundou';
  if (key == 'sarh') return 'Sarh';
  if (key == 'bongor') return 'Bongor';
  if (key == 'doba') return 'Doba';
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

String formatGradeLevel(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '-';
  final lower = trimmed.toLowerCase().replaceAll('è', 'e');
  return switch (lower) {
    'seconde' => 'Seconde',
    'premiere' => 'Première',
    'terminale' => 'Terminale',
    _ => '${trimmed[0].toUpperCase()}${trimmed.substring(1)}',
  };
}

String formatFrenchDate(String? iso) {
  if (iso == null) return '';
  final trimmed = iso.trim();
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(trimmed);
  if (match == null) return '';
  final year = int.tryParse(match.group(1)!);
  final month = int.tryParse(match.group(2)!);
  final day = int.tryParse(match.group(3)!);
  if (year == null || month == null || day == null) return '';
  if (month < 1 || month > 12 || day < 1 || day > 31) return '';
  return '$day ${_frenchMonths[month - 1]} $year';
}

String formatConfidenceLevel(String raw) {
  return switch (raw.trim().toLowerCase()) {
    'high' => 'Fiabilité élevée',
    'medium' => 'Fiabilité moyenne',
    'low' || 'indicative' => 'Indicatif',
    _ => 'Vérifié',
  };
}

String formatZone(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  return switch (trimmed.toLowerCase()) {
    'tchad' || 'chad' => 'Tchad',
    'africa' || 'afrique' => 'Afrique',
    'europe' => 'Europe',
    'all' => 'Tchad, Afrique & Europe',
    _ => '${trimmed[0].toUpperCase()}${trimmed.substring(1)}',
  };
}

String compatibilityLevel(int score) {
  if (score >= 80) return 'Très compatible';
  if (score >= 60) return 'Compatible';
  return 'À explorer';
}
