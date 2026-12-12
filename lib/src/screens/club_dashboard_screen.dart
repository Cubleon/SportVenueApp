import 'dart:async';

import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart' as maplibre;

import '../../l10n/l10n.dart';
import '../data/api_client.dart';
import '../data/app_controller.dart';
import '../models/sport_venue_models.dart';
import '../router.dart' show Routes, ShareLinkButton, canShareLinks;
import 'venue_screen.dart';
import '../data/formatters.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

/// Club accounts manage their own catalogue and published availability here.
class ClubDashboardScreen extends StatefulWidget {
  const ClubDashboardScreen({
    super.key,
    required this.api,
    required this.onLogout,
    this.accountClubName,
    this.controller,
  });

  final SportVenueApiClient api;

  /// The app's state, for showing a venue as players see it. Without it
  /// (in tests of the cabinet alone) that button is not offered.
  final AppController? controller;
  final VoidCallback onLogout;
  final String? accountClubName;

  @override
  State<ClubDashboardScreen> createState() => _ClubDashboardScreenState();
}

class _ClubDashboardScreenState extends State<ClubDashboardScreen> {
  ApiJsonList _clubs = [];
  ApiJsonList _venues = [];
  ApiJsonList _sports = [];
  String? _selectedClubId;
  bool _loading = true;
  String? _error;
  String? _operationError;
  VoidCallback? _retryOperation;
  bool _confirmingDelete = false;
  String? _deletingTarget;

  /// The free-time windows each venue has published and that have not yet
  /// ended, by venue id. Null until loaded, or when loading them failed: the
  /// cabinet then says nothing about visibility or figures rather than
  /// guess.
  Map<String, List<ApiJsonObject>>? _windows;

  Map<String, int>? get _windowCounts =>
      _windows?.map((id, windows) => MapEntry(id, windows.length));

