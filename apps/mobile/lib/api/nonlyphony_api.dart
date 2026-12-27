/// Nonlyphony API 客戶端（T1.06：SSE 翻譯串流；FR-04）。
///
/// 完整型別客戶端由 packages/api-client/dart 產生，此處為骨架期所需的最小實作
/// （SSE 串流不在生成器覆蓋範圍）。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class SseEvent {
  const SseEvent({required this.event, required this.data});

  final String event;
  final Map<String, dynamic> data;
}

/// FR-09：對比解說（ContrastNote，docs/05）；FR-10：詞對齊（T2.07）
class ContrastNote {
  const ContrastNote({
    required this.explainLang,
    required this.langs,
    this.summary,
    required this.sections,
    this.alignment = const [],
    required this.machineGenerated,
  });

  factory ContrastNote.fromJson(Map<String, dynamic> j) => ContrastNote(
        explainLang: j['explain_lang'] as String,
        langs: (j['langs'] as List).cast<String>(),
        summary: j['summary'] as String?,
        sections: (j['sections'] as List)
            .map((s) => ContrastSection.fromJson(s as Map<String, dynamic>))
            .toList(),
        alignment: (j['alignment'] as List?)
                ?.map((g) => AlignmentGroup.fromJson(g as Map<String, dynamic>))
                .toList() ??
            const [],
        machineGenerated: j['machine_generated'] == true,
      );

  final String explainLang;
  final List<String> langs;
  final String? summary;
  final List<ContrastSection> sections;

  /// FR-10：詞對齊群組（無則空——舊快取或 LLM 未產出）
  final List<AlignmentGroup> alignment;
  final bool machineGenerated;
}

/// 一組同義詞：母語詞義＋各語言的 code point 索引
class AlignmentGroup {
  const AlignmentGroup({required this.gloss, required this.spans});

  factory AlignmentGroup.fromJson(Map<String, dynamic> j) => AlignmentGroup(
        gloss: j['gloss'] as String,
        spans: (j['spans'] as List)
            .map((s) => AlignmentSpan.fromJson(s as Map<String, dynamic>))
            .toList(),
      );

  final String gloss;
  final List<AlignmentSpan> spans;
}

class AlignmentSpan {
  const AlignmentSpan({required this.lang, required this.start, required this.end});

  factory AlignmentSpan.fromJson(Map<String, dynamic> j) => AlignmentSpan(
        lang: j['lang'] as String,
        start: j['start'] as int,
        end: j['end'] as int,
      );

  final String lang;

  /// 譯文的 Unicode code point 索引（含start、不含end）
  final int start;
  final int end;
}

class ContrastSection {
  const ContrastSection({required this.type, required this.title, required this.body});

  factory ContrastSection.fromJson(Map<String, dynamic> j) => ContrastSection(
        type: j['type'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
      );

  final String type;
  final String title;
  final String body;
}

/// FR-11：命中的混淆點（start/end 為譯文的 Unicode code point 索引）
class ConfusionHit {
  const ConfusionHit({
    required this.ruleId,
    required this.type,
    required this.lang,
    required this.start,
    required this.end,
    required this.explanation,
  });

  factory ConfusionHit.fromJson(Map<String, dynamic> j) => ConfusionHit(
        ruleId: j['rule_id'] as String,
        type: j['type'] as String,
        lang: j['lang'] as String,
        start: j['start'] as int,
        end: j['end'] as int,
        explanation: j['explanation'] as String,
      );

  final String ruleId;
  final String type; // false_friend | spelling | pronunciation
  final String lang;
  final int start;
  final int end;
  final String explanation; // 已是母語（docs/05 §3）
}

class TranslateRequest {
  const TranslateRequest({
    required this.text,
    required this.targets,
    this.sourceLang,
    this.register = 'neutral',
  });

  final String text;
  final List<String> targets;
  final String? sourceLang;
  final String register;

  Map<String, dynamic> toJson() => {
        'text': text,
        'targets': targets,
        'register': register,
        if (sourceLang != null) 'source_lang': sourceLang,
      };
}

class NonlyphonyApi {
  NonlyphonyApi({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl; // 如 http://localhost:55800/v1
  final http.Client _client;
  String? _token;

  /// FR-01：訪客以裝置匿名 ID 取得 Token（App 端產生 UUID，伺服器只存雜湊）
  Future<String> anonymousToken({required String Function() readDeviceId}) async {
    if (_token != null) return _token!;
    final deviceId = readDeviceId();
    final resp = await _client.post(
      Uri.parse('$baseUrl/auth/anonymous'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'device_id': deviceId, 'native_lang': 'zh-Hant'}),
    );
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'anonymous auth failed');
    }
    _token = (jsonDecode(resp.body) as Map<String, dynamic>)['access_token'] as String;
    return _token!;
  }

