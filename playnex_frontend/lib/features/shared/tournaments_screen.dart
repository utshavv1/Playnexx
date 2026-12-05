// lib/features/shared/tournaments_screen.dart
// Free-entry tournaments only.
// Default duration: 2 hours.
// Default registration deadline: 1 hour before start.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';

// ==========================================
// TOURNAMENT LISTING SCREEN
// ==========================================

class TournamentsScreen extends ConsumerWidget {
  final bool manage;

  const TournamentsScreen({
    super.key,
    this.manage = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(tournamentsProvider);

    final mine = manage
        ? const <dynamic>[]
        : (ref.watch(myTournamentsProvider).valueOrNull ?? []);

    bool registered(String id) {
      return mine.any(
            (e) =>
        sv(e['tournamentId']) == id &&
            sv(e['status']) == 'REGISTERED',
      );
    }

    Future<void> act(
        BuildContext c,
        Future<dynamic> Function() f,
        String ok,
        ) async {
      if (await guard(c, f, ok: ok)) {
        if (!c.mounted) return;

        ref.invalidate(tournamentsProvider);
        ref.invalidate(myTournamentsProvider);
        ref.invalidate(dashboardProvider);
        ref.invalidate(seatsProvider);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          manage ? 'Manage tournaments' : 'Tournaments',
        ),
      ),

      // ==========================================
      // CREATE TOURNAMENT BUTTON
      // ==========================================

      floatingActionButton: manage
          ? FloatingActionButton.extended(
        onPressed: () async {
          final created =
          await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) =>
              const CreateTournamentScreen(),
            ),
          );

          if (created == true && context.mounted) {
            ref.invalidate(tournamentsProvider);
            ref.invalidate(dashboardProvider);
            ref.invalidate(seatsProvider);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('New'),
      )
          : null,

      // ==========================================
      // TOURNAMENT LIST
      // ==========================================

      body: asyncView<List>(
        data,
            (list) {
          if (list.isEmpty) {
            return const EmptyState(
              Icons.emoji_events_rounded,
              'No tournaments yet',
              message:
              'Free-entry tournaments will be listed here.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await ref.refresh(tournamentsProvider.future);

              if (!manage) {
                await ref.refresh(
                  myTournamentsProvider.future,
                );
              }
            },

            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,

              itemBuilder: (_, i) {
                final t = list[i];

                final id = sv(t['id']);
                final status = sv(t['status']);

                final max =
                numOf(t['maxParticipants']).toInt();

                final count =
                numOf(t['registeredCount']).toInt();

                final starts = DateTime.parse(
                  sv(t['startAt']),
                );

                final ends = DateTime.parse(
                  sv(t['endAt']),
                );

                final closes = DateTime.parse(
                  sv(t['registrationClosesAt']),
                );

                final now = DateTime.now().toUtc();

                final open = status == 'OPEN' &&
                    closes.isAfter(now) &&
                    starts.isAfter(now);

                final isIn = registered(id);

                final placesRemaining =
                (max - count).clamp(0, max);

                final canComplete =
                !now.isBefore(ends);

                return PxCard(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      // TITLE AND STATUS

                      Row(
                        children: [
                          Icon(
                            Icons.emoji_events_rounded,
                            color: PX.warning,
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              sv(t['title']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),

                          StatusBadge(status),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // FREE ENTRY BADGE

                      Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),

                        decoration: BoxDecoration(
                          color: PX.success.withOpacity(0.12),
                          borderRadius:
                          BorderRadius.circular(20),
                        ),

                        child: Text(
                          'FREE ENTRY',
                          style: TextStyle(
                            color: PX.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      // DESCRIPTION

                      if (sv(t['description']).isNotEmpty)
                        Padding(
                          padding:
                          const EdgeInsets.only(top: 10),

                          child: Text(
                            sv(t['description']),
                            style: TextStyle(
                              color: PX.muted,
                            ),
                          ),
                        ),

                      const SizedBox(height: 12),

                      // TOURNAMENT INFORMATION

                      KV(
                        'Starts',
                        fmtDateTime(t['startAt']),
                      ),

                      KV(
                        'Ends',
                        fmtDateTime(t['endAt']),
                      ),

                      KV(
                        'Duration',
                        minutesBetween(
                          t['startAt'],
                          t['endAt'],
                        ),
                      ),

                      KV(
                        'Registration closes',
                        fmtDateTime(
                          t['registrationClosesAt'],
                        ),
                      ),

                      KV(
                        'Places',
                        '$placesRemaining left of $max',
                      ),

                      const KV('Entry fee', 'Free'),

                      const SizedBox(height: 12),

                      // PARTICIPANT PROGRESS

                      ClipRRect(
                        borderRadius:
                        BorderRadius.circular(10),

                        child: LinearProgressIndicator(
                          value: max > 0
                              ? (count / max)
                              .clamp(0.0, 1.0)
                              .toDouble()
                              : 0.0,

                          minHeight: 7,
                          backgroundColor: PX.muted
                              .withOpacity(0.15),

                          valueColor:
                          AlwaysStoppedAnimation<Color>(
                            count >= max
                                ? PX.warning
                                : PX.primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        '$count of $max participants registered',
                        style: TextStyle(
                          color: PX.muted,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ==========================================
                      // OWNER / STAFF ACTIONS
                      // ==========================================

                      if (manage)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,

                          children: [
                            // CLOSE REGISTRATION

                            if (status == 'OPEN')
                              OutlinedButton(
                                onPressed: () async {
                                  final confirmed =
                                  await confirmDialog(
                                    context,
                                    'Close registration?',
                                    'Gamers will no longer '
                                        'be able to register.',
                                    yes: 'Close registration',
                                  );

                                  if (confirmed &&
                                      context.mounted) {
                                    await act(
                                      context,
                                          () => Api.i.post(
                                        '/tournaments/$id/close',
                                      ),
                                      'Registration closed',
                                    );
                                  }
                                },

                                style:
                                OutlinedButton.styleFrom(
                                  minimumSize:
                                  const Size(100, 40),
                                ),

                                child: const Text('Close'),
                              ),

                            // COMPLETE TOURNAMENT

                            if (status == 'OPEN' ||
                                status == 'CLOSED')
                              OutlinedButton(
                                onPressed: canComplete
                                    ? () async {
                                  final confirmed =
                                  await confirmDialog(
                                    context,
                                    'Complete tournament?',
                                    'The reserved seats '
                                        'will be released.',
                                    yes: 'Complete',
                                  );

                                  if (confirmed &&
                                      context.mounted) {
                                    await act(
                                      context,
                                          () => Api.i.post(
                                        '/tournaments/$id/complete',
                                      ),
                                      'Tournament completed',
                                    );
                                  }
                                }
                                    : null,

                                style:
                                OutlinedButton.styleFrom(
                                  minimumSize:
                                  const Size(100, 40),
                                ),

                                child: const Text('Complete'),
                              ),

                            // CANCEL TOURNAMENT

                            if (status == 'OPEN' ||
                                status == 'CLOSED')
                              OutlinedButton(
                                onPressed: () async {
                                  final confirmed =
                                  await confirmDialog(
                                    context,
                                    'Cancel tournament?',
                                    'Registered gamers will '
                                        'be notified and '
                                        'reserved seats will '
                                        'be released.',
                                    yes: 'Cancel tournament',
                                  );

                                  if (confirmed &&
                                      context.mounted) {
                                    await act(
                                      context,
                                          () => Api.i.post(
                                        '/tournaments/$id/cancel',
                                      ),
                                      'Tournament cancelled',
                                    );
                                  }
                                },

                                style:
                                OutlinedButton.styleFrom(
                                  minimumSize:
                                  const Size(100, 40),

                                  foregroundColor: PX.error,

                                  side: const BorderSide(
                                    color: PX.error,
                                  ),
                                ),

                                child: const Text('Cancel'),
                              ),
                          ],
                        )

                      // ==========================================
                      // GAMER ALREADY REGISTERED
                      // ==========================================

                      else if (isIn)
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: PX.success,
                                  size: 18,
                                ),

                                const SizedBox(width: 8),

                                Text(
                                  status == 'CANCELLED'
                                      ? 'Tournament cancelled'
                                      : status == 'COMPLETED'
                                      ? 'Tournament completed'
                                      : 'You are registered',
                                  style: TextStyle(
                                    color: PX.success,
                                    fontWeight:
                                    FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            if (open)
                              PxButton(
                                'Cancel my registration',
                                outlined: true,

                                onPressed: () async {
                                  final confirmed =
                                  await confirmDialog(
                                    context,
                                    'Cancel registration?',
                                    'Your place will become '
                                        'available to another '
                                        'gamer.',
                                    yes: 'Cancel registration',
                                  );

                                  if (confirmed &&
                                      context.mounted) {
                                    await act(
                                      context,
                                          () => Api.i.delete(
                                        '/tournaments/$id/register',
                                      ),
                                      'Registration cancelled',
                                    );
                                  }
                                },
                              ),
                          ],
                        )

                      // ==========================================
                      // GAMER REGISTRATION
                      // ==========================================

                      else
                        PxButton(
                          !open
                              ? 'Registration closed'
                              : count >= max
                              ? 'Tournament full'
                              : 'Register (free)',

                          onPressed: open && count < max
                              ? () async {
                            final confirmed =
                            await confirmDialog(
                              context,
                              'Register for tournament?',
                              'Entry is free. Confirm '
                                  'your participation in '
                                  '${sv(t['title'])}.',
                              yes: 'Register',
                            );

                            if (confirmed &&
                                context.mounted) {
                              await act(
                                context,
                                    () => Api.i.post(
                                  '/tournaments/$id/register',
                                ),
                                'You are registered!',
                              );
                            }
                          }
                              : null,
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },

        onRetry: () =>
            ref.invalidate(tournamentsProvider),
      ),
    );
  }
}

// ==========================================
// CREATE TOURNAMENT SCREEN
// ==========================================

class CreateTournamentScreen
    extends ConsumerStatefulWidget {
  const CreateTournamentScreen({super.key});

  @override
  ConsumerState<CreateTournamentScreen> createState() =>
      _CreateState();
}

class _CreateState
    extends ConsumerState<CreateTournamentScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();

  final _max = TextEditingController(text: '16');

  final Set<String> _seats = {};

  DateTime? _start;
  DateTime? _end;
  DateTime? _closes;

  bool _busy = false;

  // ==========================================
  // DISPOSE CONTROLLERS
  // ==========================================

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _max.dispose();

    super.dispose();
  }

  // ==========================================
  // CALCULATE TOURNAMENT DURATION
  // ==========================================

  int? get _durationMinutes {
    if (_start == null || _end == null) {
      return null;
    }

    final start = DateTime.parse(
      nptToIso(_start!),
    );

    final end = DateTime.parse(
      nptToIso(_end!),
    );

    return end.difference(start).inMinutes;
  }

  bool get _validDuration {
    final duration = _durationMinutes;

    return duration != null &&
        duration >= 60 &&
        duration <= 480;
  }

  // ==========================================
  // DATE AND TIME PICKER
  // ==========================================

  Future<DateTime?> _pick(DateTime? cur) async {
    final now = nptNow();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final lastDate = DateTime(
      now.year + 1,
      now.month,
      now.day,
    );

    var initial = cur == null
        ? today
        : DateTime(
      cur.year,
      cur.month,
      cur.day,
    );

    if (initial.isBefore(today)) {
      initial = today;
    }

    if (initial.isAfter(lastDate)) {
      initial = lastDate;
    }

    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: lastDate,
    );

    if (d == null || !mounted) {
      return null;
    }

    final t = await showTimePicker(
      context: context,

      initialTime: TimeOfDay.fromDateTime(
        cur ?? now,
      ),
    );

    if (t == null || !mounted) {
      return null;
    }

    // Store Kathmandu wall-clock fields consistently.
    // nptToIso() converts these fields to actual UTC.
    // Seconds and milliseconds are automatically zero.

    return DateTime.utc(
      d.year,
      d.month,
      d.day,
      t.hour,
      t.minute,
    );
  }

  // ==========================================
  // DATE SELECTION BUTTON
  // ==========================================

  Widget _dateBtn(
      String label,
      DateTime? v,
      void Function(DateTime) update,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: OutlinedButton.icon(
        onPressed: _busy
            ? null
            : () async {
          FocusScope.of(context).unfocus();

          final d = await _pick(v);

          if (d != null && mounted) {
            setState(() => update(d));
          }
        },

        icon: const Icon(Icons.event),

        label: Text(
          v == null
              ? label
              : '$label: ${DateFormat(
            'EEE, d MMM • h:mm a',
          ).format(v)}',
        ),
      ),
    );
  }

  // ==========================================
  // CREATE TOURNAMENT API REQUEST
  // ==========================================

  Future<void> _submit() async {
    if (_busy) return;

    FocusScope.of(context).unfocus();

    // ==========================================
    // VALIDATE TITLE
    // ==========================================

    final title = _title.text.trim();

    if (title.length < 3) {
      toast(
        context,
        'Enter a tournament title of at least '
            '3 characters.',
        error: true,
      );

      return;
    }

    // ==========================================
    // VALIDATE PARTICIPANTS
    // ==========================================

    final maxParticipants = int.tryParse(
      _max.text.trim(),
    );

    if (maxParticipants == null ||
        maxParticipants < 2 ||
        maxParticipants > 128) {
      toast(
        context,
        'Maximum participants must be '
            'between 2 and 128.',
        error: true,
      );

      return;
    }

    // ==========================================
    // VALIDATE SEATS
    // ==========================================

    if (_seats.isEmpty) {
      toast(
        context,
        'Select at least one seat.',
        error: true,
      );

      return;
    }

    // ==========================================
    // VALIDATE DATES
    // ==========================================

    if (_start == null ||
        _end == null ||
        _closes == null) {
      toast(
        context,
        'Select all three tournament dates.',
        error: true,
      );

      return;
    }

    // Convert Nepal wall-clock time to UTC.

    final startIso = nptToIso(_start!);
    final endIso = nptToIso(_end!);
    final closesIso = nptToIso(_closes!);

    final start = DateTime.parse(startIso);
    final end = DateTime.parse(endIso);
    final closes = DateTime.parse(closesIso);

    final now = DateTime.now().toUtc();

    // ==========================================
    // VALIDATE START TIME
    // ==========================================

    if (!start.isAfter(now)) {
      toast(
        context,
        'Tournament must start in the future.',
        error: true,
      );

      return;
    }

    // ==========================================
    // VALIDATE END TIME
    // ==========================================

    if (!end.isAfter(start)) {
      toast(
        context,
        'End time must be after the start time.',
        error: true,
      );

      return;
    }

    // ==========================================
    // VALIDATE DURATION: 60–480 MINUTES
    // ==========================================

    final durationMilliseconds =
        end.difference(start).inMilliseconds;

    final duration =
        end.difference(start).inMinutes;

    if (durationMilliseconds % 60000 != 0 ||
        duration < 60 ||
        duration > 480) {
      toast(
        context,
        'Tournament must last between 1 and 8 hours. '
            'Selected duration: $duration minutes.',
        error: true,
      );

      return;
    }

    // ==========================================
    // VALIDATE REGISTRATION DEADLINE
    // ==========================================

    if (!closes.isAfter(now)) {
      toast(
        context,
        'Registration deadline must be in the future.',
        error: true,
      );

      return;
    }

    if (closes.isAfter(start)) {
      toast(
        context,
        'Registration must close before or at '
            'the tournament start.',
        error: true,
      );

      return;
    }

    // ==========================================
    // PREPARE REQUEST BODY
    // ==========================================

    final body = {
      'title': title,
      'description': _desc.text.trim(),
      'seatIds': _seats.toList(),
      'startAt': startIso,
      'endAt': endIso,
      'registrationClosesAt': closesIso,
      'maxParticipants': maxParticipants,
    };

    // No entryFee field is required.
    // All tournaments remain free.

    // ==========================================
    // DEBUG INFORMATION
    // ==========================================

    debugPrint('================================');
    debugPrint('Creating tournament: $title');
    debugPrint('Start: $startIso');
    debugPrint('End: $endIso');
    debugPrint('Registration closes: $closesIso');
    debugPrint('Duration: $duration minutes');
    debugPrint('Participants: $maxParticipants');
    debugPrint('Selected seats: ${_seats.length}');
    debugPrint('Entry fee: Free');
    debugPrint('================================');

    // ==========================================
    // SEND API REQUEST
    // ==========================================

    setState(() => _busy = true);

    final ok = await guard(
      context,
          () => Api.i.post(
        '/tournaments',
        body: body,
      ),
      ok: 'Tournament created',
    );

    if (!mounted) return;

    setState(() => _busy = false);

    if (ok) {
      ref.invalidate(tournamentsProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(seatsProvider);

      Navigator.of(context).pop(true);
    }
  }

  // ==========================================
  // FREE ENTRY INFORMATION
  // ==========================================

  Widget _freeEntryCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: PX.success.withOpacity(0.10),

        borderRadius: BorderRadius.circular(12),

        border: Border.all(
          color: PX.success.withOpacity(0.6),
        ),
      ),

      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: PX.success,
            size: 24,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  'Free-entry tournament',
                  style: TextStyle(
                    color: PX.success,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Gamers can register without '
                      'paying an entry fee.',
                  style: TextStyle(
                    color: PX.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TOURNAMENT DURATION CARD
  // ==========================================

  Widget _durationCard() {
    final duration = _durationMinutes;

    if (duration == null) {
      return const SizedBox.shrink();
    }

    final color = _validDuration
        ? PX.success
        : PX.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: color.withOpacity(0.10),

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: color),
      ),

      child: Row(
        children: [
          Icon(
            _validDuration
                ? Icons.check_circle_outline
                : Icons.error_outline,

            color: color,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              _validDuration
                  ? 'Duration: ${duration ~/ 60}h '
                  '${duration % 60}m'
                  : 'Invalid duration: $duration minutes. '
                  'Allowed: 60–480 minutes.',

              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REGISTRATION DEADLINE INFORMATION
  // ==========================================

  Widget _registrationCard() {
    if (_start == null || _closes == null) {
      return const SizedBox.shrink();
    }

    final start = DateTime.parse(
      nptToIso(_start!),
    );

    final closes = DateTime.parse(
      nptToIso(_closes!),
    );

    final valid =
        closes.isAfter(DateTime.now().toUtc()) &&
            !closes.isAfter(start);

    final color = valid
        ? PX.success
        : PX.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: color.withOpacity(0.08),

        borderRadius: BorderRadius.circular(12),

        border: Border.all(
          color: color.withOpacity(0.6),
        ),
      ),

      child: Row(
        children: [
          Icon(
            valid
                ? Icons.check_circle_outline
                : Icons.error_outline,

            color: color,
            size: 20,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              valid
                  ? 'Registration deadline is valid.'
                  : 'Registration must close in the '
                  'future and before or at the '
                  'tournament start.',

              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BUILD CREATE TOURNAMENT SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final seatsData = ref.watch(seatsProvider);

    final seats = (
        seatsData.valueOrNull ?? []
    ).where(
          (s) => sv(s['status']) == 'ACTIVE',
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('New tournament'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        keyboardDismissBehavior:
        ScrollViewKeyboardDismissBehavior.onDrag,

        children: [
          // ==========================================
          // TOURNAMENT DETAILS
          // ==========================================

          const SectionTitle('Tournament details'),

          PxField(
            _title,
            'Title',
          ),

          PxField(
            _desc,
            'Game / description',
            maxLines: 3,
          ),

          PxField(
            _max,
            'Max participants (2–128)',
            keyboard: TextInputType.number,
          ),

          const SizedBox(height: 8),

          // ==========================================
          // FREE ENTRY
          // ==========================================

          _freeEntryCard(),

          const SizedBox(height: 20),

          // ==========================================
          // TOURNAMENT SCHEDULE
          // ==========================================

          const SectionTitle('Tournament schedule'),

          Text(
            'All times are in Nepal time (NPT). '
                'Tournament duration must be between '
                '1 and 8 hours.',

            style: TextStyle(
              color: PX.muted,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 14),

          // START DATE

          _dateBtn(
            'Starts',
            _start,
                (d) {
              _start = d;

              // Default duration: 2 hours.

              _end = d.add(
                const Duration(hours: 2),
              );

              // Default registration deadline:
              // 1 hour before tournament start.

              final suggested = d.subtract(
                const Duration(hours: 1),
              );

              _closes = suggested.isAfter(nptNow())
                  ? suggested
                  : d;
            },
          ),

          // END DATE

          _dateBtn(
            'Ends',
            _end,
                (d) {
              _end = d;
            },
          ),

          // REGISTRATION DEADLINE

          _dateBtn(
            'Registration closes',
            _closes,
                (d) {
              _closes = d;
            },
          ),

          // DURATION VALIDATION

          _durationCard(),

          // REGISTRATION DEADLINE VALIDATION

          _registrationCard(),

          // ==========================================
          // SEAT SELECTION
          // ==========================================

          const SectionTitle('Seats to reserve'),

          Row(
            children: [
              Expanded(
                child: Text(
                  '${_seats.length} seats selected',

                  style: TextStyle(
                    color: PX.muted,
                    fontSize: 12,
                  ),
                ),
              ),

              if (seats.isNotEmpty)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                    setState(() {
                      _seats.clear();

                      _seats.addAll(
                        seats.map(
                              (s) => sv(s['id']),
                        ),
                      );
                    });
                  },

                  child: const Text('Select all'),
                ),

              if (_seats.isNotEmpty)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                    setState(() {
                      _seats.clear();
                    });
                  },

                  child: const Text('Clear'),
                ),
            ],
          ),

          const SizedBox(height: 10),

          // SEAT LOADING STATE

          if (seatsData.isLoading && seats.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),

              child: Center(
                child: CircularProgressIndicator(),
              ),
            )

          // SEAT ERROR STATE

          else if (seatsData.hasError && seats.isEmpty)
            Column(
              children: [
                Text(
                  'Unable to load available seats.',

                  style: TextStyle(
                    color: PX.error,
                  ),
                ),

                TextButton(
                  onPressed: () {
                    ref.invalidate(seatsProvider);
                  },

                  child: const Text('Retry'),
                ),
              ],
            )

          // NO ACTIVE SEATS

          else if (seats.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),

                child: Text(
                  'No active seats are available.',

                  style: TextStyle(
                    color: PX.muted,
                  ),
                ),
              )

            // SEAT CHIPS

            else
              Wrap(
                spacing: 8,
                runSpacing: 8,

                children: [
                  for (final s in seats)
                    FilterChip(
                      label: Text(
                        sv(s['code']),
                      ),

                      selected: _seats.contains(
                        sv(s['id']),
                      ),

                      onSelected: _busy
                          ? null
                          : (v) {
                        setState(() {
                          if (v) {
                            _seats.add(
                              sv(s['id']),
                            );
                          } else {
                            _seats.remove(
                              sv(s['id']),
                            );
                          }
                        });
                      },
                    ),
                ],
              ),

          const SizedBox(height: 20),

          // ==========================================
          // SEAT RESERVATION INFORMATION
          // ==========================================

          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: PX.surface,

              borderRadius: BorderRadius.circular(12),
            ),

            child: Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Icon(
                  Icons.info_outline,
                  color: PX.secondary,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Selected seats will be reserved '
                        'for the tournament and blocked '
                        'from normal bookings during the '
                        'scheduled period. Seat availability '
                        'will be verified by the server.',

                    style: TextStyle(
                      color: PX.muted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ==========================================
          // CREATE TOURNAMENT BUTTON
          // ==========================================

          PxButton(
            'Create tournament',
            loading: _busy,
            onPressed: _busy ? null : _submit,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}