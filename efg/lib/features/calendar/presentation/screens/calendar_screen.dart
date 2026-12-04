import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/calendar_controller.dart';
import '../../domain/calendar_event.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _focusedDay = ref.read(selectedCalendarDateProvider);

  /// Turkish single-letter weekday abbreviations starting on Monday (P, S, Ç, P, C, C, P).
  static const _turkishDowLabels = <int, String>{
    DateTime.monday: 'P',
    DateTime.tuesday: 'S',
    DateTime.wednesday: 'Ç',
    DateTime.thursday: 'P',
    DateTime.friday: 'C',
    DateTime.saturday: 'C',
    DateTime.sunday: 'P',
  };

  String _formatMonthYear(DateTime date) {
    final raw = DateFormat('MMMM y', 'tr_TR').format(date);
    if (raw.isEmpty) return raw;
    return raw[0].toUpperCase() + raw.substring(1);
  }

  Future<void> _openCreateEventSheet(DateTime selectedDate) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CreateEventSheet(initialDate: selectedDate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDay = ref.watch(selectedCalendarDateProvider);
    final viewMode = ref.watch(calendarViewModeProvider);
    final eventsAsync = ref.watch(calendarControllerProvider);
    final canManage = ref.watch(canManageClubProvider);
    final allEvents = eventsAsync.value ?? const <CalendarEvent>[];
    final dayEvents = CalendarController.eventsForDay(allEvents, selectedDay);

    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? IconButton(
                key: const Key('calendar_back'),
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => context.pop(),
              )
            : null,
        title: const Text(AppStrings.calendar),
        actions: [
          _ViewModeToggleBar(
            activeMode: viewMode,
            onSelect: (mode) => ref.read(calendarViewModeProvider.notifier).select(mode),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Takvim yüklenemedi: $err')),
        data: (_) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (viewMode != CalendarViewMode.list) ...[
                // Calendar Card
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                  ),
                  child: TableCalendar<CalendarEvent>(
                    locale: 'tr_TR',
                    firstDay: DateTime(2023, 1, 1),
                    lastDay: DateTime(2027, 12, 31),
                    focusedDay: _focusedDay,
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    calendarFormat: viewMode == CalendarViewMode.week
                        ? CalendarFormat.week
                        : CalendarFormat.month,
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Ay',
                      CalendarFormat.week: 'Hafta',
                    },
                    selectedDayPredicate: (day) => isSameDay(selectedDay, day),
                    eventLoader: (day) => CalendarController.eventsForDay(allEvents, day),
                    onDaySelected: (selected, focused) {
                      ref.read(selectedCalendarDateProvider.notifier).select(selected);
                      setState(() => _focusedDay = focused);
                    },
                    onPageChanged: (focused) {
                      setState(() => _focusedDay = focused);
                    },
                    headerStyle: HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                      titleTextFormatter: (date, _) => _formatMonthYear(date),
                      titleTextStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      leftChevronIcon: Icon(
                        LucideIcons.chevronLeft,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      rightChevronIcon: Icon(
                        LucideIcons.chevronRight,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    daysOfWeekHeight: 28,
                    rowHeight: 44,
                    calendarStyle: CalendarStyle(
                      outsideDaysVisible: true,
                      outsideTextStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: AppColors.textMuted.withValues(alpha: 0.45),
                          ),
                      defaultTextStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                      weekendTextStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                      todayDecoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    calendarBuilders: CalendarBuilders<CalendarEvent>(
                      dowBuilder: (context, day) {
                        final label = _turkishDowLabels[day.weekday] ?? '';
                        return Center(
                          child: Text(
                            label,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        );
                      },
                      markerBuilder: (context, day, events) {
                        if (events.isEmpty) return const SizedBox.shrink();
                        return Positioned(
                          bottom: 4,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final event in events.take(3))
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                  decoration: BoxDecoration(
                                    color: isSameDay(day, selectedDay)
                                        ? Colors.white
                                        : event.accent.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Daily Agenda Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      DateUtilsX.fullDate(selectedDay),
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  if (canManage)
                    TextButton.icon(
                      key: const Key('calendar_add_event'),
                      onPressed: () => _openCreateEventSheet(selectedDay),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                        minimumSize: const Size(0, 36),
                      ),
                      icon: const Icon(LucideIcons.plus, size: 16),
                      label: const Text('Etkinlik Ekle'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (dayEvents.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        LucideIcons.calendarOff,
                        color: AppColors.textMuted,
                        size: 32,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Bu tarihte planlanmış etkinlik bulunmuyor.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: dayEvents.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) => _CalendarEventCard(
                    key: Key('calendar_event_${dayEvents[index].id}'),
                    event: dayEvents[index],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewModeToggleBar extends StatelessWidget {
  const _ViewModeToggleBar({
    required this.activeMode,
    required this.onSelect,
  });

  final CalendarViewMode activeMode;
  final ValueChanged<CalendarViewMode> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = <({Key key, CalendarViewMode mode, IconData icon, String tooltip})>[
      (
        key: Key('calendar_view_month'),
        mode: CalendarViewMode.month,
        icon: LucideIcons.calendarDays,
        tooltip: 'Ay görünümü',
      ),
      (
        key: Key('calendar_view_week'),
        mode: CalendarViewMode.week,
        icon: LucideIcons.columns3,
        tooltip: 'Hafta görünümü',
      ),
      (
        key: Key('calendar_view_list'),
        mode: CalendarViewMode.list,
        icon: LucideIcons.list,
        tooltip: 'Liste görünümü',
      ),
    ];

    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            InkWell(
              key: item.key,
              borderRadius: BorderRadius.circular(8),
              onTap: () => onSelect(item.mode),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: activeMode == item.mode ? colorScheme.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  item.icon,
                  size: 17,
                  color: activeMode == item.mode ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalendarEventCard extends StatelessWidget {
  const _CalendarEventCard({super.key, required this.event});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: event.accent.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 88,
            child: Text(
              event.timeLabel,
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  event.subtitle,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateEventSheet extends ConsumerStatefulWidget {
  const _CreateEventSheet({required this.initialDate});

  final DateTime initialDate;

  @override
  ConsumerState<_CreateEventSheet> createState() => _CreateEventSheetState();
}

class _CreateEventSheetState extends ConsumerState<_CreateEventSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _timeController = TextEditingController(text: '18:00 - 20:00');
  final _subtitleController = TextEditingController(text: 'A Blok Konferans Salonu');
  final EventAccent _accent = EventAccent.orange;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _timeController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    try {
      await ref.read(calendarControllerProvider.notifier).createEvent(
            title: _titleController.text,
            date: widget.initialDate,
            timeLabel: _timeController.text,
            subtitle: _subtitleController.text,
            accent: _accent,
          );
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        bottomInset + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Yeni Etkinlik (${DateUtilsX.fullDate(widget.initialDate)})',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const Key('create_event_title'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Etkinlik Başlığı',
                  hintText: 'Örn. Teknoloji ve Gelecek Paneli',
                  prefixIcon: Icon(LucideIcons.calendarPlus, size: 20),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Etkinlik başlığı gerekli.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('create_event_time'),
                controller: _timeController,
                decoration: const InputDecoration(
                  labelText: 'Saat Aralığı',
                  hintText: '18:00 - 20:00 veya Tüm gün',
                  prefixIcon: Icon(LucideIcons.clock, size: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('create_event_subtitle'),
                controller: _subtitleController,
                decoration: const InputDecoration(
                  labelText: 'Konum / Takım',
                  hintText: 'A Blok Konferans Salonu',
                  prefixIcon: Icon(LucideIcons.mapPin, size: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                key: const Key('create_event_submit'),
                onPressed: _submitting ? null : _submit,
                child: const Text('Etkinliği Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
