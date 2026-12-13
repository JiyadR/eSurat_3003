import 'package:esurat_3003/widgets/agenda_header.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('kemajuanCiutKepalaAgenda', () {
    test('kepala agenda tampil penuh di posisi paling atas', () {
      expect(kemajuanCiutKepalaAgenda(0), 0);
      expect(kemajuanCiutKepalaAgenda(-20), 0);
    });

    test('kepala agenda menyusut bertahap lalu ciut penuh', () {
      expect(kemajuanCiutKepalaAgenda(90), 0.5);
      expect(kemajuanCiutKepalaAgenda(180), 1);
      expect(kemajuanCiutKepalaAgenda(300), 1);
    });
  });
}