  bool get _managing => _confirmingDelete || _deletingTarget != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool keepCurrentData = false}) async {
    if (_managing && !keepCurrentData) return;
    setState(() {
      _loading = !keepCurrentData;
      _error = null;
      _operationError = null;
      _retryOperation = null;
    });
    try {
      final results = await Future.wait([
        widget.api.listManagedClubs(),
        widget.api.listManagedVenues(),
        widget.api.listSports(),
      ]);
      if (!mounted) return;
      setState(() {
        _clubs = results[0];
        _venues = results[1];
        _sports = results[2];
        if (!_clubs.any((club) => club['id'] == _selectedClubId)) {
          _selectedClubId = _clubs.firstOrNull?['id'] as String?;
        }
        _loading = false;
      });
      unawaited(_loadWindowCounts());
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (keepCurrentData) {
          _operationError = _apiError(
            context.l10n,
            error,
            context.l10n.clubDeletedReloadFailed,
          );
          _retryOperation = () => _load(keepCurrentData: true);
        } else {
          _error = _apiError(context.l10n, error, context.l10n.clubLoadFailed);
        }
      });
    }
  }

  /// «Клуб доступен игрокам» used to appear with the first venue, before a
  /// single hour was open to book. Whether anything is published is only
  /// known per venue, so it is asked per venue.
  Future<void> _loadWindowCounts() async {
    final venues = List.of(_venues);
    try {
      final lists = await Future.wait([
        for (final venue in venues)
          widget.api.listManagedAvailability(venue['id'] as String),
      ]);
      if (!mounted) return;
      final now = DateTime.now().toUtc();
      setState(() {
        _windows = {
          for (var i = 0; i < venues.length; i++)
            venues[i]['id'] as String: lists[i]
                .where(
                  (window) => DateTime.parse(
                    window['ends_at'] as String,
                  ).toUtc().isAfter(now),
                )
                .toList(),
        };
      });
    } catch (_) {
      if (mounted) setState(() => _windows = null);
    }
  }

  Future<void> _openSchedule(ApiJsonObject venue) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AvailabilityScreen(api: widget.api, venue: venue),
      ),
    );
    if (mounted) await _loadWindowCounts();
  }

  /// The venue's page as players see it, with the hours the club has
  /// published and booking switched off.
  Future<void> _preview(ApiJsonObject club, ApiJsonObject venue) async {
    final controller = widget.controller;
    if (controller == null) return;
    final id = venue['id'] as String;
    final asPlayersSee = Venue.fromJson({
      ...venue,
      'address': club['address'],
      'geo_lat': club['geo_lat'],
      'geo_lng': club['geo_lng'],
      'description': venue['description'] ?? '',
      'rating': 0,
      'managed_schedule': true,
    });
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VenueScreen(
          controller: controller,
          venue: asPlayersSee,
          preview: true,
          loadFreeHours: (day) async =>
              freeHoursOf(await widget.api.listManagedAvailability(id), day),
        ),
      ),
    );
  }

  Future<void> _editClub([ApiJsonObject? club]) async {
    if (_managing) return;
    final savedId = await _showEditor<String>(
      context,
      _ClubEditor(
        api: widget.api,
        club: club,
        initialName: _clubs.isEmpty ? widget.accountClubName ?? '' : '',
      ),
    );
    if (!mounted || savedId == null) return;
    _selectedClubId = savedId;
    await _load();
  }

  Future<void> _editVenue(ApiJsonObject club, [ApiJsonObject? venue]) async {
    if (_managing) return;
    final saved = await _showEditor<bool>(
      context,
      _VenueEditor(
        api: widget.api,
        clubId: club['id'] as String,
        sports: _sports,
        venue: venue,
      ),
    );
    if (mounted && saved == true) await _load();
  }

  Future<void> _deleteManagedItem(
    ApiJsonObject item, {
    required bool isClub,
  }) async {
    if (_managing || _loading) return;
    final id = item['id'] as String;
    final name = item['name'] as String;
    setState(() {
      _confirmingDelete = true;
      _operationError = null;
      _retryOperation = null;
    });
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            isClub
                ? context.l10n.deleteClubQuestion(name)
                : context.l10n.deleteVenueQuestion(name),
          ),
          content: Text(
            isClub ? context.l10n.deleteClubBody : context.l10n.deleteVenueBody,
          ),
          actions: [
            TextButton(
              key: const ValueKey('cancel-delete-managed'),
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              key: const ValueKey('confirm-delete-managed'),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.deleteAction),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      setState(() {
        _confirmingDelete = false;
        _deletingTarget = '${isClub ? 'club' : 'venue'}:$id';
      });
      if (isClub) {
        await widget.api.deleteManagedClub(id);
      } else {
        await widget.api.deleteManagedVenue(id);
      }
      if (!mounted) return;
      // A confirmed server deletion remains reflected even if reloading fails.
      setState(() {
        if (isClub) {
          _clubs.removeWhere((club) => club['id'] == id);
          _venues.removeWhere((venue) => venue['club_id'] == id);
          if (_selectedClubId == id) {
            _selectedClubId = _clubs.firstOrNull?['id'] as String?;
          }
        } else {
          _venues.removeWhere((venue) => venue['id'] == id);
        }
      });
      await _load(keepCurrentData: true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        final l10n = context.l10n;
        _operationError = error is ApiException && error.statusCode == 409
            ? (isClub ? l10n.clubDeleteBlocked : l10n.venueDeleteBlocked)
            : _apiError(
                l10n,
                error,
                isClub ? l10n.clubDeleteFailed : l10n.venueDeleteFailed,
              );
        _retryOperation = () => _deleteManagedItem(item, isClub: isClub);
      });
    } finally {
      if (mounted) {
        setState(() {
          _confirmingDelete = false;
          _deletingTarget = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final club = _clubs
        .where((item) => item['id'] == _selectedClubId)
        .firstOrNull;
    final venues = _venues
        .where((item) => item['club_id'] == _selectedClubId)
        .toList();
    // The way out, at the foot of the page and asking first. In the header
    // it sat a thumb's width from «Обновить» and signed the club out on
    // the first touch, where a player's «Выйти» always asks.
    final logout = Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Center(
        child: TextButton(
          key: const ValueKey('club-logout'),
          onPressed: _managing ? null : _confirmLogout,
          child: Text(context.l10n.logout),
        ),
      ),
    );
    return Scaffold(
      key: const ValueKey('club-dashboard'),
      body: SafeArea(
        child: Column(
          children: [
            // The same header as every other inner screen. It has no way
            // back: the cabinet is where a club account starts.
            ScreenTitleBar(
              title: context.l10n.clubDashboardTitle,
              trailing: IconButton(
                tooltip: context.l10n.refresh,
                onPressed: _loading || _managing ? null : _load,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    _body(context, club, venues, logout, constraints.maxWidth),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _venueCard(
    BuildContext context,
    ApiJsonObject club,
    ApiJsonObject venue,
  ) => AppCard(
    key: ValueKey('managed-venue-${venue['id']}'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CardHeading(
          title: venue['name'] as String,
          onEdit: _managing ? null : () => _editVenue(club, venue),
          tooltip: context.l10n.editVenue,
          deleteKey: ValueKey('delete-managed-venue-${venue['id']}'),
          deleteTooltip: context.l10n.deleteVenue,
          deleting: _deletingTarget == 'venue:${venue['id']}',
          onDelete: _managing
              ? null
              : () => _deleteManagedItem(venue, isClub: false),
        ),
        const SizedBox(height: 8),
        Text(
          _sports
              .where(
                (sport) => (venue['sport_ids'] as List).contains(sport['id']),
              )
              .map((sport) => sport['name'])
              .join(' · '),
          style: context.text.bodyMedium?.copyWith(color: context.colors.muted),
        ),
        const SizedBox(height: 8),
        // The same price as everywhere else in the
        // app: «2 500 ₽/час», not «2500 ₽ / час».
        Text(
          context.l10n.venuePriceCapacity(
            AppFormatters.money(venue['base_price_per_hour'] as int),
            venue['capacity_max'] as int,
          ),
          style: AppTheme.numeric(context.text.bodyMedium),
        ),
        if (_windowCounts?[venue['id']] == 0) ...[
          const SizedBox(height: 8),
          Text(
            context.l10n.venueNoFreeTime,
            key: ValueKey('venue-no-free-time-${venue['id']}'),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.warning,
            ),
          ),
        ],
        const SizedBox(height: 18),
        PrimaryButton(
          label: context.l10n.venueSchedule,
          icon: Icons.calendar_month_outlined,
          tone: ButtonTone.neutral,
          onPressed: _managing ? null : () => _openSchedule(venue),
        ),
        if (widget.controller != null || canShareLinks)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                if (widget.controller != null)
                  TextButton.icon(
                    key: ValueKey('preview-venue-${venue['id']}'),
                    onPressed: _managing ? null : () => _preview(club, venue),
                    icon: const Icon(Icons.visibility_outlined),
                    label: Text(context.l10n.venueAsPlayersSee),
                  ),
                const Spacer(),
                // A link to the venue's page, for the club's own chats and
                // social pages.
                if (canShareLinks)
                  ShareLinkButton(
                    key: ValueKey('share-managed-venue-${venue['id']}'),
                    tooltip: context.l10n.shareVenue,
                    location: Routes.venue(venue['id'] as String),
                  ),
              ],
            ),
          ),
      ],
    ),
  );

  /// A new club's way to its first booking: the club, a venue, free time.
  /// Gone once all three are done. The first step is the empty cabinet's own
  /// card, so this starts once the club exists.
  Widget? _firstSteps(
    BuildContext context,
    ApiJsonObject club,
    List<ApiJsonObject> venues,
  ) {
    final windows = _windows;
    if (venues.isNotEmpty && windows == null) return null;
    final withoutTime = venues
        .where((venue) => (windows?[venue['id']] ?? const []).isEmpty)
        .toList();
    final hasTime = venues.isNotEmpty && withoutTime.length < venues.length;
    if (venues.isNotEmpty && hasTime) return null;
    final l10n = context.l10n;
    return AppCard(
      key: const ValueKey('club-first-steps'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.firstStepsTitle, style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text(
            l10n.firstStepsBody,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 16),
          _StepRow(number: 1, label: l10n.firstStepClub, done: true),
          _StepRow(
            number: 2,
            label: l10n.firstStepVenue,
            done: venues.isNotEmpty,
            action: venues.isEmpty
                ? TextButton(
                    key: const ValueKey('first-step-venue'),
                    onPressed: _managing ? null : () => _editVenue(club),
                    child: Text(l10n.firstStepAdd),
                  )
                : null,
          ),
          _StepRow(
            number: 3,
            label: l10n.firstStepTime,
            done: hasTime,
            action: venues.isNotEmpty
                ? TextButton(
                    key: const ValueKey('first-step-time'),
                    onPressed: _managing
                        ? null
                        : () => _openSchedule(withoutTime.first),
                    child: Text(l10n.publish),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  /// What players can do with the club right now, under its address.
  Widget? _visibilityNote(BuildContext context, List<ApiJsonObject> venues) {
    final counts = _windowCounts;
    final String text;
    final bool ready;
    if (venues.isEmpty) {
      text = context.l10n.clubNeedsVenue;
      ready = false;
    } else if (counts == null ||
        venues.any((venue) => !counts.containsKey(venue['id']))) {
      return null;
    } else if (venues.any((venue) => (counts[venue['id']] ?? 0) > 0)) {
      text = context.l10n.clubVisible;
      ready = true;
    } else {
      text = context.l10n.clubNeedsFreeTime;
      ready = false;
    }
    return Text(
      text,
      key: const ValueKey('club-visibility-note'),
      style: context.text.bodySmall?.copyWith(
        color: ready ? context.colors.accent : context.colors.warning,
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await confirmAction(
      context,
      title: context.l10n.logoutQuestion,
      message: context.l10n.clubLogoutMessage,
      confirmLabel: context.l10n.logoutConfirm,
      cancelLabel: context.l10n.logoutCancel,
    );
    if (confirmed && mounted) widget.onLogout();
  }

  Widget _body(
    BuildContext context,
    ApiJsonObject? club,
    List<ApiJsonObject> venues,
    Widget logout,
    double width,
  ) {
    // On a computer screen the venues go two to a row.
    final wide = width >= 840;
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? ListView(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
            children: [
              _LoadError(message: _error!, retry: _load),
              logout,
            ],
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Text(
                  context.l10n.clubOnMapTitle,
                  style: context.text.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  context.l10n.clubOnMapBody,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                if (club == null ? null : _firstSteps(context, club, venues)
                    case final steps?) ...[
                  steps,
                  const SizedBox(height: 24),
                ],
                if (club != null && venues.isNotEmpty && _windows != null) ...[
                  _ClubFigures(venues: venues, windows: _windows!, wide: wide),
                  const SizedBox(height: 24),
                ],
                if (_deletingTarget != null) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 16),
                ],
                if (_operationError != null) ...[
                  AppCard(
                    key: const ValueKey('club-management-error'),
                    borderColor: context.colors.error,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _operationError!,
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.error,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          key: const ValueKey('retry-managed-operation'),
                          onPressed: _managing ? null : _retryOperation,
                          child: Text(context.l10n.retry),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_clubs.isEmpty)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.add_location_alt_outlined,
                          size: 36,
                          color: context.colors.accent,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          context.l10n.clubStartTitle,
                          style: context.text.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.clubStartBody,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.muted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          key: const ValueKey('create-first-club'),
                          label: context.l10n.addClub,
                          icon: Icons.add_rounded,
                          onPressed: _managing ? null : _editClub,
                        ),
                      ],
                    ),
                  ),
                if (_clubs.isNotEmpty) ...[
                  if (_clubs.length > 1) ...[
                    DropdownButtonFormField<String>(
                      key: ValueKey('select-managed-club-$_selectedClubId'),
                      initialValue: _selectedClubId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.clubPicker,
                      ),
                      items: _clubs
                          .map(
                            (item) => DropdownMenuItem(
                              value: item['id'] as String,
                              child: Text(item['name'] as String),
                            ),
                          )
                          .toList(),
                      onChanged: _managing
                          ? null
                          : (id) => setState(() => _selectedClubId = id),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (club != null) ...[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CardHeading(
                            title: club['name'] as String,
                            onEdit: _managing ? null : () => _editClub(club),
                            tooltip: context.l10n.editClub,
                            deleteKey: ValueKey(
                              'delete-managed-club-${club['id']}',
                            ),
                            deleteTooltip: context.l10n.deleteClub,
                            deleting: _deletingTarget == 'club:${club['id']}',
                            onDelete: _managing
                                ? null
                                : () => _deleteManagedItem(club, isClub: true),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 18,
                                color: context.colors.muted,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(club['address'] as String)),
                            ],
                          ),
                          if ((club['description'] as String? ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                club['description'] as String,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.muted,
                                ),
                              ),
                            ),
                          if (_visibilityNote(context, venues)
                              case final note?) ...[
                            const SizedBox(height: 12),
                            note,
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      context.l10n.clubVenuesTitle,
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.clubVenuesBody,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (wide)
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          for (final venue in venues)
                            SizedBox(
                              width: (width - 40 - 16) / 2,
                              child: _venueCard(context, club, venue),
                            ),
                        ],
                      )
                    else
                      for (final venue in venues)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _venueCard(context, club, venue),
                        ),
                    if (wide && venues.isNotEmpty) const SizedBox(height: 16),
                    PrimaryButton(
                      key: const ValueKey('create-managed-venue'),
                      label: context.l10n.addVenue,
                      icon: Icons.add_rounded,
                      onPressed: _managing ? null : () => _editVenue(club),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: _managing ? null : _editClub,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: Text(context.l10n.addAnotherClub),
                  ),
                ],
                logout,
              ],
            ),
          );
  }
}

class _ClubEditor extends StatefulWidget {
  const _ClubEditor({required this.api, this.club, this.initialName = ''});

  final SportVenueApiClient api;
  final ApiJsonObject? club;
  final String initialName;

  @override
  State<_ClubEditor> createState() => _ClubEditorState();
}

class _ClubEditorState extends State<_ClubEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.club?['name'] as String? ?? widget.initialName,
  );
  late final _address = TextEditingController(
    text: widget.club?['address'] as String?,
  );
  late final _description = TextEditingController(
    text: widget.club?['description'] as String?,
  );
  late maplibre.Geographic? _point = widget.club == null
      ? null
      : maplibre.Geographic(
          lon: (widget.club!['geo_lng'] as num).toDouble(),
          lat: (widget.club!['geo_lat'] as num).toDouble(),
        );
  bool _saving = false;
  bool _locationMissing = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final valid = _formKey.currentState!.validate();
    setState(() => _locationMissing = _point == null);
    if (!valid || _point == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = <String, Object?>{
        'name': _name.text.trim(),
        'address': _address.text.trim(),
        'description': _description.text.trim(),
        'geo_lat': _point!.lat,
        'geo_lng': _point!.lon,
        'city_id': widget.club?['city_id'] ?? 'moscow',
      };
      final club = widget.club == null
          ? await widget.api.createManagedClub(data: data)
          : await widget.api.updateManagedClub(
              widget.club!['id'] as String,
              data: data,
            );
      if (mounted) Navigator.pop(context, club['id'] as String);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _apiError(context.l10n, error, context.l10n.clubSaveFailed);
      });
    }
  }

  Future<void> _selectLocation() async {
    final point = await Navigator.of(context).push<maplibre.Geographic>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _LocationPicker(initialPoint: _point),
      ),
    );
    if (!mounted || point == null) return;
    setState(() {
      _point = point;
      _locationMissing = false;
    });
  }

  @override
  Widget build(BuildContext context) => _EditorFrame(
    title: widget.club == null ? context.l10n.newClub : context.l10n.editClub,
    saving: _saving,
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const ValueKey('club-name-field'),
            controller: _name,
            enabled: !_saving,
            maxLength: 160,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.clubNameLabel,
              counterText: '',
            ),
            validator: (value) => _required(context.l10n, value),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('club-address-field'),
            controller: _address,
            enabled: !_saving,
            maxLength: 240,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.clubAddressLabel,
              hintText: context.l10n.clubAddressHint,
              counterText: '',
            ),
            validator: (value) => _required(context.l10n, value, minLength: 3),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            key: const ValueKey('club-select-location'),
            label: _point == null
                ? context.l10n.pickOnMap
                : context.l10n.changeMapPoint,
            icon: Icons.location_on_outlined,
            tone: ButtonTone.neutral,
            onPressed: _saving ? null : _selectLocation,
          ),
          const SizedBox(height: 8),
          Text(
            _locationMissing
                ? context.l10n.clubLocationMissing
                : _point == null
                ? context.l10n.clubLocationHint
                : '${_point!.lat.toStringAsFixed(6)}, ${_point!.lon.toStringAsFixed(6)}',
            style: context.text.bodySmall?.copyWith(
              color: _locationMissing
                  ? context.colors.error
                  : context.colors.muted,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _description,
            enabled: !_saving,
            maxLength: 5000,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.clubAboutLabel,
              counterText: '',
            ),
          ),
          if (_error != null) _InlineError(message: _error!),
          const SizedBox(height: 16),
          PrimaryButton(
            key: const ValueKey('save-managed-club'),
            label: context.l10n.saveClub,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    ),
  );
}

