import 'package:dartai_cad_cam/services/drawing_extractor.dart';
import 'package:dartai_cad_cam/services/drawing_review.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('blochează CAM dacă lipsesc brutul sau lungimea', () {
    final result = DrawingExtractor.parse('''
      {"profile":[{"d":30,"z":0},{"d":30,"z":-20}]}
    ''');
    final review = DrawingReview.inspect(result);
    expect(review.canProceedToCam, isFalse);
    expect(review.findings.map((f) => f.code), contains('stock_missing'));
    expect(review.findings.map((f) => f.code), contains('length_missing'));
  });

  test('blochează diametrul mai mare decât semifabricatul', () {
    final result = DrawingExtractor.parse('''
      {"stock_diameter":40,"total_length":50,
       "profile":[{"d":42,"z":0},{"d":30,"z":-40}]}
    ''');
    final review = DrawingReview.inspect(result);
    expect(review.canProceedToCam, isFalse);
    expect(review.findings.any((f) => f.code == 'profile_exceeds_stock_1'), isTrue);
  });

  test('nu declară sigură o geometrie care depășește lungimea', () {
    final result = DrawingExtractor.parse('''
      {"stock_diameter":50,"total_length":40,
       "profile":[{"d":40,"z":0},{"d":30,"z":-45}]}
    ''');
    final review = DrawingReview.inspect(result);
    expect(review.canProceedToCam, isFalse);
    expect(review.findings.any((f) => f.code == 'profile_exceeds_length_2'), isTrue);
  });

  test('acceptă structural profilul simplu, dar nu pretinde validare CNC', () {
    final result = DrawingExtractor.parse('''
      {"stock_diameter":50,"total_length":60,
       "profile":[{"d":40,"z":0},{"d":40,"z":-50}]}
    ''');
    final review = DrawingReview.inspect(result);
    expect(review.canProceedToCam, isTrue);
    expect(review.findings.single.code, 'basic_checks_passed');
    expect(review.findings.single.message, contains('nu înlocuiește'));
  });
}