  /// FR-04.AC-1：SSE 串流——任一語言完成即可收到 variant 事件
  Stream<SseEvent> translate(TranslateRequest req, {required String token}) {
    final request = http.Request('POST', Uri.parse('$baseUrl/phrases/translate'))
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'text/event-stream'
      ..body = jsonEncode(req.toJson());
    return _sseStream(request, failMessage: 'translate failed');
  }

  /// FR-21.AC-1：AI 家教（SSE：delta {text}→done；error 事件可重試）
  Stream<SseEvent> askTutor({
    required String variantId,
    required String question,
    required List<({String role, String content})> history,
    required String token,
  }) {
    final request = http.Request('POST', Uri.parse('$baseUrl/tutor/ask'))
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'text/event-stream'
      ..body = jsonEncode({
        'variant_id': variantId,
        'question': question,
        'history': [
          for (final h in history) {'role': h.role, 'content': h.content},
        ],
      });
    return _sseStream(request, failMessage: 'tutor failed');
  }

  /// 共用 SSE 讀取（translate／tutor）
  Stream<SseEvent> _sseStream(http.Request request, {required String failMessage}) {
    final controller = StreamController<SseEvent>();
    () async {
      try {
        final response = await _client.send(request);
        if (response.statusCode != 200) {
          throw ApiException(response.statusCode, failMessage);
        }
        final lines = <String>[];
        await for (final chunk in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
          if (chunk.isEmpty) {
            if (lines.isNotEmpty) {
              final event = _pick(lines, 'event:') ?? 'message';
              final dataRaw = _pick(lines, 'data:');
              if (dataRaw != null && dataRaw != '[DONE]') {
                controller.add(
                  SseEvent(event: event, data: jsonDecode(dataRaw) as Map<String, dynamic>),
                );
              }
            }
            lines.clear();
          } else {
            lines.add(chunk);
          }
        }
        await controller.close();
      } catch (e) {
        controller.addError(e);
      }
    }();
    return controller.stream;
  }

  String? _pick(List<String> lines, String prefix) {
    for (final line in lines) {
      if (line.startsWith(prefix)) return line.substring(prefix.length).trim();
    }
    return null;
  }

