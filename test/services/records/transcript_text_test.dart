import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/records/transcript_text.dart';

void main() {
  for (final (text, expected) in [
    ('**[Refrain]**\nText', '[Refrain]\nText'),
    ('### Strophe 1\nText', '[Strophe 1]\nText'),
    ('**Refrain:**\nText', '[Refrain]\nText'),
    ('[Refrain]: Text', '[Refrain]\nText'),
    ('[Strophe 1] Eins [Refrain] Zwei', '[Strophe 1]\nEins\n[Refrain]\nZwei'),
    ('Ein **fettes** Wort [Applaus]', 'Ein **fettes** Wort [Applaus]'),
    ('> Zitat\n\n- Punkt', '> Zitat\n\n- Punkt'),
  ]) {
    test('normalizes "$text"', () {
      expect(TranscriptText.normalize(text), expected);
    });
  }

  test('shares the text without brackets and marks', () {
    expect(
      TranscriptText.plain('[Refrain]\nEin **fettes** Wort\n- Punkt'),
      'Refrain\nEin fettes Wort\n- Punkt',
    );
  });
}
