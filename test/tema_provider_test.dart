import 'package:esurat_3003/providers/tema_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('mode gelap tersimpan dan terbaca lagi', () async {
    SharedPreferences.setMockInitialValues({});

    final provider = TemaProvider();
    await Future<void>.delayed(Duration.zero);
    expect(provider.modeGelap, isFalse);

    await provider.ubahModeGelap(true);
    expect(provider.modeGelap, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(TemaProvider.kunciModeGelap), isTrue);

    final providerBaru = TemaProvider();
    await Future<void>.delayed(Duration.zero);
    expect(providerBaru.modeGelap, isTrue);
  });
}