  /// FR-09.AC-1：取得對比解說（503 → ApiException，App 顯示「解說暫時無法產生」）
  Future<ContrastNote> getContrast(
    String phraseId,
    List<String> langs, {
    required String token,
  }) async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/phrases/$phraseId/contrast?langs=${langs.join(',')}'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode == 503) {
      throw ApiException(503, 'contrast_unavailable');
    }
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'contrast failed');
    }
    return ContrastNote.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  /// FR-26：驗證候選伺服器（免 Token——切換前的探測）
  Future<ServerInfo> serverInfo() async {
    final resp = await _client.get(Uri.parse('$baseUrl/server/info'));
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'server info failed');
    }
    return ServerInfo.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  /// T3.04（ADR-014）：貢獻句子到社群句庫——CC0 明確同意後提交，待審。
  /// 409＝已在句庫或已有人貢獻；429＝每日上限；422＝未勾 CC0。
  Future<void> contributeCommunity({
    required String text,
    String? topic,
    required String token,
  }) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/community/contributions'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'source_text': text, 'topic': ?topic, 'cc0': true}),
    );
    if (resp.statusCode != 201) {
      throw ApiException(resp.statusCode, 'contribute failed');
    }
  }

  /// FR-20：官方主題句庫（句子以母語呈現；variants 為使用者目標語言）
  Future<List<PhrasebookEntry>> getPhrasebook({
    String? topic,
    required List<String> langs,
    required String token,
  }) async {
    final query = topic == null
        ? 'langs=${langs.join(',')}'
        : 'topic=$topic&langs=${langs.join(',')}';
    final resp = await _client.get(
      Uri.parse('$baseUrl/phrasebook?$query'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'phrasebook failed');
    }
    return (jsonDecode(resp.body) as List)
        .map((e) => PhrasebookEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// FR-05：語音輸入轉文字（multipart 上傳；503 → ApiException）
  Future<AsrResult> transcribe({
    required Uint8List audioBytes,
    required String token,
  }) async {
    final form = http.MultipartRequest('POST', Uri.parse('$baseUrl/asr'))
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(http.MultipartFile.fromBytes('audio', audioBytes, filename: 'input.m4a'));
    final resp = await _client.send(form);
    final body = await resp.stream.bytesToString();
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'asr failed');
    }
    return AsrResult.fromJson(jsonDecode(body) as Map<String, dynamic>);
  }

  /// FR-11：取得命中的混淆點標記（失敗時呼叫端靜默降級——標記不得影響主流程）
  Future<List<ConfusionHit>> getConfusions(
    String phraseId,
    List<String> langs, {
    required String token,
  }) async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/phrases/$phraseId/confusions?langs=${langs.join(',')}'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'confusions failed');
    }
    return (jsonDecode(resp.body) as List)
        .map((h) => ConfusionHit.fromJson(h as Map<String, dynamic>))
        .toList();
  }

  /// FR-24：研究參與同意（錄音一律評分後刪除——NFR-09 不提供保存選項）
  Future<void> putConsent({
    required bool research,
    required String token,
  }) async {
    final resp = await _client.put(
      Uri.parse('$baseUrl/me/consent'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'research': research}),
    );
    if (resp.statusCode != 204) {
      throw ApiException(resp.statusCode, 'consent failed');
    }
  }

  /// FR-01.AC-4：刪除伺服器端個人資料；原 Token 隨即失效
  Future<void> deleteMe({required String token}) async {
    final resp = await _client.delete(
      Uri.parse('$baseUrl/me'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode != 204) {
      throw ApiException(resp.statusCode, 'delete account failed');
    }
  }

  /// FR-24.AC-1：A/B 分組；未同意（204）→ null
  Future<Assignment?> getAssignment({required String token}) async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/experiments/assignment'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode == 204) return null;
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'assignment failed');
    }
    return Assignment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  /// FR-24.AC-3：假名化上傳句卡與複習紀錄（payload 只含 FSRS 欄位，無原文）
  Future<SyncResult> sync({
    DateTime? since,
    required List<Map<String, dynamic>> cards,
    required List<Map<String, dynamic>> logs,
    required String token,
  }) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/sync'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({
        if (since != null) 'since': since.toIso8601String(),
        'cards': cards,
        'review_logs': logs,
      }),
    );
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'sync failed');
    }
    final j = jsonDecode(resp.body) as Map<String, dynamic>;
    return SyncResult(serverTime: DateTime.parse(j['server_time'] as String));
  }

  /// FR-08：回報翻譯錯誤（201 建立／200 已回報過，皆視為成功）
  Future<void> reportVariant(
    String variantId, {
    required String category,
    String? note,
    required String token,
  }) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/variants/$variantId/reports'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'category': category, 'note': ?note}),
    );
    if (resp.statusCode != 200 && resp.statusCode != 201) {
      throw ApiException(resp.statusCode, 'report failed');
    }
  }

  /// FR-12：取得 TTS 音檔網址（API 回 302 → 限時簽名網址，可為相對路徑）
  Future<Uri> audioUrl(String variantId, {required double speed, required String token}) async {
    final request = http.Request(
      'GET',
      Uri.parse('$baseUrl/variants/$variantId/audio?speed=${speed.toStringAsFixed(2)}'),
    )
      ..headers['Authorization'] = 'Bearer $token'
      ..followRedirects = false;
    final resp = await _client.send(request);
    if (resp.statusCode != 302) {
      throw ApiException(resp.statusCode, 'audio url failed');
    }
    final location = resp.headers['location'];
    if (location == null || location.isEmpty) {
      throw ApiException(resp.statusCode, 'audio url missing location');
    }
    return request.url.resolve(location);
  }

  /// T2.15（FR-17.AC-3）：下載音檔位元組存本機（離線複習快取）
  Future<Uint8List> downloadAudio(Uri url) async {
    final resp = await _client.get(url);
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'audio download failed');
    }
    return resp.bodyBytes;
  }

  /// FR-14.AC-1：跟讀評分（multipart 上傳；409＝不支援 → ApiException）
  Future<PronunciationResult> pronounce(
    String variantId, {
    required Uint8List audioBytes,
    bool keepAudio = false, // 規格缺口未定案前一律不保存（audio_kept=false）
    required String token,
  }) async {
    final form = http.MultipartRequest('POST', Uri.parse('$baseUrl/variants/$variantId/pronunciation'))
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['keep_audio'] = keepAudio ? 'true' : 'false'
      ..files.add(http.MultipartFile.fromBytes('audio', audioBytes, filename: 'shadow.m4a'));
    final resp = await _client.send(form);
    final body = await resp.stream.bytesToString();
    if (resp.statusCode == 409) {
      throw ApiException(409, 'pronunciation_unsupported');
    }
    if (resp.statusCode != 200) {
      throw ApiException(resp.statusCode, 'pronunciation failed');
    }
    return PronunciationResult.fromJson(jsonDecode(body) as Map<String, dynamic>);
  }
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// FR-05：語音輸入轉文字結果（detected_lang 作為輸入語言預設值）
/// FR-20：官方句庫句子（含既有譯文；reviewed＝人工校對）
/// FR-26：伺服器資訊（切換伺服器時驗證；GET /server/info 免認證）
class ServerInfo {
  const ServerInfo({
    this.name,
    required this.apiVersion,
    required this.targetLanguages,
    required this.features,
  });

