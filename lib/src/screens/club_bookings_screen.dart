import 'package:flutter/material.dart';

import '../data/api_client.dart';
import '../data/formatters.dart';
import '../models/sport_venue_models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class ClubBookingsScreen extends StatefulWidget {
  const ClubBookingsScreen({super.key, required this.api});

  final SportVenueApiClient api;

  @override
  State<ClubBookingsScreen> createState() => _ClubBookingsScreenState();
}

class _ClubBookingsScreenState extends State<ClubBookingsScreen> {
  late Future<List<ApiJsonList>> _requests = _fetch();
  bool _saving = false;

  Future<List<ApiJsonList>> _fetch() => Future.wait([
    widget.api.listClubBookings(),
    widget.api.listClubRefundExpenses(),
  ]);

  Future<void> _refresh() async {
    final requests = _fetch();
    setState(() {
      _requests = requests;
    });
    try {
      await requests;
    } on Exception {
      // The list displays the request error and offers a retry.
    }
  }

  Future<void> _submit(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
    } on Exception catch (error) {
      if (mounted) {
        showAppSnack(
          context,
          error is ApiException
              ? error.message
              : 'Не удалось сохранить решение.',
          tone: SnackTone.failed,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        await _refresh();
      }
    }
  }

  Future<void> _decide(Booking booking, {required bool confirm}) async {
    if (!confirm) {
      final agreed = await confirmAction(
        context,
        title: 'Отклонить бронь?',
        message: 'Бронь отменится. Игрокам вернут полную сумму.',
        confirmLabel: 'Отклонить',
      );
      if (!agreed || !mounted) return;
    }
    await _submit(
      () => widget.api.decideClubBooking(booking.id, confirm: confirm),
    );
  }

  Future<void> _reportExpenses(ApiJsonObject expense) async {
    final amount = expense['amount'] as int;
    final reported = await showDialog<int>(
      context: context,
      builder: (context) {
        int? entered;
        return StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: const Text('Расходы по доле'),
            content: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Фактические расходы, ₽',
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) =>
                  update(() => entered = int.tryParse(value.trim())),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена'),
              ),
              TextButton(
                onPressed: entered == null || entered! < 0
                    ? null
                    : () => Navigator.pop(context, entered),
                child: Text(
                  'Вернуть ${AppFormatters.money((amount - (entered ?? 0)).clamp(0, amount).toInt())}',
                ),
              ),
            ],
          ),
        );
      },
    );
    if (reported == null || !mounted) return;
    await _submit(
      () => widget.api.reportClubRefundExpenses(
        expense['booking_id'] as String,
        expense['share_id'] as String,
        reported,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Бронирования клуба')),
    body: FutureBuilder<List<ApiJsonList>>(
      future: _requests,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: _refresh,
              child: const Text('Повторить загрузку'),
            ),
          );
        }
        final [bookingRows, expenses] = snapshot.requireData;
        final bookings = [
          for (final row in bookingRows)
            Booking.fromJson(
              row,
              venue: Venue.fromJson(row['venue'] as ApiJsonObject),
            ),
        ];
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              if (_saving) const LinearProgressIndicator(),
              Text('Ждут подтверждения', style: context.text.titleLarge),
              if (bookings.isEmpty)
                const ListTile(title: Text('Нет новых броней')),
              for (final booking in bookings)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.draft.venue.name,
                          style: context.text.titleMedium,
                        ),
                        Text(
                          '${AppFormatters.dateFull(booking.draft.date)}, ${booking.draft.timeRange} (мск)',
                        ),
                        if (booking.clubResponseDeadline case final deadline?)
                          Text(
                            'Ответ до ${AppFormatters.moment(deadline)} (мск)',
                          ),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : () => _decide(booking, confirm: true),
                              child: const Text('Подтвердить время'),
                            ),
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : () => _decide(booking, confirm: false),
                              child: const Text('Отклонить'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text('Расходы по возвратам', style: context.text.titleLarge),
              if (expenses.isEmpty)
                const ListTile(title: Text('Клубу не нужно сообщать расходы')),
              for (final expense in expenses)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: AppCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(expense['venue_name'] as String),
                      subtitle: Text(
                        'Доля ${AppFormatters.money(expense['amount'] as int)}\n'
                        'Ответ до ${AppFormatters.moment(DateTime.parse(expense['expense_report_until'] as String).toUtc().add(const Duration(hours: 3)))} (мск)',
                      ),
                      trailing: TextButton(
                        onPressed: _saving
                            ? null
                            : () => _reportExpenses(expense),
                        child: const Text('Указать'),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