class _LocationPicker extends StatefulWidget {
  const _LocationPicker({this.initialPoint});

  final maplibre.Geographic? initialPoint;

  @override
  State<_LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<_LocationPicker> {
  late maplibre.Geographic? _point = widget.initialPoint;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.clubLocationTitle)),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Text(
            context.l10n.clubLocationBody,
            style: context.text.bodyMedium,
          ),
        ),
        Expanded(
          child: maplibre.MapLibreMap(
            key: const ValueKey('club-location-map'),
            options: maplibre.MapOptions(
              initStyle: 'https://tiles.openfreemap.org/styles/liberty',
              initCenter:
                  _point ??
                  const maplibre.Geographic(lon: 37.6173, lat: 55.7558),
              initZoom: _point == null ? 10.6 : 15,
              minZoom: 1,
              maxZoom: 19,
            ),
            onEvent: (event) {
              if (event is maplibre.MapEventClick) {
                setState(() => _point = event.point);
              }
            },
            children: [
              maplibre.WidgetLayer(
                markers: [
                  if (_point != null)
                    maplibre.Marker(
                      point: _point!,
                      size: const Size.square(44),
                      child: Icon(
                        Icons.location_on,
                        size: 44,
                        color: context.colors.accent,
                        semanticLabel: context.l10n.clubLocationTitle,
                      ),
                    ),
                ],
              ),
              const maplibre.MapCompass(
                alignment: Alignment.topRight,
                padding: EdgeInsets.all(12),
              ),
              const maplibre.SourceAttribution(
                alignment: Alignment.bottomLeft,
                showMapLibre: false,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: PrimaryButton(
              label: context.l10n.confirmLocation,
              onPressed: _point == null
                  ? null
                  : () => Navigator.pop(context, _point),
            ),
          ),
        ),
      ],
    ),
  );
}