  factory ServerInfo.fromJson(Map<String, dynamic> j) => ServerInfo(
        name: j['name'] as String?,
        apiVersion: j['api_version'] as String,
        targetLanguages: (j['target_languages'] as List).cast<String>(),
        features: ServerFeatures.fromJson(j['features'] as Map<String, dynamic>),
      );

  final String? name;
  final String apiVersion;

  /// AC-2：不在此清單的目標語言 → 選項停用
  final List<String> targetLanguages;
  final ServerFeatures features;
}

class ServerFeatures {
  const ServerFeatures({
    this.contrast = true,
    this.tutor = true,
    this.asr = true,
    this.pronunciation = const [],
  });

  factory ServerFeatures.fromJson(Map<String, dynamic> j) => ServerFeatures(
        contrast: j['contrast'] as bool? ?? true,
        tutor: j['tutor'] as bool? ?? true,
        asr: j['asr'] as bool? ?? true,
        pronunciation: (j['pronunciation'] as List?)?.cast<String>() ?? const [],
      );

  final bool contrast;
  final bool tutor;
  final bool asr;
  final List<String> pronunciation;
}

class PhrasebookEntry {
  const PhrasebookEntry({
    required this.phraseId,
    required this.sourceText,
    required this.topic,
    required this.variants,
    this.origin = 'official',
  });

  factory PhrasebookEntry.fromJson(Map<String, dynamic> j) => PhrasebookEntry(
        phraseId: j['phrase_id'] as String,
        sourceText: j['source_text'] as String,
        topic: j['topic'] as String?,
        origin: j['origin'] as String? ?? 'official',
        variants: (j['variants'] as List)
            .map((v) => PhrasebookVariant.fromJson(v as Map<String, dynamic>))
            .toList(),
      );

  final String phraseId;
  final String sourceText;
  final String? topic; // travel | work | daily；null＝不指定（社群貢獻可不選）
  final String origin; // official＝已校對；community＝社群貢獻（T3.04）
  final List<PhrasebookVariant> variants;
}

class PhrasebookVariant {
  const PhrasebookVariant({
    required this.variantId,
    required this.phraseId,
    required this.lang,
    required this.text,
    this.romanization,
    required this.reviewed,
  });

  factory PhrasebookVariant.fromJson(Map<String, dynamic> j) => PhrasebookVariant(
        variantId: j['variant_id'] as String,
        phraseId: j['phrase_id'] as String,
        lang: j['lang'] as String,
        text: j['text'] as String,
        romanization: j['romanization'] as String?,
        reviewed: j['reviewed'] == true,
      );

  final String variantId;
  final String phraseId;
  final String lang;
  final String text;
  final String? romanization;

  /// FR-20.AC-2：人工校對譯文 → 顯示「已校對」
  final bool reviewed;
}

class AsrResult {
  const AsrResult({required this.text, required this.detectedLang, required this.confidence});

  factory AsrResult.fromJson(Map<String, dynamic> j) => AsrResult(
        text: j['text'] as String,
        detectedLang: j['detected_lang'] as String,
        confidence: (j['confidence'] as num).toDouble(),
      );

