import 'package:test/test.dart';
import 'package:nonlyphony_api/nonlyphony_api.dart';


/// tests for ExperimentsApi
void main() {
  final instance = NonlyphonyApi().getExperimentsApi();

  group(ExperimentsApi, () {
    // 取得 A/B 分組（FR-24）。未同意研究參與回傳 204
    //
    //Future<ExperimentsAssignmentGet200Response> experimentsAssignmentGet() async
    test('test experimentsAssignmentGet', () async {
      // TODO
    });

  });
}
