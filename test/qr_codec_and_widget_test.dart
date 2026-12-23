import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';
import 'package:rcu_movil_unsaac/features/qr/domain/ticket_qr_codec.dart';
import 'package:rcu_movil_unsaac/features/qr/presentation/pages/qr_scanner_page.dart';
import 'package:rcu_movil_unsaac/features/qr/presentation/widgets/ticket_qr_card.dart';

void main() {
  group('Bloque 4 — Código QR de Tickets (TicketQrCodec y Widgets)', () {
    test('codifica y decodifica enlaces rcu://ticket/, rutas /ticket/ y códigos directos', () {
      expect(TicketQrCodec.encode('tkt-001'), 'rcu://ticket/tkt-001');
      expect(TicketQrCodec.decode('rcu://ticket/tkt-001'), 'tkt-001');
      expect(
        TicketQrCodec.decode('https://rcu.unsaac.edu.pe/ticket/tkt-042'),
        'tkt-042',
      );
      expect(TicketQrCodec.decode('RCU-0005'), 'RCU-0005');
      expect(TicketQrCodec.decode('   '), isNull);
      expect(TicketQrCodec.decode('rcu://ticket/'), isNull);
      expect(TicketQrCodec.decode('texto con espacios inválidos'), isNull);
    });

    testWidgets('TicketQrCard renderiza el código legible y el widget QR', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: TicketQrCard(
                ticketId: 'tkt-001',
                ticketCode: 'RCU-0001',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Código QR de seguimiento'), findsOneWidget);
      expect(find.text('RCU-0001'), findsOneWidget);
    });

    testWidgets('QrScannerPage valida código inválido en ingreso manual', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const QrScannerPage(enableCamera: false),
        ),
      );

      await tester.enterText(find.byType(TextField), 'codigo invalido con espacios');
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Código QR no reconocido'),
        findsOneWidget,
      );
    });
  });
}
