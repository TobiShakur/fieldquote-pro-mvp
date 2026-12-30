import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/field_text_field.dart';
import '../../domain/entities/client_entity.dart';
import '../../domain/entities/client_segment.dart';
import '../bloc/clients_actions.dart';
import '../bloc/clients_bloc.dart';
import '../bloc/clients_state.dart';

/// Reusable Add / Edit Client modal bottom sheet (also usable inline from Quote Builder).
class ClientFormSheet extends StatefulWidget {
  const ClientFormSheet({
    super.key,
    this.editingClient,
  });

  final ClientEntity? editingClient;

  static Future<ClientEntity?> show(
    BuildContext context, {
    ClientEntity? editingClient,
  }) {
    return showModalBottomSheet<ClientEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: AppColors.scrim,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<ClientsBloc>(),
        child: ClientFormSheet(editingClient: editingClient),
      ),
    );
  }

  @override
  State<ClientFormSheet> createState() => _ClientFormSheetState();
}

class _ClientFormSheetState extends State<ClientFormSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _notesCtrl;
  late ClientSegment _segment;

  @override
  void initState() {
    super.initState();
    final c = widget.editingClient;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _contactCtrl = TextEditingController(text: c?.contactName ?? '');
    _emailCtrl = TextEditingController(text: c?.email ?? '');
    _phoneCtrl = TextEditingController(text: c?.phone ?? '');
    _addressCtrl = TextEditingController(text: c?.propertyAddress ?? '');
    _notesCtrl = TextEditingController(text: c?.notes ?? '');
    _segment = c?.segment ?? ClientSegment.commercial;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final existing = widget.editingClient;
    final entity = ClientEntity(
      id: existing?.id ?? '',
      name: _nameCtrl.text,
      segment: _segment,
      contactName: _contactCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      propertyAddress: _addressCtrl.text,
      notes: _notesCtrl.text,
      createdAt: existing?.createdAt ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    context.read<ClientsBloc>().add(SaveClientAction(entity));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editingClient != null;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return MultiBlocListener(
      listeners: [
        BlocListener<ClientsBloc, ClientsState>(
          listenWhen: (prev, curr) =>
              prev.error != curr.error && curr.error != null,
          listener: (context, state) async {
            final error = state.error;
            if (error == null) return;
            await showFieldQuoteErrorDialog(context, error);
            if (context.mounted) {
              context.read<ClientsBloc>().add(const ClearClientsErrorAction());
            }
          },
        ),
        BlocListener<ClientsBloc, ClientsState>(
          listenWhen: (prev, curr) =>
              prev.lastSavedClient != curr.lastSavedClient &&
              curr.lastSavedClient != null,
          listener: (context, state) {
            final saved = state.lastSavedClient;
            if (saved != null) {
              context
                  .read<ClientsBloc>()
                  .add(const ClearLastSavedClientAction());
              Navigator.of(context).pop(saved);
            }
          },
        ),
      ],
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.s8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dragHandle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s8,
                vertical: AppSpacing.s4,
              ),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: isEditing ? 'Close edit client' : 'Close add client',
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      constraints: const BoxConstraints(
                        minWidth: AppSpacing.minTouchTarget,
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit client' : 'Add client',
                      style: AppTextStyles.sheetTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.minTouchTarget),
                ],
              ),
            ),
            const Divider(color: AppColors.hairline),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Segment', style: AppTextStyles.fieldLabel),
                    const SizedBox(height: AppSpacing.s4),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      decoration: BoxDecoration(
                        color: AppColors.inset,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusCard,
                        ),
                      ),
                      child: Row(
                        children: ClientSegment.values.map((segment) {
                          final active = _segment == segment;
                          return Expanded(
                            child: Semantics(
                              selected: active,
                              button: true,
                              label: segment.label,
                              child: InkWell(
                                onTap: () => setState(() => _segment = segment),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusControl,
                                ),
                                child: AnimatedContainer(
                                  duration: AppSpacing.filterDuration,
                                  curve: AppSpacing.motionCurve,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.surface
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusControl,
                                    ),
                                  ),
                                  child: Text(
                                    segment.label,
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: active
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      color: active
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    FieldTextField(
                      label: 'Client or company name',
                      controller: _nameCtrl,
                      hintText: 'Harborview Cold Storage',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    FieldTextField(
                      label: 'Primary contact',
                      controller: _contactCtrl,
                      hintText: 'Marcus Bennett',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    FieldTextField(
                      label: 'Email',
                      controller: _emailCtrl,
                      hintText: 'facilities@company.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    FieldTextField(
                      label: 'Phone',
                      controller: _phoneCtrl,
                      hintText: '(512) 555-0148',
                      keyboardType: TextInputType.phone,
                      tabular: true,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    FieldTextField(
                      label: 'Property address',
                      controller: _addressCtrl,
                      hintText: '410 Pier Rd, Austin, TX 78701',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    FieldTextField(
                      label: 'Site notes',
                      controller: _notesCtrl,
                      hintText: 'Gate codes, loading dock hours, access notes',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s12,
                AppSpacing.s16,
                AppSpacing.s16,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              child: SafeArea(
                top: false,
                child: BlocBuilder<ClientsBloc, ClientsState>(
                  buildWhen: (prev, curr) => prev.isSaving != curr.isSaving,
                  builder: (context, state) {
                    return Row(
                      children: [
                        Expanded(
                          child: FieldButton.secondary(
                            label: 'Cancel',
                            onPressed: state.isSaving
                                ? null
                                : () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: FieldButton.primary(
                            label: 'Save client',
                            isLoading: state.isSaving,
                            onPressed: _save,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
