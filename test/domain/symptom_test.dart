import 'package:feverlog/domain/symptom.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('symptoms are stored in a fixed order and read back', () {
    final text = Symptom.encode({Symptom.fatigue, Symptom.chills});
    expect(text, 'chills,fatigue');
    expect(Symptom.decode(text), {Symptom.chills, Symptom.fatigue});
    expect(Symptom.encode({}), '');
    expect(Symptom.decode(''), isEmpty);
  });

  test('unknown names are skipped', () {
    expect(Symptom.decode('chills,hiccups, cough'),
        {Symptom.chills, Symptom.cough});
    expect(Symptom.fromNames(['nausea', 3, null]), {Symptom.nausea});
  });
}
