// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class LRu extends L {
  LRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'SportVenue';

  @override
  String get addPublicVenue => 'Добавить площадку';

  @override
  String get signInAsDeveloper => 'Войти как разработчик';

  @override
  String get introduceYourself => 'Давайте познакомимся';

  @override
  String get firstLoginNameHint =>
      'Заполните ФИО перед первым входом. Эти данные сохранятся в вашем профиле.';

  @override
  String get navHome => 'Главная';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navGames => 'Игры';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navCreate => 'Создать игру или бронь';

  @override
  String get createSheetTitle => 'Создать';

  @override
  String get createGameAction => 'Создать игру';

  @override
  String get createGameActionSubtitle => 'Соберите участников и оплатите долю';

  @override
  String get bookVenueAction => 'Забронировать площадку';

  @override
  String get bookVenueActionSubtitle => 'Выберите клуб и время';

  @override
  String get noVenuesAvailable => 'Доступных площадок пока нет';

  @override
  String get summaryDate => 'Дата';

  @override
  String get summaryTime => 'Время';

  @override
  String get summaryVenue => 'Площадка';

  @override
  String get summaryPlayers => 'Игроки';

  @override
  String get summaryShares => 'Доли';

  @override
  String sharesTimesPrice(int count, String price) {
    return '$count по $price';
  }

  @override
  String get summaryTotal => 'Итого';

  @override
  String get summaryYourShare => 'Ваша доля';

  @override
  String get back => 'Назад';

  @override
  String get cancel => 'Отмена';

  @override
  String venueAddressDistance(String address, String km) {
    return '$address · $km км';
  }

  @override
  String get openMap => 'Открыть карту';

  @override
  String get gameNotFound => 'Игра не найдена';

  @override
  String get venueNotFound => 'Клуб не найден';

  @override
  String get bookingNotFound => 'Бронь не найдена';

  @override
  String get notFoundHint => 'Возможно, ссылка устарела или запись удалили.';

  @override
  String get toHome => 'На главную';

  @override
  String get shareGame => 'Поделиться игрой';

  @override
  String get shareVenue => 'Поделиться клубом';

  @override
  String get closeVenuePreview => 'Закрыть описание клуба';

  @override
  String get venueDetails => 'Подробнее о клубе';

  @override
  String get venueSports => 'Виды спорта';

  @override
  String get venueAmenities => 'Что есть';

  @override
  String get venueCapacity => 'Сколько играет';

  @override
  String capacityRange(int min, int max) {
    return 'от $min до $max';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отзывов',
      few: '$count отзыва',
      one: '$count отзыв',
    );
    return '$_temp0';
  }

  @override
  String ratingOnly(String rating) {
    return 'Рейтинг $rating';
  }

  @override
  String get loading => 'считаем…';

  @override
  String get freeLabel => 'Свободно';

  @override
  String get freeHoursUnknown => 'нет данных';

  @override
  String get freeHoursFailed => 'Не удалось узнать свободные часы';

  @override
  String get durationShorter => 'Короче';

  @override
  String get durationLonger => 'Дольше';

  @override
  String hoursAndHalf(int hours) {
    return '$hours,5 часа';
  }

  @override
  String minutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String get filtersTitle => 'Фильтры';

  @override
  String get filterPrice => 'Цена за час';

  @override
  String get filterAnyPrice => 'любая';

  @override
  String get filterDistance => 'Расстояние';

  @override
  String get filterAnyDistance => 'любое';

  @override
  String get filterAmenities => 'Что должно быть';

  @override
  String upTo(String value) {
    return 'до $value';
  }

  @override
  String distanceKm(String km) {
    return '$km км';
  }

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count клубов',
      few: '$count клуба',
      one: '$count клуб',
    );
    return 'Показать $_temp0';
  }

  @override
  String get filterNoMatches => 'Ничего не подходит';

  @override
  String get filtersOpen => 'Фильтры';

  @override
  String hoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String get invitePlayers => 'Позвать игроков по ссылке';

  @override
  String get remindToPay => 'Напомнить об оплате';

  @override
  String payReminderText(String amount, String venue, String when) {
    return 'Напоминание: оплатите свою долю $amount — $venue, $when.';
  }

  @override
  String payReminderWithoutAmount(String venue, String when) {
    return 'Напоминание: оплатите свою долю за $venue, $when.';
  }

  @override
  String payReminderDeadline(String deadline) {
    return 'Срок — $deadline, иначе бронь снимется.';
  }

  @override
  String get payReminderCopied =>
      'Напоминание скопировано — отправьте его в чат игроков';

  @override
  String get linkCopied => 'Ссылка скопирована';

  @override
  String get perHourSuffix => '/час';

  @override
  String pricePerHour(String price) {
    return '$price/час';
  }

  @override
  String bookingRowSubtitle(String time, String status) {
    return '$time · $status';
  }

  @override
  String get skipSports => 'Пропустить — показывать все виды';

  @override
  String get sportQuestion => 'Какой спорт?';

  @override
  String get sportHint => 'Можно выбрать несколько';

  @override
  String get sportsUnavailable => 'Виды спорта пока недоступны';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String continueWithSports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count видов',
      few: '$count вида',
      one: '$count вид',
    );
    return 'Продолжить · $_temp0';
  }

  @override
  String get sportsSaveFailed => 'Не удалось сохранить выбор';

  @override
  String greeting(String name) {
    return 'Привет, $name';
  }

  @override
  String get city => 'Москва';

  @override
  String get notifications => 'Уведомления';

  @override
  String get profileOpen => 'Открыть профиль';

  @override
  String get noNotifications => 'Уведомлений пока нет';

  @override
  String get todayShort => 'сегодня';

  @override
  String get noNotificationsHint =>
      'Здесь появится, когда вас возьмут в игру, подтвердят оплату или игру отменят.';

  @override
  String get notificationNew => 'Новое';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Уведомления: $count новых',
      many: 'Уведомления: $count новых',
      few: 'Уведомления: $count новых',
      one: 'Уведомления: $count новое',
    );
    return '$_temp0';
  }

  @override
  String get searchPlaceholder => 'Найти площадку или игру';

  @override
  String get upcomingBooking => 'Предстоящая бронь';

  @override
  String get seeAll => 'Все';

  @override
  String get recommendedVenues => 'Рекомендованные площадки';

  @override
  String get openGames => 'Открытые игры';

  @override
  String get noUpcomingBookings => 'У вас пока нет предстоящих броней';

  @override
  String get profile => 'Профиль';

  @override
  String get personalData => 'Личные данные';

  @override
  String get fillFullName => 'Заполнить ФИО';

  @override
  String get editFullName => 'Изменить ФИО';

  @override
  String get profileNameHint => 'Укажите фамилию, имя и отчество';

  @override
  String get lastNameLabel => 'Фамилия';

  @override
  String get firstNameLabel => 'Имя';

  @override
  String get middleNameLabel => 'Отчество';

  @override
  String get middleNameOptional => 'Необязательно';

  @override
  String get lastNameRequired => 'Введите фамилию';

  @override
  String get firstNameRequired => 'Введите имя';

  @override
  String get nameTooLong => 'Не больше 80 символов';

  @override
  String get saveProfile => 'Сохранить';

  @override
  String get savingProfile => 'Сохраняем…';

  @override
  String get profileNameSaved => 'ФИО сохранено';

  @override
  String get accountSportVenue => 'Аккаунт SportVenue';

  @override
  String get demoAccountSportVenue => 'Демо-аккаунт SportVenue';

  @override
  String get userSportVenue => 'Пользователь SportVenue';

  @override
  String get noPhone => 'Номер не указан';

  @override
  String get sportPreferences => 'Спортивные предпочтения';

  @override
  String get change => 'Изменить';

  @override
  String get history => 'История';

  @override
  String get logout => 'Выйти из аккаунта';

  @override
  String get logoutQuestion => 'Выйти из аккаунта?';

  @override
  String get logoutMessage =>
      'Аккаунт, брони и игры сохранятся. Вернуться можно по логину и паролю, телефону или почте.';

  @override
  String get logoutConfirm => 'Выйти';

  @override
  String get logoutCancel => 'Остаться';

  @override
  String statBookings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Брони',
      many: 'Броней',
      few: 'Брони',
      one: 'Бронь',
    );
    return '$_temp0';
  }

  @override
  String statMyGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Моих игр',
      many: 'Моих игр',
      few: 'Мои игры',
      one: 'Моя игра',
    );
    return '$_temp0';
  }

  @override
  String statSports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видов спорта',
      many: 'Видов спорта',
      few: 'Вида спорта',
      one: 'Вид спорта',
    );
    return '$_temp0';
  }

  @override
  String get historyEmpty => 'Здесь появятся ваши брони и игры';

  @override
  String get historyEmptyTitle => 'Пока пусто';

  @override
  String get noBookingsTitle => 'Броней пока нет';

  @override
  String get noGamesTitle => 'Игр пока нет';

  @override
  String get findGame => 'Найти игру';

  @override
  String get findVenue => 'Найти площадку';

  @override
  String get bookingsSection => 'Брони';

  @override
  String get gamesSection => 'Игры';

  @override
  String historySummary(int bookings, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      bookings,
      locale: localeName,
      other: '$bookings броней',
      few: '$bookings брони',
      one: '$bookings бронь',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games игр',
      few: '$games игры',
      one: '$games игра',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get venuePickerTitle => 'Площадка';

  @override
  String get venuePickerSearchHint => 'Название или адрес';

  @override
  String get clear => 'Очистить';

  @override
  String get nothingFound => 'Ничего не нашлось';

  @override
  String nothingFoundFor(String query) {
    return 'По запросу «$query» нет ни клуба, ни адреса.';
  }

  @override
  String get reset => 'Сбросить';

  @override
  String get search => 'Поиск';

  @override
  String get searchSubtitle => 'Клубы на карте · Москва';

  @override
  String get centreOnMoscow => 'Центр Москвы';

  @override
  String get allFilter => 'Все';

  @override
  String get mapLoading => 'Карта загружается';

  @override
  String get searchFieldHint => 'Клуб, площадка или район';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get noVenuesForSport => 'Площадок этого вида нет';

  @override
  String get noVenuesForSportHint =>
      'В Москве пока нет клубов для этого вида спорта.';

  @override
  String get noClubsYet => 'Клубов пока нет';

  @override
  String get noClubsYetHint =>
      'Мы подключаем клубы Москвы. Скоро здесь появится, где поиграть.';

  @override
  String noVenuesForQueryHint(String query) {
    return 'По запросу «$query» ничего не нашлось. Проверьте написание или сбросьте фильтры.';
  }

  @override
  String get resetSearch => 'Сбросить поиск';

  @override
  String get skipSplash => 'Пропустить заставку';

  @override
  String get signInTitle => 'Вход';

  @override
  String get signInWithEmail => 'Войти по почте';

  @override
  String get addToCalendar => 'В календарь';

  @override
  String get openRoute => 'Маршрут';

  @override
  String calendarBookingTitle(String venue) {
    return 'Игра · $venue';
  }

  @override
  String calendarGameTitle(String sport, String venue) {
    return '$sport · $venue';
  }

  @override
  String get linkOpenFailed => 'Не получилось открыть. Попробуйте ещё раз.';

  @override
  String get callHint => 'Подтвердим номер звонком — вводить код не нужно.';

  @override
  String get requestPendingHint =>
      'Организатор ответит здесь и в уведомлениях. Платить не нужно, пока заявку не одобрят.';

  @override
  String get emailSignInTitle => 'Вход по коду из письма';

  @override
  String get emailSignInHint =>
      'Введите почту, указанную при регистрации. Мы отправим шестизначный код для входа.';

  @override
  String get emailLabel => 'Электронная почта';

  @override
  String get sendEmailCode => 'Получить код';

  @override
  String get emailCodeTitle => 'Введите код из письма';

  @override
  String get emailCodeLabel => 'Код из 6 цифр';

  @override
  String emailCodeSent(String email) {
    return 'Отправили код на $email';
  }

  @override
  String emailCodeExpiresIn(String time) {
    return 'Код действителен ещё $time';
  }

  @override
  String get verifyEmailCode => 'Войти';

  @override
  String get emailCheckSpam => 'Если письма нет, проверьте папку «Спам».';

  @override
  String get resendEmailCode => 'Отправить код повторно';

  @override
  String resendEmailCodeIn(int seconds) {
    return 'Повторная отправка через $seconds сек.';
  }

  @override
  String get changeEmail => 'Изменить почту';

  @override
  String get errorBadEmail => 'Проверьте адрес электронной почты';

  @override
  String get errorInvalidEmailCode =>
      'Неверный код. Проверьте 6 цифр в последнем письме.';

  @override
  String get errorEmailChallengeExpired =>
      'Код больше не действует. Запросите новый код.';

  @override
  String get errorEmailAttemptsExceeded =>
      'Слишком много неверных попыток. Запросите новый код.';

  @override
  String get errorEmailUnavailable =>
      'Не удалось отправить письмо. Попробуйте позже.';

  @override
  String get errorEmailTooManyRequests =>
      'Слишком частая отправка кодов. Попробуйте позже.';

  @override
  String get consent =>
      'Согласен с обработкой персональных данных и условиями сервиса';

  @override
  String get registrationDataConsent =>
      'Согласен на обработку персональных данных';

  @override
  String get registrationTermsConsent => 'Принимаю условия оферты';

  @override
  String get registrationTermsLink => 'Открыть оферту';

  @override
  String get registrationConsentLink => 'Открыть согласие';

  @override
  String get registrationConsentsRequired =>
      'Примите оферту и согласитесь на обработку персональных данных.';

  @override
  String get registrationDocumentUnavailable => 'Не удалось открыть документ.';

  @override
  String get showPublicProfile => 'Показывать имя другим игрокам';

  @override
  String get showPublicProfileHint =>
      'Имя будет видно в списках участников игр и броней.';

  @override
  String get consentRequired => 'Отметьте согласие, чтобы продолжить';

  @override
  String get sportKind => 'Вид спорта';

  @override
  String get venueStep => 'Площадка';

  @override
  String get noVenuesForChosenSport =>
      'Для выбранного спорта площадок пока нет';

  @override
  String get chooseVenue => 'Выберите площадку';

  @override
  String venuesToChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count площадки рядом',
      many: '$count площадок рядом',
      few: '$count площадки рядом',
      one: '$count площадка рядом',
    );
    return '$_temp0';
  }

  @override
  String moreVenues(int count) {
    return 'ещё $count';
  }

  @override
  String get dateStep => 'Дата';

  @override
  String get startStep => 'Начало';

  @override
  String get pickVenueFirst => 'Сначала выберите площадку';

  @override
  String get durationStep => 'Продолжительность';

  @override
  String get placesStep => 'Сколько игроков';

  @override
  String get removePlace => 'Убрать место';

  @override
  String get addPlace => 'Добавить место';

  @override
  String get whoCanJoin => 'Кто может вступить';

  @override
  String get approveManually => 'Одобрять вручную';

  @override
  String get approveManuallyHint => 'Вы будете подтверждать каждого игрока';

  @override
  String get participantFilter => 'Кто может играть';

  @override
  String get participantFilterHint =>
      'Игру увидят все, а вступить смогут только выбранные. Это для женских или мужских составов — в остальных случаях оставьте «Любой».';

  @override
  String get genderOnlyMen => 'только мужчины';

  @override
  String get genderOnlyWomen => 'только женщины';

  @override
  String get genderAny => 'Любой';

  @override
  String get genderMen => 'Мужчины';

  @override
  String get genderWomen => 'Женщины';

  @override
  String get pricePerPerson => 'Стоимость с человека';

  @override
  String get emptyValue => '—';

  @override
  String get createGame => 'Создать игру';

  @override
  String get pickSportAndVenue => 'Выберите вид спорта и площадку';

  @override
  String get gameCreated => 'Игра создана';

  @override
  String get booking => 'Бронирование';

  @override
  String get newGame => 'Новая игра';

  @override
  String get modeOwn => 'Для своих';

  @override
  String get modeOwnHint => 'бронь и доли';

  @override
  String get modeGame => 'Нужны игроки';

  @override
  String get modeGameHint => 'открытая игра';

  @override
  String createGameShare(String price) {
    return 'Создать игру · доля $price';
  }

  @override
  String get timeStep => 'Время';

  @override
  String get playersStep => 'Игроки';

  @override
  String paySharePrice(String price) {
    return 'Оплатить свою долю · $price';
  }

  @override
  String payFullPrice(String price) {
    return 'Забронировать целиком · $price';
  }

  @override
  String get confirmation => 'Подтверждение';

  @override
  String get payConsent =>
      'Нажимая «Перейти к оплате», вы соглашаетесь с условиями сервиса и политикой конфиденциальности';

  @override
  String goToPayment(String price) {
    return 'Перейти к оплате · $price';
  }

  @override
  String get goBack => 'Вернуться назад';

  @override
  String get bookingCreated => 'Бронь создана';

  @override
  String bookingCreatedShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count долей',
      few: '$count доли',
      one: '$count долю',
    );
    return 'Позовите игроков: им осталось оплатить $_temp0. Если за 2 часа до начала оплачены не все доли, бронь отменится, а деньги вернутся.';
  }

  @override
  String get bookingCreatedFull =>
      'Площадка ваша целиком — искать игроков не нужно.';

  @override
  String get openBooking => 'Открыть бронь';

  @override
  String get bookingSuccessDone => 'Готово';

  @override
  String successHeld(String when) {
    return 'Время за вами до $when';
  }

  @override
  String get successFullBody =>
      'Оплатите бронь до этого срока, и площадка ваша. Не успеете — бронь отменится.';

  @override
  String get bookingDetails => 'Бронь';

  @override
  String get statusLabel => 'Статус';

  @override
  String get onlyOrganizerCancels => 'Отменить бронь может только организатор';

  @override
  String get cancelBooking => 'Отменить бронь';

  @override
  String get cancelBookingQuestion => 'Отменить бронь?';

  @override
  String cancelBookingMessage(String venue, String date, String time) {
    return '$venue, $date, $time. Место освободится для других, вернуть его не получится. Деньги вернутся в течение 1 рабочего дня.';
  }

  @override
  String get keepBooking => 'Оставить';

  @override
  String get bookingCancelled => 'Бронь отменена';

  @override
  String get howPaymentWorks => 'Как это работает';

  @override
  String payShareTitle(String price) {
    return 'Своя доля · $price';
  }

  @override
  String payShareExplainer(int others, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '$others долей',
      few: '$others доли',
      one: '$others долю',
    );
    return 'Вы платите свою долю, остальные $_temp0 оплачивают другие игроки — всего $total. Если за 2 часа до начала доли не собраны, бронь отменяется, а деньги возвращаются в течение 1 рабочего дня.';
  }

  @override
  String payFullTitle(String price) {
    return 'Целиком · $price';
  }

  @override
  String get payFullExplainer =>
      'Площадка ваша сразу, искать игроков не нужно.';

  @override
  String get cancellationTerms => 'Условия отмены';

  @override
  String freeCancellationHours(int hours) {
    return 'Бесплатная отмена — не позднее чем за $hours ч до начала';
  }

  @override
  String freeCancellationUntil(String time) {
    return 'Бесплатная отмена до $time (мск)';
  }

  @override
  String get lateOrganizerCancellation =>
      'Другим игрокам вернём всю сумму. Из вашей доли вычтем расходы клуба, если он сообщит их в срок.';

  @override
  String get refusePaidShare => 'Отказаться от места';

  @override
  String get refusePaidShareQuestion => 'Отказаться от оплаченного места?';

  @override
  String get refusePaidShareFree =>
      'Место освободится. Вам вернут полную стоимость доли.';

  @override
  String get refusePaidShareLate =>
      'Место освободится. Из возврата могут вычесть расходы клуба по вашей доле.';

  @override
  String get cancellationTermAuto =>
      'Если за 2 часа до начала оплачены не все доли, бронь отменяется автоматически';

  @override
  String get cancellationTermRefund =>
      'Если бронь отменена, деньги возвращаются в течение 1 рабочего дня';

  @override
  String get removePlayer => 'Убрать игрока';

  @override
  String get addPlayer => 'Добавить игрока';

  @override
  String playersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count игроков',
      few: '$count игрока',
      one: '$count игрок',
    );
    return '$_temp0';
  }

  @override
  String get unknownSport => 'Спорт';

  @override
  String get games => 'Игры';

  @override
  String get gamesSubtitle => 'открытые игры, куда можно вписаться';

  @override
  String get youAreIn => 'Вы в игре';

  @override
  String get nothingMatchesFilters => 'Под фильтры ничего не подошло';

  @override
  String get nothingMatchesFiltersHint =>
      'Игры есть, но не в этом виде спорта или не в это время.';

  @override
  String get showAllGames => 'Показать все игры';

  @override
  String get noOpenGames => 'Открытых игр пока нет';

  @override
  String get noOpenGamesHint =>
      'Создайте свою — участники смогут вступить и оплатить долю.';

  @override
  String gameWhen(String date, String time) {
    return '$date · $time';
  }

  @override
  String freePlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мест',
      few: '$count места',
      one: '$count место',
    );
    return '$_temp0 свободно';
  }

  @override
  String get join => 'Вступить';

  @override
  String get joined => 'Вы присоединились к игре';

  @override
  String get alreadyJoined => 'Вы уже в этой игре';

  @override
  String get price => 'Стоимость';

  @override
  String get organizer => 'Организатор';

  @override
  String get players => 'Игроки';

  @override
  String get leaveGame => 'Выйти из игры';

  @override
  String get sendRequest => 'Подать заявку';

  @override
  String get requestSent => 'Заявка отправлена, ждём ответа организатора';

  @override
  String get game => 'Игра';

  @override
  String get joinGame => 'Присоединиться к игре';

  @override
  String get leaveGameQuestion => 'Выйти из игры?';

  @override
  String leaveGameMessage(String venue, String date, String time) {
    return '$venue, $date · $time. Место вернётся в игру, и его сможет занять кто-то другой.';
  }

  @override
  String get leaveConfirm => 'Выйти';

  @override
  String get stay => 'Остаться';

  @override
  String get leftGame => 'Вы вышли из игры';

  @override
  String get wasNotInGame => 'Вас не было в этой игре';

  @override
  String get evening => 'Вечер';

  @override
  String get anyTime => 'В любое время';

  @override
  String rating(String value) {
    return 'Рейтинг $value';
  }

  @override
  String get freeSlot => 'Свободно';

  @override
  String get openGame => 'Открытая игра';

  @override
  String get approvalGame => 'Игра по одобрению';

  @override
  String get closedGame => 'Закрытая игра';

  @override
  String get retry => 'Повторить';

  @override
  String get noFreeSlots => 'На эту дату свободных слотов нет';

  @override
  String get errorNetwork =>
      'Нет связи с сервером. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get errorInvalidResponse =>
      'Что-то пошло не так на нашей стороне. Попробуйте ещё раз чуть позже.';

  @override
  String get errorSessionExpired => 'Вход устарел — войдите снова.';

  @override
  String get errorSessionStorage =>
      'Не удалось сохранить вход на устройстве. Попробуйте ещё раз.';

  @override
  String get errorSlotTaken => 'Это время уже заняли. Выберите другое.';

  @override
  String get errorGameFull => 'В игре больше нет свободных мест.';

  @override
  String get errorCancelNotOrganizer =>
      'Отменить бронь может только организатор.';

  @override
  String get errorBadPhone => 'Проверьте номер телефона.';

  @override
  String get errorChallengeExpired =>
      'Время проверки истекло — получите новый номер для звонка';

  @override
  String get errorTooManyAttempts => 'Подождите минуту перед новой попыткой';

  @override
  String get errorTimeout => 'Сервер долго не отвечает. Попробуйте ещё раз.';

  @override
  String get errorUnknown => 'Не получилось. Попробуйте ещё раз.';

  @override
  String get bookingStatusCollecting => 'ожидает участников';

  @override
  String get bookingStatusConfirmed => 'подтверждена';

  @override
  String get bookingStatusCancelled => 'отменена';

  @override
  String get bookingStatusExpired => 'истекла';

  @override
  String bookingStatusCollectingPaid(int paid, int total) {
    return 'оплатили $paid из $total';
  }

  @override
  String get sharesTitle => 'Оплата долей';

  @override
  String get sharePaid => 'Оплачено';

  @override
  String get paymentScreenTitle => 'Оплата доли';

  @override
  String get payYourShare => 'Ваша доля';

  @override
  String payRecipient(String name, String bank) {
    return 'Получатель: $name, $bank';
  }

  @override
  String get payTestBanner =>
      'Тестовая оплата: счёт ещё не открыт, деньги не отправляйте.';

  @override
  String get payCodeLabel => 'Код доли';

  @override
  String get payCodeHint =>
      'Вставьте код в комментарий к переводу: по нему мы найдём вашу оплату.';

  @override
  String get payCopyCode => 'Скопировать';

  @override
  String get payCodeCopied => 'Код скопирован';

  @override
  String get payViaBank => 'Оплатить через банк';

  @override
  String get payBankFailed =>
      'Не получилось открыть банк. Отсканируйте QR с другого телефона.';

  @override
  String get payQrHint =>
      'Отсканируйте камерой телефона или в приложении банка';

  @override
  String get payQrShow => 'Показать QR для другого устройства';

  @override
  String get payQrHide => 'Скрыть QR';

  @override
  String get payIPaid => 'Я оплатил';

  @override
  String payDeadline(String when) {
    return 'Все доли нужно оплатить до $when';
  }

  @override
  String get payPendingTitle => 'Проверяем оплату';

  @override
  String get payPendingBody =>
      'Сверяем перевод с выпиской банка — обычно в течение нескольких часов, днём быстрее. Когда проверим, придёт уведомление; если не найдём перевод, скажем здесь же.';

  @override
  String get payPaidTitle => 'Оплата получена';

  @override
  String get payPaidBody =>
      'Ваша доля оплачена. Бронь подтвердится, когда оплатят все.';

  @override
  String get payNotFoundTitle => 'Не нашли перевод';

  @override
  String get payNotFoundBody =>
      'Проверьте сумму и код в комментарии и нажмите «Я оплатил» ещё раз.';

  @override
  String payAdminNote(String note) {
    return 'Комментарий: $note';
  }

  @override
  String get payRefundDue =>
      'Бронь отменена. Деньги вернутся в течение 1 рабочего дня.';

  @override
  String get payRefunded => 'Деньги за эту долю вернули.';

  @override
  String get payNothing => 'У вас нет доли в этой брони.';

  @override
  String payMyShare(String price) {
    return 'Оплатить свою долю · $price';
  }

  @override
  String payMyPlace(String price) {
    return 'Оплатить своё место · $price';
  }

  @override
  String get payToBooking => 'Открыть бронь';

  @override
  String get bookingStatusAwaiting => 'проверяем оплату';

  @override
  String get shareOpenSeat => 'Свободное место';

  @override
  String get seatOccupied => 'Место занято';

  @override
  String get shareStatusOpen => 'Свободно';

  @override
  String get shareStatusPending => 'Проверяем оплату';

  @override
  String get shareStatusNotFound => 'Не нашли оплату';

  @override
  String get shareStatusRefundDue => 'Вернём деньги';

  @override
  String get shareStatusRefunded => 'Деньги вернули';

  @override
  String get errorSharePaid =>
      'Место уже оплачено. Выйти можно, только если организатор отменит бронь — тогда деньги вернутся.';

  @override
  String get errorDeadlinePassed => 'Срок оплаты уже прошёл.';

  @override
  String get shareUnpaid => 'Ждём оплату';

  @override
  String sharesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'осталось $count долей',
      few: 'осталось $count доли',
      one: 'осталась $count доля',
    );
    return '$_temp0';
  }

  @override
  String get sharesAllPaid => 'все доли оплачены';

  @override
  String get player => 'Игрок';

  @override
  String get playerOrganizer => 'Организатор';

  @override
  String get playerGames => 'Игры этого участника';

  @override
  String get playerNoGames => 'Других игр этого участника здесь нет';

  @override
  String get playerPending => 'ждёт одобрения';

  @override
  String get sportsSection => 'Виды спорта';

  @override
  String get whenToPlay => 'Когда играете';

  @override
  String gamesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count игр',
      few: '$count игры',
      one: '$count игра',
    );
    return '$_temp0';
  }

  @override
  String freeOnDate(String date) {
    return 'Свободно $date';
  }

  @override
  String slotsFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слотов',
      few: '$count слота',
      one: '$count слот',
    );
    return '$_temp0';
  }

  @override
  String get gameFull => 'мест нет';

  @override
  String startsInHours(int hours, int minutes) {
    return 'через $hours ч $minutes мин';
  }

  @override
  String startsInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минут',
      few: '$count минуты',
      one: '$count минуту',
    );
    return 'через $_temp0';
  }

  @override
  String startsTomorrow(String time) {
    return 'завтра в $time';
  }

  @override
  String get gameRunning => 'идёт сейчас';

  @override
  String walkMinutes(int count) {
    return '$count мин пешком';
  }

  @override
  String ratingWithReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отзывов',
      few: '$count отзыва',
      one: '$count отзыв',
    );
    return '$rating · $_temp0';
  }

  @override
  String freeHoursToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return 'Свободно $_temp0';
  }

  @override
  String get myBookings => 'Мои брони';

  @override
  String get myGames => 'Мои игры';

  @override
  String get noMyGames => 'Вы пока не вступили ни в одну игру';

  @override
  String bookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count броней',
      few: '$count брони',
      one: '$count бронь',
    );
    return '$_temp0';
  }

  @override
  String playersOfCapacity(int taken, int capacity) {
    return '$taken из $capacity';
  }

  @override
  String get gameLevel => 'Уровень';

  @override
  String get gameFormat => 'Формат';

  @override
  String get callToSignIn => 'Позвоните для входа';

  @override
  String callFromPhone(String phone) {
    return 'Позвоните с вашего номера $phone на номер ниже. Если у вас две SIM-карты, выберите нужную.';
  }

  @override
  String get callInstructions =>
      'Звонок бесплатный и автоматически сбросится. После звонка вернитесь в приложение — вход произойдёт автоматически.';

  @override
  String get callPhone => 'Позвонить';

  @override
  String get copyPhoneNumber => 'Скопировать номер';

  @override
  String get phoneCopied => 'Номер скопирован';

  @override
  String get waitingForCall => 'Ждём ваш звонок';

  @override
  String get callConfirmed => 'Номер подтверждён';

  @override
  String callExpiresIn(String time) {
    return 'Осталось времени: $time';
  }

  @override
  String get checkCall => 'Я уже позвонил — проверить';

  @override
  String get restartCall => 'Получить новый номер';

  @override
  String get changePhone => 'Изменить свой номер';

  @override
  String get dialerUnavailable =>
      'Не удалось открыть приложение для звонков. Наберите указанный номер вручную с вашего телефона.';

  @override
  String get bookingStateCollectingTitle => 'Собираем оплату';

  @override
  String bookingStateCollectingBody(String when) {
    return 'Все доли нужно оплатить до $when. Если не успеть, бронь снимется, а деньги вернутся в течение 1 рабочего дня.';
  }

  @override
  String get bookingStateAwaitingBody =>
      'Сверяем переводы с выпиской банка. Бронь подтвердится, когда найдём все.';

  @override
  String get bookingStateConfirmedTitle => 'Бронь подтверждена';

  @override
  String bookingStateConfirmedBody(String when) {
    return 'Время за вами: $when.';
  }

  @override
  String get bookingStateExpiredTitle => 'Не собрали вовремя';

  @override
  String get bookingStateExpiredBody =>
      'Доли не оплатили до срока, поэтому бронь снята.';

  @override
  String get bookingStateCancelledTitle => 'Бронь отменена';

  @override
  String get bookingStateRefundDue => 'Деньги вернём в течение 1 рабочего дня.';

  @override
  String get bookingStateRefunded => 'Деньги вернули.';

  @override
  String get bookingAwaitsClub => 'Ждём подтверждения клуба';

  @override
  String get bookingAwaitsClubBody =>
      'Все доли оплачены. Бронь вступит в силу после подтверждения времени клубом.';

  @override
  String get bookingClubRejected => 'Клуб не подтвердил время.';

  @override
  String get refundAwaitingClubExpenses =>
      'Ждём сведения о расходах клуба, чтобы рассчитать сумму возврата.';

  @override
  String get refundCoveredByExpenses => 'Расходы клуба покрыли всю сумму доли.';

  @override
  String refundAmountDue(String amount) {
    return 'К возврату $amount.';
  }

  @override
  String refundAmountReturned(String amount) {
    return 'Вернули $amount.';
  }

  @override
  String get closeWithoutRefund => 'Закрыть без перевода';

  @override
  String get bookingStateNoMoney => 'Оплат не было, возвращать нечего.';

  @override
  String takeShareButton(String price) {
    return 'Занять место · $price';
  }

  @override
  String get takeShareNoPlaces => 'Свободных мест в этой брони нет.';

  @override
  String get takeShareClosed => 'Места в этой брони больше не раздают.';

  @override
  String joinGamePaid(String price) {
    return 'Присоединиться · $price';
  }

  @override
  String get adminPaymentsTitle => 'Оплаты';

  @override
  String get adminPaymentsMenu => 'Проверить переводы и вернуть деньги';

  @override
  String get adminTabCheck => 'Проверить';

  @override
  String get adminTabRefund => 'Вернуть';

  @override
  String get adminEmptyCheck => 'Проверять нечего: все «Я оплатил» разобраны.';

  @override
  String get adminEmptyRefund => 'Возвращать никому не нужно.';

  @override
  String adminPayer(String name) {
    return 'В банке: $name';
  }

  @override
  String adminClaimed(String when) {
    return 'Нажал «Я оплатил»: $when';
  }

  @override
  String adminDeadline(String when) {
    return 'Срок сбора: $when';
  }

  @override
  String adminGameAt(String venue, String when) {
    return '$venue · $when';
  }

  @override
  String get adminFound => 'Нашёл перевод';

  @override
  String get adminNotFound => 'Не нашёл';

  @override
  String get adminRefunded => 'Деньги вернул';

  @override
  String get adminConfirmTitle => 'Подтвердить оплату?';

  @override
  String adminConfirmMessage(String name, String amount, String code) {
    return '$name, $amount, код $code. Доля станет оплаченной.';
  }

  @override
  String get adminRejectTitle => 'Почему не нашли перевод?';

  @override
  String get adminRejectHint => 'Причину увидит игрок на экране оплаты.';

  @override
  String get adminRejectAmount => 'Сумма не совпадает';

  @override
  String get adminRejectCode => 'Нет кода в комментарии';

  @override
  String get adminRejectMissing => 'Перевода нет в выписке';

  @override
  String get adminRefundTitle => 'Деньги вернули?';

  @override
  String adminRefundMessage(String name, String amount) {
    return '$name, $amount. Сначала верните возвратом по операции СБП в банке, потом отметьте здесь.';
  }

  @override
  String get adminMarked => 'Отмечено';

  @override
  String get adminPhoneCopied => 'Номер скопирован';

  @override
  String get adminOnly => 'Этот раздел только для администратора оплат.';

  @override
  String get adminOnlyHint =>
      'Здесь владелец сервиса проверяет переводы и возвращает деньги.';

  @override
  String get adminEmptyTitle => 'Всё разобрано';

  @override
  String get bookingStateYouDidNotPay =>
      'Вы не платили за это место, возвращать нечего.';

  @override
  String get bookAgain => 'Забронировать заново';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountQuestion => 'Удалить аккаунт?';

  @override
  String get deleteAccountMessage =>
      'Это навсегда удалит аккаунт, логин, пароль, ФИО, телефон и почту. Войти в него больше не получится ни одним способом. Если хотите сохранить аккаунт, отмените удаление и выберите «Выйти из аккаунта». Неоплаченные места в будущих бронях освободятся, а деньги за оплаченные вернём в течение 1 рабочего дня.';

  @override
  String get deleteAccountConfirm => 'Удалить навсегда';

  @override
  String get mapFailed => 'Карта не загрузилась. Список клубов ниже работает.';

  @override
  String get loadFailed => 'Не удалось загрузить данные. Проверьте интернет.';

  @override
  String get requestWaiting => 'Заявка отправлена';

  @override
  String get withdrawRequest => 'Отозвать заявку';

  @override
  String get withdrawRequestQuestion => 'Отозвать заявку?';

  @override
  String get withdrawRequestMessage =>
      'Организатор её больше не увидит. Подать заявку снова можно в любой момент, пока есть места.';

  @override
  String get withdrawConfirm => 'Отозвать';

  @override
  String get keepRequest => 'Оставить';

  @override
  String get requestWithdrawn => 'Заявка отозвана';

  @override
  String get gameRequests => 'Заявки';

  @override
  String get requestApprove => 'Принять';

  @override
  String get requestReject => 'Отклонить';

  @override
  String get requestApproved => 'Игрок принят в игру';

  @override
  String get requestRejected => 'Заявка отклонена';

  @override
  String gamesOnDate(String date) {
    return 'Игры $date';
  }

  @override
  String get cancelGame => 'Отменить игру';

  @override
  String get cancelGameQuestion => 'Отменить игру?';

  @override
  String cancelGameMessage(String venue, String date, String time) {
    return '$venue, $date, $time. Бронь под игрой отменится, игроки получат уведомление, а деньги вернутся всем, кто платил, в течение 1 рабочего дня.';
  }

  @override
  String get gameCancelled => 'Игра отменена';

  @override
  String get keepGame => 'Не отменять';
}
