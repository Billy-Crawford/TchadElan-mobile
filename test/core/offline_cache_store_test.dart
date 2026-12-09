import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/cache/offline_cache_store.dart';

void main() {
  test('InMemoryOfflineCacheStore saves, reads, lists and removes EF-18 entries', () async {
    final store = InMemoryOfflineCacheStore();

    await store.saveJson('program:genie-civil-btp', {'title': 'Génie Civil & BTP'});
    await store.saveJson('school:universite-ndjamena', {'name': "Université de N'Djamena"});

    final entry = await store.readJson('program:genie-civil-btp');
    expect(entry, isNotNull);
    expect(entry!['cached_at'], isA<String>());
    expect((entry['payload'] as Map<String, dynamic>)['title'], 'Génie Civil & BTP');

    final programKeys = await store.listKeys('program:');
    expect(programKeys, ['program:genie-civil-btp']);

    await store.remove('program:genie-civil-btp');
    expect(await store.readJson('program:genie-civil-btp'), isNull);
  });
}