class _VenueEditor extends StatefulWidget {
  const _VenueEditor({
    required this.api,
    required this.clubId,
    required this.sports,
    this.venue,
  });

  final SportVenueApiClient api;
  final String clubId;
  final ApiJsonList sports;
  final ApiJsonObject? venue;

  @override
  State<_VenueEditor> createState() => _VenueEditorState();
}

class _VenueEditorState extends State<_VenueEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.venue?['name'] as String?,
  );
  late final _description = TextEditingController(
    text: widget.venue?['description'] as String?,
  );
  late final _price = TextEditingController(
    text: widget.venue?['base_price_per_hour']?.toString(),
  );
  late final _min = TextEditingController(
    text: widget.venue?['capacity_min']?.toString() ?? '1',
  );
  late final _max = TextEditingController(
    text: widget.venue?['capacity_max']?.toString(),
  );
  late final _sportIds = Set<String>.from(
    widget.venue?['sport_ids'] as List? ?? [],
  );
  bool _saving = false;
  bool _sportsMissing = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_name, _description, _price, _min, _max]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final valid = _formKey.currentState!.validate();
    setState(() => _sportsMissing = _sportIds.isEmpty);
    if (!valid || _sportIds.isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = <String, Object?>{
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        'sport_ids': _sportIds.toList(),
        'base_price_per_hour': int.parse(_price.text.trim()),
        'capacity_min': int.parse(_min.text.trim()),
        'capacity_max': int.parse(_max.text.trim()),
      };
      if (widget.venue == null) {
        await widget.api.createManagedVenue(widget.clubId, data: data);
      } else {
        await widget.api.updateManagedVenue(
          widget.venue!['id'] as String,
          data: data,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _apiError(context.l10n, error, context.l10n.venueSaveFailed);
      });
    }
  }

  @override
  Widget build(BuildContext context) => _EditorFrame(
    title: widget.venue == null
        ? context.l10n.newVenue
        : context.l10n.editVenue,
    saving: _saving,
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const ValueKey('managed-venue-name'),
            controller: _name,
            enabled: !_saving,
            maxLength: 160,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.venueNameLabel,
              hintText: context.l10n.venueNameHint,
              counterText: '',
            ),
            validator: (value) => _required(context.l10n, value),
          ),
          const SizedBox(height: 12),
          Text(context.l10n.venueSports, style: context.text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.sports.map((sport) {
              final id = sport['id'] as String;
              // The app's own chip, as on every other screen that picks
              // a sport.
              return SelectableChip(
                label: (sport['name'] as String).capitalized,
                selected: _sportIds.contains(id),
                onTap: _saving
                    ? null
                    : () => setState(() {
                        if (!_sportIds.remove(id)) {
                          _sportIds.add(id);
                        }
                        _sportsMissing = _sportIds.isEmpty;
                      }),
              );
            }).toList(),
          ),
          if (_sportsMissing)
            _InlineError(message: context.l10n.venueSportsMissing),
          const SizedBox(height: 20),
          TextFormField(
            key: const ValueKey('managed-venue-price'),
            controller: _price,
            enabled: !_saving,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.l10n.filterPrice,
              suffixText: '₽',
            ),
            validator: (value) =>
                _positiveInteger(context.l10n, value, max: 1000000),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _min,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.playersFrom,
                  ),
                  validator: (value) =>
                      _positiveInteger(context.l10n, value, max: 30),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const ValueKey('managed-venue-capacity'),
                  controller: _max,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.playersTo,
                  ),
                  validator: (value) {
                    final error = _positiveInteger(
                      context.l10n,
                      value,
                      max: 30,
                    );
                    if (error != null) return error;
                    if (int.parse(value!.trim()) <
                        (int.tryParse(_min.text.trim()) ?? 1)) {
                      return context.l10n.lessThanMin;
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            enabled: !_saving,
            maxLength: 5000,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.venueAboutLabel,
              hintText: context.l10n.venueAboutHint,
              counterText: '',
            ),
          ),
          if (_error != null) _InlineError(message: _error!),
          const SizedBox(height: 16),
          PrimaryButton(
            key: const ValueKey('save-managed-venue'),
            label: context.l10n.saveVenue,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    ),
  );
}

