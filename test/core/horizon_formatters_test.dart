import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/utils/horizon_formatters.dart';

void main() {
  test('horizon_formatters formats FCFA, cities, grades, dates, confidence, zones, compatibility',
      () {
    expect(formatFcfa(1000000), '1 000 000 FCFA/an');
    expect(formatFcfa(150000), '150 000 FCFA/an');
    expect(formatFcfa(50000, perYear: false), '50 000 FCFA');

    expect(formatCity('Ndjamena'), "N'Djamena");
    expect(formatCity('ndjamena'), "N'Djamena");
    expect(formatCity("N'Djamena"), "N'Djamena");
    expect(formatCity('abeche'), 'Abéché');
    expect(formatCity('moundou'), 'Moundou');

    expect(formatGradeLevel('terminale'), 'Terminale');
    expect(formatGradeLevel('premiere'), 'Première');
    expect(formatGradeLevel('seconde'), 'Seconde');
    expect(formatGradeLevel(''), '-');

    expect(formatFrenchDate('2026-12-14'), '14 décembre 2026');
    expect(formatFrenchDate('2026-12-09T12:00:00Z'), '9 décembre 2026');
    expect(formatFrenchDate('2009-04-12'), '12 avril 2009');
    expect(formatFrenchDate(''), '');

    expect(formatConfidenceLevel('high'), 'Fiabilité élevée');
    expect(formatConfidenceLevel('medium'), 'Fiabilité moyenne');
    expect(formatConfidenceLevel('low'), 'Indicatif');

    expect(formatZone('tchad'), 'Tchad');
    expect(formatZone('africa'), 'Afrique');
    expect(formatZone('europe'), 'Europe');
    expect(formatZone('all'), 'Tchad, Afrique & Europe');

    expect(compatibilityLevel(92), 'Très compatible');
    expect(compatibilityLevel(80), 'Très compatible');
    expect(compatibilityLevel(72), 'Compatible');
    expect(compatibilityLevel(55), 'À explorer');
  });
}
