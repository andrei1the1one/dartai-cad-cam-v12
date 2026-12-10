import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/services/ai_settings.dart';
import 'package:dartai_cad_cam/services/ai_workbench_v12.dart';

void main() {
  group('AI Workbench v12 safety and setup', () {
    test('reports missing on-device model without network fallback', () async {
      final result = await AiWorkbenchV12(AiSettings.defaults).diagnose();
      expect(result, contains('model GGUF neconfigurat'));
    });

    test('refuses embedded inference when no GGUF model is configured', () async {
      expect(
        () => AiWorkbenchV12(AiSettings.defaults).reply(prompt: 'Analizează piesa', history: const []),
        throwsA(isA<StateError>()),
      );
    });

    test('system prompt forbids presenting AI output as production-safe NC', () {
      expect(AiWorkbenchV12.systemPrompt, contains('Nu prezenta G-code'));
      expect(AiWorkbenchV12.systemPrompt, contains('verificarea operatorului'));
    });
  });
}