class _AvailabilityScreen extends StatefulWidget {
  const _AvailabilityScreen({required this.api, required this.venue});

  final SportVenueApiClient api;
  final ApiJsonObject venue;

  @override
  State<_AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<_AvailabilityScreen> {
  ApiJsonList _windows = [];
  bool _loading = true;
  String? _deletingId;
  String? _error;

  /// Monday of the week the timeline shows, as a Moscow date.
  late DateTime _weekStart = _mondayOf(_moscowNow());
  bool _copying = false;

  static DateTime _mondayOf(DateTime day) =>
      DateTime(day.year, day.month, day.day - (day.weekday - 1));

  List<ApiJsonObject> get _weekWindows {
    final end = DateTime(_weekStart.year, _weekStart.month, _weekStart.day + 7);
    return _windows.where((window) {
      final start = _moscowTime(window['starts_at']);
      final day = DateTime(start.year, start.month, start.day);
      return !day.isBefore(_weekStart) && day.isBefore(end);
    }).toList();
  }

  /// The week shown, published again a week later: a club whose weeks look
  /// alike sets up the next one in one tap. Hours already published there
  /// are left as they are.
  Future<void> _copyWeek() async {
    final windows = _weekWindows;
    if (_copying || windows.isEmpty) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _copying = true);
    var published = 0;
    var overlapping = 0;
    String? failure;
    for (final window in windows) {
      try {
        await widget.api.publishManagedAvailability(
          _venueId,
          startsAt: DateTime.parse(
            window['starts_at'] as String,
          ).add(const Duration(days: 7)),
          endsAt: DateTime.parse(
            window['ends_at'] as String,
          ).add(const Duration(days: 7)),
        );
        published++;
      } catch (error) {
        if (error is ApiException && error.statusCode == 409) {
          overlapping++;
          continue;
        }
        failure = _apiError(l10n, error, l10n.publishFailed);
        break;
      }
    }
    if (!mounted) return;
    setState(() {
      _copying = false;
      if (failure == null) {
        _weekStart = DateTime(
          _weekStart.year,
          _weekStart.month,
          _weekStart.day + 7,
        );
      }
    });
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failure != null
              ? '${l10n.publishedPartly(published, windows.length)} $failure'
              : published == 0
              ? l10n.weekAlreadyCopied
              : overlapping == 0
              ? l10n.publishedWindows(published)
              : '${l10n.publishedWindows(published)} ${l10n.skippedOverlapping(overlapping)}',
        ),
      ),
    );
    await _load();
  }

  void _moveWeek(int weeks) => setState(
    () => _weekStart = DateTime(
      _weekStart.year,
      _weekStart.month,
      _weekStart.day + 7 * weeks,
    ),
  );

  String get _venueId => widget.venue['id'] as String;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final windows = await widget.api.listManagedAvailability(_venueId);
      windows.sort(
        (a, b) =>
            (a['starts_at'] as String).compareTo(b['starts_at'] as String),
      );
      if (!mounted) return;
      setState(() {
        _windows = windows;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _apiError(
          context.l10n,
          error,
          context.l10n.scheduleLoadFailed,
        );
      });
    }
  }

  Future<void> _publish() async {
    final summary = await _showEditor<String>(
      context,
      _AvailabilityEditor(api: widget.api, venueId: _venueId),
    );
    if (!mounted || summary == null) return;
    if (summary.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(summary)));
    }
    await _load();
  }

  Future<void> _delete(ApiJsonObject window) async {
    if (_deletingId != null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.unpublishQuestion),
        content: Text(context.l10n.unpublishBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.keepPublished),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.unpublish),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final id = window['id'] as String;
    setState(() => _deletingId = id);
    try {
      await widget.api.deleteManagedAvailability(_venueId, id);
      if (!mounted) return;
      setState(() => _windows.removeWhere((item) => item['id'] == id));
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException && error.statusCode == 409
          ? context.l10n.unpublishBlocked
          : _apiError(context.l10n, error, context.l10n.unpublishFailed);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  @override
  Widget build(BuildContext context) => Center(
    // The cabinet may be wide on a computer; one venue's list of times
    // reads better at a phone's width.
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.venueScheduleTitle),
          actions: [
            IconButton(
              tooltip: context.l10n.refresh,
              onPressed: _loading || _deletingId != null ? null : _load,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: PrimaryButton(
              key: const ValueKey('publish-availability'),
              label: context.l10n.publishFreeTime,
              icon: Icons.add_rounded,
              onPressed: _loading || _deletingId != null ? null : _publish,
            ),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? _LoadError(message: _error!, retry: _load)
            : RefreshIndicator(
                onRefresh: _deletingId == null ? _load : () async {},
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Text(
                      widget.venue['name'] as String,
                      style: context.text.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.scheduleBody,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.moscowTime,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _WeekTimeline(
                      weekStart: _weekStart,
                      windows: _weekWindows,
                      canGoBack: !_weekStart.isBefore(
                        _mondayOf(_moscowNow()).add(const Duration(days: 1)),
                      ),
                      onMove: _copying ? null : _moveWeek,
                      copying: _copying,
                      onCopy:
                          _weekWindows.isEmpty ||
                              _copying ||
                              _deletingId != null
                          ? null
                          : _copyWeek,
                    ),
                    const SizedBox(height: 24),
                    if (_windows.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          context.l10n.allPublishedWindows,
                          style: context.text.titleSmall,
                        ),
                      ),
                    if (_windows.isEmpty)
                      AppCard(
                        child: Text(
                          context.l10n.scheduleEmpty,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.muted,
                          ),
                        ),
                      ),
                    for (final window in _windows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          key: ValueKey('availability-${window['id']}'),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _dateLabel(
                                        _moscowTime(window['starts_at']),
                                      ),
                                      style: context.text.titleSmall,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_timeLabel(_moscowTime(window['starts_at']))}–${_windowEndLabel(window)}',
                                      style: AppTheme.numeric(
                                        context.text.titleLarge,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_deletingId == window['id'])
                                const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox.square(
                                    dimension: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              else
                                IconButton(
                                  tooltip: context.l10n.unpublish,
                                  onPressed: _deletingId != null
                                      ? null
                                      : () => _delete(window),
                                  color: context.colors.muted,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    ),
  );
}

class _AvailabilityEditor extends StatefulWidget {
  const _AvailabilityEditor({required this.api, required this.venueId});

  final SportVenueApiClient api;
  final String venueId;

  @override
  State<_AvailabilityEditor> createState() => _AvailabilityEditorState();
}

class _AvailabilityEditorState extends State<_AvailabilityEditor> {
  late DateTime _date = _moscowNow().add(const Duration(days: 1));
  int _startMinutes = 9 * 60;
  int _endMinutes = 22 * 60;

  /// Weekdays to publish, 1 (Monday) to 7, within [_weeks] weeks from
  /// [_date]. By default only the chosen day's own weekday and one week:
  /// exactly that one day, as before.
  late final Set<int> _weekdays = {_date.weekday};
  int _weeks = 1;
  bool _saving = false;
  String? _error;

  /// Every day the form will publish, in order.
  List<DateTime> get _days => [
    for (var i = 0; i < _weeks * 7; i++)
      if (_weekdays.contains(_dayAfter(i).weekday)) _dayAfter(i),
  ];

  /// By the calendar, not by 24-hour steps: a device on a clock that
  /// changes for summer would otherwise slip a day back.
  DateTime _dayAfter(int days) =>
      DateTime(_date.year, _date.month, _date.day + days);

  /// Moscow has a fixed UTC+3 offset. Never use the device's timezone here.
  (DateTime, DateTime) _window(DateTime day) {
    final midnight = DateTime.utc(day.year, day.month, day.day);
    return (
      midnight.add(Duration(minutes: _startMinutes - 180)),
      midnight.add(Duration(minutes: _endMinutes - 180)),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    if (_endMinutes <= _startMinutes) {
      setState(() => _error = l10n.endBeforeStart);
      return;
    }
    if (_endMinutes - _startMinutes < 60) {
      setState(() => _error = l10n.windowTooShort);
      return;
    }
    if (_weekdays.isEmpty) {
      setState(() => _error = l10n.pickWeekdays);
      return;
    }
    final now = DateTime.now().toUtc();
    final windows = [
      for (final day in _days) _window(day),
    ].where((window) => window.$1.isAfter(now)).toList();
    if (windows.isEmpty) {
      setState(() => _error = l10n.pickFutureTime);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    var published = 0;
    var overlapping = 0;
    for (final (startsAt, endsAt) in windows) {
      try {
        await widget.api.publishManagedAvailability(
          widget.venueId,
          startsAt: startsAt,
          endsAt: endsAt,
        );
        published++;
      } catch (error) {
        if (!mounted) return;
        if (error is ApiException && error.statusCode == 409) {
          // One day already taken should not cost the rest of the week. A
          // retry after a failure lands here too, for the days that went
          // through the first time.
          overlapping++;
          continue;
        }
        setState(() {
          _saving = false;
          final reason = _apiError(l10n, error, l10n.publishFailed);
          _error = published == 0
              ? reason
              : '${l10n.publishedPartly(published, windows.length)} $reason';
        });
        return;
      }
    }
    if (!mounted) return;
    if (published == 0) {
      setState(() {
        _saving = false;
        _error = l10n.windowOverlaps;
      });
      return;
    }
    Navigator.pop(
      context,
      windows.length == 1
          ? ''
          : overlapping == 0
          ? l10n.publishedWindows(published)
          : '${l10n.publishedWindows(published)} ${l10n.skippedOverlapping(overlapping)}',
    );
  }

  Future<void> _pickDate() async {
    final now = _moscowNow();
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2, now.month, now.day),
    );
    if (!mounted || date == null) return;
    setState(() {
      // The weekday followed the date while it was the only one chosen.
      if (_weekdays.length == 1 && _weekdays.contains(_date.weekday)) {
        _weekdays
          ..clear()
          ..add(date.weekday);
      }
      _date = date;
    });
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;
    final l10n = context.l10n;
    return _EditorFrame(
      title: l10n.freeTimeTitle,
      saving: _saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.freeTimeBody,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 20),
          // The app's neutral button, not Material's thin outline.
          PrimaryButton(
            key: const ValueKey('availability-date'),
            // With other days chosen, the date is where the run starts.
            label: days.length == 1 && days.first == _date
                ? _dateLabel(_date)
                : l10n.startingFrom(
                    '${_date.day} ${AppFormatters.monthGenitive(_date)}',
                  ),
            icon: Icons.calendar_month_outlined,
            tone: ButtonTone.neutral,
            onPressed: _saving ? null : _pickDate,
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TimeDropdown(
                  key: const ValueKey('availability-start'),
                  label: l10n.windowStart,
                  value: _startMinutes,
                  allowMidnightEnd: false,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _startMinutes = value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimeDropdown(
                  key: const ValueKey('availability-end'),
                  label: l10n.windowEnd,
                  value: _endMinutes,
                  allowMidnightEnd: true,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _endMinutes = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.repeatOnWeekdays, style: context.text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var weekday = 1; weekday <= 7; weekday++)
                SelectableChip(
                  key: ValueKey('availability-weekday-$weekday'),
                  label: AppFormatters.weekdayShort(
                    DateTime(2024, 1, weekday),
                  ).capitalized,
                  selected: _weekdays.contains(weekday),
                  onTap: _saving
                      ? null
                      : () => setState(() {
                          if (!_weekdays.remove(weekday)) {
                            _weekdays.add(weekday);
                          }
                        }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: const ValueKey('availability-weeks'),
            initialValue: _weeks,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.repeatForWeeks),
            items: [
              for (final weeks in const [1, 2, 4, 8])
                DropdownMenuItem(
                  value: weeks,
                  child: Text(l10n.weeksCount(weeks)),
                ),
            ],
            onChanged: _saving
                ? null
                : (value) => setState(() => _weeks = value ?? 1),
          ),
          const SizedBox(height: 12),
          Text(
            days.isEmpty
                ? l10n.pickWeekdays
                : days.length == 1
                ? l10n.freeTimeNote
                : '${l10n.windowsToPublish(days.length, AppFormatters.dateShort(days.first), AppFormatters.dateShort(days.last))} ${l10n.freeTimeNote}',
            key: const ValueKey('availability-summary'),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.muted,
            ),
          ),
          if (_error != null) _InlineError(message: _error!),
          const SizedBox(height: 24),
          PrimaryButton(
            key: const ValueKey('save-availability'),
            label: days.length > 1
                ? l10n.publishWindows(days.length)
                : l10n.publish,
            isLoading: _saving,
            onPressed: days.isEmpty ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _TimeDropdown extends StatelessWidget {
  const _TimeDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.allowMidnightEnd,
    required this.onChanged,
  });

  final String label;
  final int value;
  final bool allowMidnightEnd;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    isExpanded: true,
    items: [
      for (
        var minute = allowMidnightEnd ? 30 : 0;
        minute <= (allowMidnightEnd ? 1440 : 1410);
        minute += 30
      )
        DropdownMenuItem(
          value: minute,
          child: Text(
            '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}',
          ),
        ),
    ],
    onChanged: onChanged == null ? null : (value) => onChanged!(value!),
  );
}

class _EditorFrame extends StatelessWidget {
  const _EditorFrame({
    required this.title,
    required this.child,
    required this.saving,
  });

  final String title;
  final Widget child;
  final bool saving;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: context.text.titleLarge)),
                IconButton(
                  tooltip: context.l10n.close,
                  onPressed: saving ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    ),
  );
}

