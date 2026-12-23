import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/features/qr/domain/ticket_qr_codec.dart';

/// Escáner QR en campo con respaldo de ingreso manual de código (`RCU-0001`).
///
/// Usa `mobile_scanner` en dispositivos físicos con cámara y ofrece una barra
/// manual para que también sea 100 % operable en navegador o pruebas de widget.
class QrScannerPage extends StatefulWidget {
  const QrScannerPage({
    super.key,
    this.enableCamera = true,
  });

  /// Permite desactivar la cámara nativa durante pruebas automatizadas de widgets.
  final bool enableCamera;

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final TextEditingController _manualController = TextEditingController();
  bool _handled = false;

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  void _handleRawCode(String? raw) {
    if (_handled) return;
    final decoded = TicketQrCodec.decode(raw);
    if (decoded == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Código QR no reconocido. Usa un QR de RCU Móvil o un código como RCU-0001.',
            ),
          ),
        );
      return;
    }
    _handled = true;
    context.pushReplacementNamed(
      AppRoutes.ticketDetailName,
      pathParameters: {'id': decoded},
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Escanear QR de Ticket',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: widget.enableCamera
                ? Stack(
                    alignment: Alignment.center,
                    children: [
                      MobileScanner(
                        onDetect: (capture) {
                          for (final barcode in capture.barcodes) {
                            if (barcode.rawValue != null) {
                              _handleRawCode(barcode.rawValue);
                              break;
                            }
                          }
                        },
                      ),
                      Container(
                        width: 230,
                        height: 230,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: scheme.primary,
                            width: 3,
                          ),
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 64,
                          color: scheme.primary,
                        ),
                        const SizedBox(height: 10),
                        const Text('Escáner QR listo (ingreso manual debajo)'),
                      ],
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _manualController,
                      decoration: const InputDecoration(
                        labelText: 'Código manual (ej. tkt-001 o RCU-0001)',
                        prefixIcon: Icon(Icons.qr_code_2_rounded),
                      ),
                      onSubmitted: _handleRawCode,
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    onPressed: () => _handleRawCode(_manualController.text),
                    child: const Text('Abrir'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