  final String text;
  final String detectedLang;
  final double confidence;
}

/// FR-14.AC-2：只顯示等級，不顯示精確分數（API 回傳分數供後續使用）
class PronunciationResult {
  const PronunciationResult({
    required this.attemptId,
    required this.grade,
    required this.words,
    this.influenceHint,
    this.pitch,
  });

  factory PronunciationResult.fromJson(Map<String, dynamic> j) => PronunciationResult(
        attemptId: j['attempt_id'] as String,
        grade: j['grade'] as String, // great | good | try_again
        words: (j['words'] as List)
            .map((w) => WordScore.fromJson(w as Map<String, dynamic>))
            .toList(),
        influenceHint: j['influence_hint'] == null
            ? null
            : InfluenceHint.fromJson(j['influence_hint'] as Map<String, dynamic>),
        pitch: j['pitch'] == null ? null : PitchCurves.fromJson(j['pitch'] as Map<String, dynamic>),
      );

  final String attemptId;
  final String grade;
  final List<WordScore> words;

  /// T3.01（FR-15.AC-1）：可能受哪個語言影響（命中 pronunciation 型規則時）
  final InfluenceHint? influenceHint;

  /// T3.02（FR-16.AC-1）：使用者與標準音的音高曲線（同一時間軸）
  final PitchCurves? pitch;
}

class PitchCurves {
  const PitchCurves({required this.frameMs, required this.user, required this.standard});

  factory PitchCurves.fromJson(Map<String, dynamic> j) => PitchCurves(
        frameMs: j['frame_ms'] as int,
        user: (j['user'] as List).map((v) => (v as num?)?.toDouble()).toList(),
        standard: (j['standard'] as List).map((v) => (v as num?)?.toDouble()).toList(),
      );

  final int frameMs;
  final List<double?> user;
  final List<double?> standard;
}

class InfluenceHint {
  const InfluenceHint({required this.lang, required this.ruleId});

  factory InfluenceHint.fromJson(Map<String, dynamic> j) => InfluenceHint(
        lang: j['lang'] as String,
        ruleId: j['rule_id'] as String,
      );

  final String lang;
  final String ruleId;
}

class WordScore {
  const WordScore({required this.word, required this.grade, this.phonemes = const []});

  factory WordScore.fromJson(Map<String, dynamic> j) => WordScore(
        word: j['word'] as String,
        grade: j['grade'] as String,
        phonemes: (j['phonemes'] as List? ?? [])
            .map((p) => PhonemeFeedback.fromJson(p as Map<String, dynamic>))
            .toList(),
      );

  final String word;
  final String grade; // great | good | try_again

  /// T3.01（FR-15.AC-1）：錯誤音素以 ok=false 標記
  final List<PhonemeFeedback> phonemes;
}

class PhonemeFeedback {
  const PhonemeFeedback({required this.expected, required this.heard, required this.ok});

  factory PhonemeFeedback.fromJson(Map<String, dynamic> j) => PhonemeFeedback(
        expected: j['expected'] as String,
        heard: j['heard'] as String,
        ok: j['ok'] as bool,
      );

  final String expected;
  final String heard;
  final bool ok;
}

/// FR-24：A/B 分組（GET /v1/experiments/assignment；204 → null）
class Assignment {
  const Assignment({
    required this.expId,
    required this.group,
    required this.minLangs,
    required this.maxLangs,
    required this.delayedTestAfterDays,
  });

  factory Assignment.fromJson(Map<String, dynamic> j) => Assignment(
        expId: j['exp_id'] as String,
        group: j['group'] as String,
        minLangs: j['min_langs'] as int,
        maxLangs: j['max_langs'] as int,
        delayedTestAfterDays: j['delayed_test_after_days'] as int,
      );

  final String expId;
  final String group; // A | B
  final int minLangs;
  final int maxLangs;
  final int delayedTestAfterDays;
}

/// FR-24.AC-3：/sync 回應（階段 1 僅需要 server_time 記錄上游進度）
class SyncResult {
  const SyncResult({required this.serverTime});

  final DateTime serverTime;
}

/// 裝置 ID：首次產生 UUID 存 shared_preferences（openapi：App 首次啟動產生）
String deviceIdFromPrefs(Map<String, Object?> prefs) {
  final existing = prefs['api_device_id'];
  if (existing is String && existing.isNotEmpty) return existing;
  return 'device-${const Uuid().v4()}';
}