class _CardHeading extends StatelessWidget {
  const _CardHeading({
    required this.title,
    required this.onEdit,
    required this.tooltip,
    required this.deleteKey,
    required this.deleteTooltip,
    required this.onDelete,
    this.deleting = false,
  });

  final String title;
  final VoidCallback? onEdit;
  final String tooltip;
  final Key deleteKey;
  final String deleteTooltip;
  final VoidCallback? onDelete;
  final bool deleting;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: context.text.titleLarge)),
      IconButton(
        tooltip: tooltip,
        onPressed: onEdit,
        color: context.colors.muted,
        icon: const Icon(Icons.edit_outlined),
      ),
      if (deleting)
        SizedBox.square(
          key: deleteKey,
          dimension: 48,
          child: Semantics(
            liveRegion: true,
            label: context.l10n.deleting,
            child: const Center(
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        )
      else
        IconButton(
          key: deleteKey,
          tooltip: deleteTooltip,
          onPressed: onDelete,
          // Grey like its neighbour: red on every card shouted. The
          // dialog that follows is where the danger is spelled out.
          color: context.colors.muted,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
    ],
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.retry});

  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: RetryNotice(message: message, onRetry: retry),
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: context.text.bodyMedium?.copyWith(color: context.colors.error),
      ),
    ),
  );
}

