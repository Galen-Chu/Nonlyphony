/// 錄音音量換算與錄音檔清除（FR-14、ADR-011）。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/audio/recorder.dart';
import 'package:path/path.dart' as p;

void main() {
  test('分貝換算為 0–1：越大聲越高', () {
    expect(normalizeDbfs(0), 1);
    expect(normalizeDbfs(-30), closeTo(0.5, 0.001));
    expect(normalizeDbfs(-60), 0);
    expect(normalizeDbfs(-160), 0);
    expect(normalizeDbfs(double.negativeInfinity), 0);
    expect(normalizeDbfs(double.nan), 0);
    expect(normalizeDbfs(-10), greaterThan(normalizeDbfs(-40)));
  });

  test('只刪除本 App 的錄音檔', () async {
    final dir = await Directory.systemTemp.createTemp('recorder-test');
    addTearDown(() => dir.delete(recursive: true));
    final recording = File(p.join(dir.path, 'nonlyphony-shadow-1.m4a'))..createSync();
    final other = File(p.join(dir.path, 'other.m4a'))..createSync();

    await deleteRecordings(dir);

    expect(recording.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });
}
