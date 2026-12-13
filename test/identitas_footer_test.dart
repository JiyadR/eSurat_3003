import 'package:esurat_3003/widgets/identitas_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('footer menampilkan NIM dan nama mahasiswa', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Column(children: [IdentitasFooter()])),
      ),
    );

    expect(find.text('2411533003 • Jiyad Rifqi Pasaribu'), findsOneWidget);
  });
}
