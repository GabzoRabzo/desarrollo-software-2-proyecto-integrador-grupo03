/// Codificador y analizador puro de códigos QR de incidencias RCU.
///
/// Formato canónico embebido en cada código QR generado por la app:
/// `rcu://ticket/<ticketId>` (también acepta códigos legibles como `RCU-0001`
/// o identificadores directos `tkt-001` cuando el técnico los digita a mano).
abstract final class TicketQrCodec {
  static const String _prefix = 'rcu://ticket/';

  /// Genera el contenido textual del código QR para un [ticketId].
  static String encode(String ticketId) => '$_prefix${ticketId.trim()}';

  /// Extrae el identificador o código de ticket desde un texto escaneado.
  /// Devuelve `null` si el texto no corresponde a un formato válido.
  static String? decode(String? rawValue) {
    final trimmed = rawValue?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith(_prefix)) {
      final id = trimmed.substring(_prefix.length).trim();
      return id.isEmpty ? null : id;
    }

    // Soporta deep link web/móvil `/ticket/<id>`
    final matchRoute = RegExp(r'/ticket/([A-Za-z0-9_-]+)$').firstMatch(trimmed);
    if (matchRoute != null) {
      return matchRoute.group(1);
    }

    // Soporta código corto RCU-0001 o ID directo sin espacios
    if (RegExp(r'^[A-Za-z0-9_-]{3,40}$').hasMatch(trimmed)) {
      return trimmed;
    }

    return null;
  }
}