Future<T?> _showEditor<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      constraints: const BoxConstraints(maxWidth: 680),
      // The page ground, as the app's other sheets: fields are filled with
      // the card colour, and on a card-coloured sheet they disappeared.
      backgroundColor: context.colors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusSheet),
        ),
      ),
      builder: (_) => child,
    );

String? _required(L l10n, String? value, {int minLength = 2}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return l10n.fieldRequired;
  if (text.length < minLength) return l10n.fieldMinLength(minLength);
  return null;
}

String? _positiveInteger(L l10n, String? value, {required int max}) {
  final number = int.tryParse(value?.trim() ?? '');
  if (number == null || number < 1) return l10n.wholeNumberFromOne;
  if (number > max) return l10n.notMoreThan(max);
  return null;
}

String _apiError(L l10n, Object error, String fallback) {
  if (error is ApiException) {
    if (error.isUnauthorized) {
      return l10n.sessionEnded;
    }
    if (error.statusCode == 403) return l10n.noClubAccess;
    if (error.kind == ApiExceptionKind.network) {
      return '$fallback ${l10n.checkConnection}';
    }
    if (error.statusCode == 422) {
      return l10n.checkFields;
    }
  }
  return fallback;
}

DateTime _moscowNow() => DateTime.now().toUtc().add(const Duration(hours: 3));

DateTime _moscowTime(dynamic iso) =>
    DateTime.parse(iso as String).toUtc().add(const Duration(hours: 3));

/// «пятница, 14 ноября», as the rest of the app writes a day.
String _dateLabel(DateTime date) =>
    AppFormatters.dateFull(date, now: _moscowNow()).capitalized;

