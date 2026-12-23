import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:rcu_movil_unsaac/features/media/data/services/device_image_picker_service.dart';
import 'package:rcu_movil_unsaac/features/media/domain/repositories/image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/cubit/photo_upload_cubit.dart';
import 'package:rcu_movil_unsaac/features/media/presentation/widgets/photo_picker_card.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/entities/ticket.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_event.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_state.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/widgets/ticket_badges.dart';

/// Formulario de reporte de nueva incidencia técnica con evidencia fotográfica.
///
/// Integra el servicio del dispositivo #1 ([PhotoPickerCard] + Cloudinary REST /
/// respaldo local), valida los campos según [TicketRules.validateCreate] y crea
/// el ticket en estado `pending` y prioridad `normal`.
class CreateTicketPage extends StatefulWidget {
  const CreateTicketPage({
    super.key,
    this.pickerService,
  });

  final DeviceImagePickerService? pickerService;

  @override
  State<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends State<CreateTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  ServiceArea _selectedArea = ServiceArea.network;
  String? _uploadedPhotoUrl;
  bool _awaitingSubmit = false;

  late final DeviceImagePickerService _pickerService;

  static const _quickLocations = [
    'Pabellón IN - Aula 304',
    'Biblioteca Central',
    'Secretaría EPIIS',
    'Ciudad Universitaria Perayoc',
  ];

  @override
  void initState() {
    super.initState();
    _pickerService = widget.pickerService ?? DeviceImagePickerService();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    setState(() => _awaitingSubmit = true);
    context.read<TicketsBloc>().add(
          TicketCreated(
            requester: authState.user,
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            area: _selectedArea,
            location: _locationCtrl.text.trim(),
            photoUrl: _uploadedPhotoUrl,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocProvider<PhotoUploadCubit>(
      create: (context) => PhotoUploadCubit(
        repository: context.read<ImageUploadRepository>(),
      ),
      child: BlocListener<TicketsBloc, TicketsState>(
        listener: (context, state) {
          if (!_awaitingSubmit) return;
          if (state is TicketsReady && !state.isSaving) {
            _awaitingSubmit = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.feedbackMessage ?? 'Incidencia reportada correctamente.',
                ),
              ),
            );
            if (context.canPop()) {
              context.pop();
            }
          } else if (state is TicketsFailure) {
            setState(() => _awaitingSubmit = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(s.createTicketTitle)),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: s.ticketTitleLabel,
                      hintText: 'Ej. Sin Internet en Aula IN-304',
                      prefixIcon: const Icon(Icons.title_rounded),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 4) {
                        return 'Ingresa un título de al menos 4 caracteres.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.ticketAreaLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final area in ServiceArea.values)
                        ChoiceChip(
                          avatar: Icon(TicketVisuals.areaIcon(area), size: 17),
                          label: Text(s.areaLabel(area.name)),
                          selected: _selectedArea == area,
                          onSelected: (_) =>
                              setState(() => _selectedArea = area),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _locationCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: s.ticketLocationLabel,
                      hintText: 'Ej. Pabellón IN - Lab 201',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 3) {
                        return 'Indica la ubicación dentro de la UNSAAC.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final loc in _quickLocations)
                        ActionChip(
                          label: Text(loc),
                          onPressed: () => _locationCtrl.text = loc,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descCtrl,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: s.ticketDescriptionLabel,
                      hintText:
                          'Describe qué falla, cuántos equipos están afectados y desde cuándo.',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 8) {
                        return 'Describe el problema con al menos 8 caracteres.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  PhotoPickerCard(
                    pickerService: _pickerService,
                    onImageUploaded: (url) =>
                        setState(() => _uploadedPhotoUrl = url),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _awaitingSubmit ? null : _submit,
                    icon: _awaitingSubmit
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(s.submitReportButton),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
