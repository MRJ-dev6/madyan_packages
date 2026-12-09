import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madyan_qf_client/madyan_qf_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tafsirJson = {
  'tafsir': {
    'verses': {
      '2:255': {'id': 262},
    },
    'resource_id': 926,
    'resource_name': 'Arabic Jalalayn Tafseer',
    'text': '<p>نص أول</p><p>نص ثان</p>',
  },
};

class _Store implements QfOfflineStore {
  _Store({this.row});
  final QfOfflineRow? row;
  @override
  bool isDownloaded(String group, int editionId) => true;
  @override
  Future<QfOfflineRow?> rowFor(String group, int editionId, int verseId) async =>
      row;
  @override
  int verseIdOf(int surah, int ayah) => surah * 1000 + ayah;
  @override
  String verseKeyOfId(int verseId) => '${verseId ~/ 1000}:${verseId % 1000}';
}

Future<QfClient> make(
  MockClient c, {
  DateTime Function()? now,
  QfOfflineStore? offline,
}) async {
  SharedPreferences.setMockInitialValues({});
  return QfClient(
    await SharedPreferences.getInstance(),
    client: c,
    now: now,
    offline: offline,
    baseUrl: 'https://proxy.test',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('plain text keeps paragraphs, drops tags and footnote markers', () {
    expect(
      qfPlainText('<p>Hello <sup foot_note=1>1</sup>world</p><p>Two</p>'),
      'Hello world\n\nTwo',
    );
    expect(qfPlainText('a<br/>b &amp; c'), 'a\nb & c');
  });

  test('stripHtmlTags keeps words and a lone <', () {
    expect(stripHtmlTags('a <b>bold</b> word').replaceAll(RegExp(r' +'), ' '), 'a bold word');
    expect(stripHtmlTags('5 < 6'), '5 < 6');
    expect(stripHtmlTags('plain'), 'plain');
  });

  test('a fresh cache answers without the network', () async {
    var calls = 0;
    final qf = await make(
      MockClient((r) async {
        calls++;
        return http.Response.bytes(utf8.encode(jsonEncode(_tafsirJson)), 200);
      }),
    );
    final first = await qf.tafsir(926, 2, 255);
    final second = await qf.tafsir(926, 2, 255);
    expect(first.text, second.text);
    expect(first.text, 'نص أول\n\nنص ثان');
    expect(calls, 1);
  });

  test('a cache older than six days is purged and never shown', () async {
    var t = DateTime(2026, 1, 1);
    var calls = 0;
    final qf = await make(
      MockClient((r) async {
        calls++;
        return http.Response.bytes(utf8.encode(jsonEncode(_tafsirJson)), 200);
      }),
      now: () => t,
    );
    await qf.tafsir(926, 2, 255);
    t = t.add(const Duration(days: 7));
    await qf.purgeOld();
    await qf.tafsir(926, 2, 255);
    expect(calls, 2);
  });

  test('a downloaded edition answers from the offline store', () async {
    final qf = await make(
      MockClient((r) async => http.Response.bytes(utf8.encode('{"nope":true}'), 500)),
      offline: _Store(
        row: const QfOfflineRow(text: 'من المخزن', start: 2255, end: 2255),
      ),
    );
    final t = await qf.tafsir(926, 2, 255);
    expect(t.text, 'من المخزن');
    expect(t.verseKeys, ['2:255']);
  });

  test('a failure names every route it tried', () async {
    final qf = await make(
      MockClient((r) async => http.Response.bytes(const [], 500)),
    );
    await expectLater(
      qf.tafsir(926, 2, 255),
      throwsA(
        isA<QfException>().having(
          (e) => e.detail,
          'detail',
          contains('proxy.test'),
        ),
      ),
    );
  });
}