String _timeLabel(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

String _windowEndLabel(ApiJsonObject window) {
  final start = _moscowTime(window['starts_at']);
  final end = _moscowTime(window['ends_at']);
  if (start.year == end.year &&
      start.month == end.month &&
      start.day == end.day) {
    return _timeLabel(end);
  }
  return '${_timeLabel(end)} (${AppFormatters.dateShort(end)})';
}

/// The cabinet's figures, from what the app already knows: the venues, their
/// prices and the free time they have published. Bookings and money are not
/// sent to the cabinet yet, so this says what is on offer, not what sold,
/// and the last tile says as much.
class _ClubFigures extends StatelessWidget {
  const _ClubFigures({
    required this.venues,
    required this.windows,
    required this.wide,
  });

  final List<ApiJsonObject> venues;
  final Map<String, List<ApiJsonObject>> windows;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now().toUtc();
    final weekEnd = now.add(const Duration(days: 7));
    var minutes = 0;
    var potential = 0;
    DateTime? nearest;
    for (final venue in venues) {
      final price = venue['base_price_per_hour'] as int;
      for (final window in windows[venue['id']] ?? const <ApiJsonObject>[]) {
        final start = DateTime.parse(window['starts_at'] as String).toUtc();
        final end = DateTime.parse(window['ends_at'] as String).toUtc();
        final from = start.isBefore(now) ? now : start;
        final to = end.isAfter(weekEnd) ? weekEnd : end;
        if (to.isAfter(from)) {
          final length = to.difference(from).inMinutes;
          minutes += length;
          potential += (price * length / 60).round();
        }
        if (nearest == null || from.isBefore(nearest)) nearest = from;
      }
    }
    final withoutTime = venues
        .where((venue) => (windows[venue['id']] ?? const []).isEmpty)
        .length;
    final hours = minutes / 60;
    final tiles = [
      _FigureTile(
        key: const ValueKey('figure-hours'),
        label: l10n.figureFreeHours,
        value: hours == hours.roundToDouble()
            ? '${hours.round()}'
            : AppFormatters.decimal(hours),
        note: l10n.figureNextWeek,
      ),
      _FigureTile(
        key: const ValueKey('figure-potential'),
        label: l10n.figurePotential,
        value: AppFormatters.money(potential),
        note: l10n.figurePotentialNote,
      ),
      _FigureTile(
        key: const ValueKey('figure-nearest'),
        label: l10n.figureNearest,
        value: nearest == null
            ? '—'
            : _timeLabel(nearest.add(const Duration(hours: 3))),
        note: nearest == null
            ? l10n.figureNothingPublished
            : _dateLabel(nearest.add(const Duration(hours: 3))),
      ),
      _FigureTile(
        key: const ValueKey('figure-venues'),
        label: l10n.figureVenues,
        value: '${venues.length}',
        note: withoutTime == 0
            ? l10n.figureAllVenuesOpen
            : l10n.figureVenuesWithoutTime(withoutTime),
        warning: withoutTime > 0,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final perRow = wide ? 4 : 2;
            final tileWidth =
                (constraints.maxWidth - 12 * (perRow - 1)) / perRow;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final tile in tiles)
                  SizedBox(width: tileWidth, child: tile),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Text(
          l10n.figuresBookingsLater,
          key: const ValueKey('figures-bookings-later'),
          style: context.text.bodySmall?.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }
}

class _FigureTile extends StatelessWidget {
  const _FigureTile({
    super.key,
    required this.label,
    required this.value,
    required this.note,
    this.warning = false,
  });

  final String label;
  final String value;
  final String note;
  final bool warning;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.text.labelMedium?.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.numeric(context.text.titleLarge),
          ),
          const SizedBox(height: 4),
          Text(
            note,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: warning ? context.colors.warning : context.colors.muted,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The whole hours of a Moscow [day] that lie inside the published
/// [windows]: what a player is offered to book on the venue's page.
@visibleForTesting
List<TimeSlot> freeHoursOf(ApiJsonList windows, DateTime day) {
  final spans = [
    for (final window in windows)
      (
        DateTime.parse(window['starts_at'] as String).toUtc(),
        DateTime.parse(window['ends_at'] as String).toUtc(),
      ),
  ];
  return [
    for (var hour = 0; hour < 24; hour++)
      if (spans.any((span) {
        // Moscow is UTC+3 all year.
        final start = DateTime.utc(day.year, day.month, day.day, hour - 3);
        final end = start.add(const Duration(hours: 1));
        return !span.$1.isAfter(start) && !span.$2.isBefore(end);
      }))
        TimeSlot(hour: hour, isAvailable: true),
  ];
}

/// One week of published free time as seven bars from 06:00 to midnight,
/// a day to a row: where the gaps are shows at a glance, where a list of
/// dates did not.
class _WeekTimeline extends StatelessWidget {
  const _WeekTimeline({
    required this.weekStart,
    required this.windows,
    required this.canGoBack,
    required this.onMove,
    required this.onCopy,
    required this.copying,
  });

  final DateTime weekStart;
  final List<ApiJsonObject> windows;
  final bool canGoBack;
  final ValueChanged<int>? onMove;
  final VoidCallback? onCopy;
  final bool copying;

  static const _from = 6;
  static const _to = 24;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final last = weekStart.add(const Duration(days: 6));
    var minutes = 0;
    final rows = <Widget>[];
    for (var i = 0; i < 7; i++) {
      final day = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      final spans = <(double, double)>[];
      for (final window in windows) {
        final start = _moscowTime(window['starts_at']);
        final end = _moscowTime(window['ends_at']);
        if (start.year != day.year ||
            start.month != day.month ||
            start.day != day.day) {
          continue;
        }
        minutes += end.difference(start).inMinutes;
        final from = start.hour + start.minute / 60;
        final sameDay = end.day == start.day;
        final to = sameDay ? end.hour + end.minute / 60 : 24.0;
        final a = ((from.clamp(_from, _to) - _from) / (_to - _from));
        final b = ((to.clamp(_from, _to) - _from) / (_to - _from));
        if (b > a) spans.add((a, b));
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: Text(
                  '${AppFormatters.weekdayShort(day).capitalized} ${day.day}',
                  style: AppTheme.numeric(context.text.bodySmall),
                ),
              ),
              Expanded(
                child: SizedBox(
                  key: ValueKey(
                    'week-day-${day.toIso8601String().substring(0, 10)}',
                  ),
                  height: 18,
                  child: LayoutBuilder(
                    builder: (context, constraints) => Stack(
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.muted.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSmall,
                              ),
                            ),
                          ),
                        ),
                        for (final (a, b) in spans)
                          Positioned(
                            left: constraints.maxWidth * a,
                            width: constraints.maxWidth * (b - a),
                            top: 0,
                            bottom: 0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.accent,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusSmall,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final hours = minutes / 60;
    return AppCard(
      key: const ValueKey('week-timeline'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('week-previous'),
                tooltip: l10n.previousWeek,
                onPressed: canGoBack && onMove != null
                    ? () => onMove!(-1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${weekStart.day} ${AppFormatters.monthGenitive(weekStart)} – ${last.day} ${AppFormatters.monthGenitive(last)}',
                      key: const ValueKey('week-title'),
                      textAlign: TextAlign.center,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      l10n.weekFreeHours(
                        hours == hours.roundToDouble()
                            ? '${hours.round()}'
                            : AppFormatters.decimal(hours),
                      ),
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('week-next'),
                tooltip: l10n.nextWeek,
                onPressed: onMove == null ? null : () => onMove!(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...rows,
          Padding(
            padding: const EdgeInsets.only(left: 56, top: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final hour in const ['06', '12', '18', '24'])
                  Text(
                    hour,
                    style: context.text.labelSmall?.copyWith(
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            key: const ValueKey('copy-week'),
            label: l10n.copyWeekToNext,
            icon: Icons.content_copy_rounded,
            tone: ButtonTone.neutral,
            isLoading: copying,
            onPressed: onCopy,
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.label,
    required this.done,
    this.action,
  });

  final int number;
  final String label;
  final bool done;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      checked: done,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? colors.accent : Colors.transparent,
                border: Border.all(
                  color: done ? colors.accent : colors.muted,
                  width: 1.5,
                ),
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 18, color: colors.onAccent)
                  : Text('$number', style: context.text.labelMedium),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: context.text.bodyMedium?.copyWith(
                  color: done ? colors.muted : null,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
