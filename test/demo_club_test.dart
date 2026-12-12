import 'package:flutter_test/flutter_test.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';

void main() {
  test('demo build opens a sample club with any login', () async {
    final controller = AppController.demo();
    addTearDown(controller.dispose);
    await controller.loginClub('кто угодно', '1');
    expect(controller.isSignedIn, isTrue);
    expect(controller.isClubAccount, isTrue);
    expect(controller.needsClubName, isFalse);
    final api = controller.clubApi!;
    final clubs = await api.listManagedClubs();
    expect(clubs.single['name'], 'Спортклуб «Арена»');
    final venues = await api.listManagedVenues();
    expect(venues, hasLength(3));
    final windows = await api.listManagedAvailability(
      venues.first['id'] as String,
    );
    expect(windows, isNotEmpty);

    // Publishing over an hour already open is refused, as the server does.
    final first = windows.first;
    await expectLater(
      api.publishManagedAvailability(
        venues.first['id'] as String,
        startsAt: DateTime.parse(first['starts_at'] as String),
        endsAt: DateTime.parse(first['ends_at'] as String),
      ),
      throwsA(anything),
    );

    controller.logout();
    expect(controller.isClubAccount, isFalse);
  });

  test('outside the demo a club login still needs a server', () async {
    final controller = AppController();
    addTearDown(controller.dispose);
    await expectLater(controller.loginClub('a', 'b'), throwsStateError);
  });
}
