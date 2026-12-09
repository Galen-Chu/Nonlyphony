import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for TutorApi
void main() {
  final instance = NonlyphonyApi().getTutorApi();

  group(TutorApi, () {
    // AI 家教追問（FR-21），以 SSE 串流回答
    //
    //Future<String> tutorAskPost(TutorAskPostRequest tutorAskPostRequest) async
    test('test tutorAskPost', () async {
      // TODO
    });

  });
}
