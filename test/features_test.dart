import 'package:falah/screens/feature_views.dart';
import 'package:falah/data/islamic_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('qibla bearing from Dhaka is west-northwest (~277 deg)', () {
    final b = qiblaBearing(23.8103, 90.4125);
    expect(b, inInclusiveRange(270, 285));
  });

  test('friday sections cover morning/noon/afternoon/night', () {
    expect(fridaySections.map((s) => s.id).toList(), [
      'morning',
      'noon',
      'afternoon',
      'night',
    ]);
    expect(
      fridaySections.expand((s) => s.items).length,
      greaterThanOrEqualTo(12),
    );
  });

  test('dua and hadith content present with sources', () {
    expect(duas.length, greaterThanOrEqualTo(12));
    expect(
      duas.every((d) => d.arabic.isNotEmpty && d.meaningBn.isNotEmpty),
      isTrue,
    );
    expect(hadiths.length, greaterThanOrEqualTo(10));
    expect(hadiths.every((h) => h.source.isNotEmpty), isTrue);
  });

  test('full quran asset loads 114 surahs / 6236 ayahs', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final surahs = await QuranData.load();
    expect(surahs.length, 114);
    expect(surahs.fold<int>(0, (a, s) => a + s.ayahs.length), 6236);
    expect(surahs[1].ayahs[254][0].length, greaterThan(100)); // Ayatul Kursi
    expect(surahs[111].ayahs.length, 4);
  });
}
