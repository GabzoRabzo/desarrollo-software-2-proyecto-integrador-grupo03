import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:rcu_movil_unsaac/features/qr/domain/ticket_qr_codec.dart';

/// Tarjeta Material 3 que genera el código QR escaneable único de un ticket RCU.
///
/// Servicio del dispositivo #2: permite pegar o compartir el QR de la incidencia
/// para que un técnico en campo abra directamente `/ticket/:id` al escanearlo.
class TicketQrCard extends StatelessWidget {
  const TicketQrCard({
    super.key,
    required this.ticketId,
    required this.ticketCode,
  });

  final String ticketId;
  final String ticketCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final payload = TicketQrCodec.encode(ticketId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: QrImageView(
                data: payload,
                version: QrVersions.auto,
                size: 88,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Código QR de seguimiento',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ticketCode,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Escanea este código desde la bandeja técnica para abrir el ticket al instante.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
