import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/architectural_card.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../../domain/entities/client_segment.dart';
import '../bloc/clients_actions.dart';
import '../bloc/clients_bloc.dart';
import '../bloc/clients_state.dart';
import '../widgets/client_card.dart';
import '../widgets/client_detail_sheet.dart';
import '../widgets/client_form_sheet.dart';

/// Tab 3 — Searchable Residential/Commercial CRM directory.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({
    super.key,
    required this.onNewQuoteForClient,
    required this.onOpenQuotePreview,
  });

  final ValueChanged<String> onNewQuoteForClient;
  final ValueChanged<String> onOpenQuotePreview;

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return MultiBlocListener(
      listeners: [
        BlocListener<ClientsBloc, ClientsState>(
          listenWhen: (prev, curr) =>
              prev.error != curr.error && curr.error != null,
          listener: (context, state) async {
            if (ModalRoute.of(context)?.isCurrent != true) return;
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
              prev.feedbackMessage != curr.feedbackMessage &&
              curr.feedbackMessage != null,
          listener: (context, state) {
            final msg = state.feedbackMessage;
            if (msg == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(msg)));
            context.read<ClientsBloc>().add(const ClearClientsToastAction());
          },
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s12,
                AppSpacing.s16,
                AppSpacing.s12,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Clients', style: AppTextStyles.pageTitle),
                  ),
                  FieldButton.primary(
                    label: 'Add',
                    icon: Icons.add_rounded,
                    compact: true,
                    semanticLabel: 'Add client',
                    onPressed: () => ClientFormSheet.show(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              child: Semantics(
                textField: true,
                label: 'Search clients by name, contact, email, or address',
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (value) => context
                      .read<ClientsBloc>()
                      .add(UpdateClientSearchAction(value)),
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: 'Search company or contact',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.iconMuted,
                    ),
                    suffixIcon: BlocBuilder<ClientsBloc, ClientsState>(
                      buildWhen: (prev, curr) =>
                          prev.searchQuery.isEmpty != curr.searchQuery.isEmpty,
                      builder: (context, state) {
                        if (state.searchQuery.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Semantics(
                          button: true,
                          label: 'Clear search',
                          child: IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              context
                                  .read<ClientsBloc>()
                                  .add(const UpdateClientSearchAction(''));
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            BlocBuilder<ClientsBloc, ClientsState>(
              buildWhen: (prev, curr) => prev.activeSegment != curr.activeSegment,
              builder: (context, state) {
                final options = <ClientSegment?>[
                  null,
                  ClientSegment.commercial,
                  ClientSegment.residential,
                ];
                return SizedBox(
                  height: AppSpacing.minTouchTarget,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: options.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.s8),
                    itemBuilder: (context, index) {
                      final segment = options[index];
                      final selected = state.activeSegment == segment;
                      final label = segment == null ? 'All' : segment.label;
                      return Semantics(
                        selected: selected,
                        button: true,
                        label: 'Filter clients: $label',
                        child: InkWell(
                          onTap: () => context
                              .read<ClientsBloc>()
                              .add(SelectClientSegmentAction(segment)),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusControl,
                          ),
                          child: SizedBox(
                            height: AppSpacing.minTouchTarget,
                            child: Center(
                              child: AnimatedContainer(
                                duration: AppSpacing.filterDuration,
                                curve: AppSpacing.motionCurve,
                                constraints: const BoxConstraints(minHeight: 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.textPrimary
                                      : AppColors.inset,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusControl,
                                  ),
                                ),
                                child: Text(
                                  label,
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: selected
                                        ? AppColors.surface
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.s8),
            const Divider(color: AppColors.hairline),
            Expanded(
              child: BlocBuilder<ClientsBloc, ClientsState>(
                buildWhen: (prev, curr) =>
                    prev.clients != curr.clients ||
                    prev.activeSegment != curr.activeSegment ||
                    prev.searchQuery != curr.searchQuery ||
                    prev.isLoading != curr.isLoading,
                builder: (context, state) {
                  final list = state.filteredClients;
                  if (state.isLoading && state.clients.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      children: List<Widget>.generate(
                        4,
                        (_) => Container(
                          height: 76,
                          margin: const EdgeInsets.only(bottom: AppSpacing.s12),
                          decoration: BoxDecoration(
                            color: AppColors.inset,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusCardLarge,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  if (list.isEmpty) {
                    final hasFilter = state.searchQuery.trim().isNotEmpty ||
                        state.activeSegment != null;
                    return ListView(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      children: [
                        EmptyStateView(
                          icon: Icons.business_rounded,
                          title: hasFilter
                              ? 'No clients match your filter'
                              : 'No clients yet',
                          message: hasFilter
                              ? 'Clear search or switch segment to see all accounts.'
                              : 'Add a commercial or residential client to start quoting.',
                          actionLabel: hasFilter ? 'Clear filters' : 'Add client',
                          onAction: () {
                            if (hasFilter) {
                              _searchCtrl.clear();
                              context
                                  .read<ClientsBloc>()
                                  .add(const UpdateClientSearchAction(''));
                              context
                                  .read<ClientsBloc>()
                                  .add(const SelectClientSegmentAction(null));
                            } else {
                              ClientFormSheet.show(context);
                            }
                          },
                        ),
                      ],
                    );
                  }

                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s12,
                      AppSpacing.s16,
                      AppSpacing.bottomNavHeight + safeBottom + AppSpacing.s24,
                    ),
                    children: [
                      ArchitecturalCard(
                        padding: EdgeInsets.zero,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusCardLarge,
                          ),
                          child: Column(
                            children: List<Widget>.generate(list.length, (index) {
                              final summary = list[index];
                              return Column(
                                children: [
                                  ClientCard(
                                    summary: summary,
                                    colorIndex: index,
                                    onTap: () => ClientDetailSheet.show(
                                      context,
                                      summary: summary,
                                      onNewQuoteForClient:
                                          widget.onNewQuoteForClient,
                                      onOpenQuotePreview:
                                          widget.onOpenQuotePreview,
                                    ),
                                  ),
                                  if (index < list.length - 1)
                                    const Padding(
                                      padding: EdgeInsets.only(left: 64),
                                      child: Divider(
                                        color: AppColors.hairline,
                                        height: 1,
                                      ),
                                    ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
