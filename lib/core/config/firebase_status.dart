import 'package:equatable/equatable.dart';

/// Estados posibles de inicialización de Firebase en el arranque de la app.
///
/// Permite que el aplicativo funcione en modo demostración/pruebas locales
/// cuando todavía no se ha vinculado `google-services.json`, y cambie de forma
/// transparente a Firebase real en cuanto esté configurado.
enum FirebaseConnectionState { ready, notConfigured, error }

/// Valor inmutable que describe si Firebase está operativo o en modo local.
class FirebaseStatus extends Equatable {
  const FirebaseStatus._(this.state, {this.detail});

  const FirebaseStatus.ready() : this._(FirebaseConnectionState.ready);

  const FirebaseStatus.notConfigured({String? detail})
      : this._(FirebaseConnectionState.notConfigured, detail: detail);

  const FirebaseStatus.error(String detail)
      : this._(FirebaseConnectionState.error, detail: detail);

  final FirebaseConnectionState state;
  final String? detail;

  bool get isReady => state == FirebaseConnectionState.ready;

  @override
  List<Object?> get props => [state, detail];
}
