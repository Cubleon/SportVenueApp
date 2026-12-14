import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ru')];

  /// Product name, as the OS task switcher shows it
  ///
  /// In ru, this message translates to:
  /// **'Место'**
  String get appTitle;

  /// No description provided for @addPublicVenue.
  ///
  /// In ru, this message translates to:
  /// **'Добавить площадку'**
  String get addPublicVenue;

  /// No description provided for @playerAccount.
  ///
  /// In ru, this message translates to:
  /// **'Я игрок'**
  String get playerAccount;

  /// No description provided for @clubAccount.
  ///
  /// In ru, this message translates to:
  /// **'Я клуб'**
  String get clubAccount;

  /// No description provided for @invalidClubCredentials.
  ///
  /// In ru, this message translates to:
  /// **'Неверный логин или пароль'**
  String get invalidClubCredentials;

  /// No description provided for @clubLoginTooManyAttempts.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток входа. Попробуйте позже.'**
  String get clubLoginTooManyAttempts;

  /// No description provided for @signInAsDeveloper.
  ///
  /// In ru, this message translates to:
  /// **'Войти как разработчик'**
  String get signInAsDeveloper;

  /// No description provided for @introduceYourself.
  ///
  /// In ru, this message translates to:
  /// **'Давайте познакомимся'**
  String get introduceYourself;

  /// No description provided for @firstLoginNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Заполните ФИО перед первым входом. Эти данные сохранятся в вашем профиле.'**
  String get firstLoginNameHint;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get navSearch;

  /// No description provided for @navGames.
  ///
  /// In ru, this message translates to:
  /// **'Игры'**
  String get navGames;

  /// No description provided for @navProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get navProfile;

  /// No description provided for @navCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать игру или бронь'**
  String get navCreate;

  /// No description provided for @createSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get createSheetTitle;

  /// No description provided for @createGameAction.
  ///
  /// In ru, this message translates to:
  /// **'Создать игру'**
  String get createGameAction;

  /// No description provided for @createGameActionSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Соберите участников и оплатите долю'**
  String get createGameActionSubtitle;

  /// No description provided for @bookVenueAction.
  ///
  /// In ru, this message translates to:
  /// **'Забронировать площадку'**
  String get bookVenueAction;

  /// No description provided for @bookVenueActionSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите клуб и время'**
  String get bookVenueActionSubtitle;

  /// No description provided for @noVenuesAvailable.
  ///
  /// In ru, this message translates to:
  /// **'Доступных площадок пока нет'**
  String get noVenuesAvailable;

  /// No description provided for @summaryDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get summaryDate;

  /// No description provided for @summaryTime.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get summaryTime;

  /// No description provided for @summaryVenue.
  ///
  /// In ru, this message translates to:
  /// **'Площадка'**
  String get summaryVenue;

  /// No description provided for @summaryPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки'**
  String get summaryPlayers;

  /// No description provided for @summaryShares.
  ///
  /// In ru, this message translates to:
  /// **'Доли'**
  String get summaryShares;

  /// No description provided for @sharesTimesPrice.
  ///
  /// In ru, this message translates to:
  /// **'{count} по {price}'**
  String sharesTimesPrice(int count, String price);

  /// No description provided for @summaryTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get summaryTotal;

  /// No description provided for @summaryYourShare.
  ///
  /// In ru, this message translates to:
  /// **'Ваша доля'**
  String get summaryYourShare;

  /// No description provided for @nearestBooking.
  ///
  /// In ru, this message translates to:
  /// **'Ближайшая бронь'**
  String get nearestBooking;

  /// No description provided for @back.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @venueAddressDistance.
  ///
  /// In ru, this message translates to:
  /// **'{address} · {km} км'**
  String venueAddressDistance(String address, String km);

  /// No description provided for @openMap.
  ///
  /// In ru, this message translates to:
  /// **'Открыть карту'**
  String get openMap;

  /// No description provided for @gameNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Игра не найдена'**
  String get gameNotFound;

  /// No description provided for @venueNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Клуб не найден'**
  String get venueNotFound;

  /// No description provided for @bookingNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Бронь не найдена'**
  String get bookingNotFound;

  /// No description provided for @pageNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Страница не найдена'**
  String get pageNotFound;

  /// No description provided for @notFoundHint.
  ///
  /// In ru, this message translates to:
  /// **'Возможно, ссылка устарела или запись удалили.'**
  String get notFoundHint;

  /// No description provided for @toHome.
  ///
  /// In ru, this message translates to:
  /// **'На главную'**
  String get toHome;

  /// No description provided for @shareGame.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться игрой'**
  String get shareGame;

  /// No description provided for @shareVenue.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться клубом'**
  String get shareVenue;

  /// No description provided for @closeVenuePreview.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть описание клуба'**
  String get closeVenuePreview;

  /// No description provided for @venueDetails.
  ///
  /// In ru, this message translates to:
  /// **'Подробнее о клубе'**
  String get venueDetails;

  /// No description provided for @venueSports.
  ///
  /// In ru, this message translates to:
  /// **'Виды спорта'**
  String get venueSports;

  /// No description provided for @venueAmenities.
  ///
  /// In ru, this message translates to:
  /// **'Что есть'**
  String get venueAmenities;

  /// No description provided for @venueCapacity.
  ///
  /// In ru, this message translates to:
  /// **'Игроков'**
  String get venueCapacity;

  /// No description provided for @capacityRange.
  ///
  /// In ru, this message translates to:
  /// **'{min}–{max}'**
  String capacityRange(int min, int max);

  /// No description provided for @reviewsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} отзыв} few{{count} отзыва} other{{count} отзывов}}'**
  String reviewsCount(int count);

  /// No description provided for @ratingOnly.
  ///
  /// In ru, this message translates to:
  /// **'Рейтинг {rating}'**
  String ratingOnly(String rating);

  /// No description provided for @loading.
  ///
  /// In ru, this message translates to:
  /// **'считаем…'**
  String get loading;

  /// No description provided for @freeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Свободно'**
  String get freeLabel;

  /// No description provided for @freeHoursUnknown.
  ///
  /// In ru, this message translates to:
  /// **'нет данных'**
  String get freeHoursUnknown;

  /// No description provided for @freeHoursFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось узнать свободные часы'**
  String get freeHoursFailed;

  /// No description provided for @durationShorter.
  ///
  /// In ru, this message translates to:
  /// **'Короче'**
  String get durationShorter;

  /// No description provided for @durationLonger.
  ///
  /// In ru, this message translates to:
  /// **'Дольше'**
  String get durationLonger;

  /// No description provided for @hoursAndHalf.
  ///
  /// In ru, this message translates to:
  /// **'{hours},5 часа'**
  String hoursAndHalf(int hours);

  /// No description provided for @minutesCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} минута} few{{count} минуты} other{{count} минут}}'**
  String minutesCount(int count);

  /// No description provided for @filtersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Фильтры'**
  String get filtersTitle;

  /// No description provided for @filterPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена за час'**
  String get filterPrice;

  /// No description provided for @filterAnyPrice.
  ///
  /// In ru, this message translates to:
  /// **'любая'**
  String get filterAnyPrice;

  /// No description provided for @filterDistance.
  ///
  /// In ru, this message translates to:
  /// **'Расстояние'**
  String get filterDistance;

  /// No description provided for @filterAnyDistance.
  ///
  /// In ru, this message translates to:
  /// **'любое'**
  String get filterAnyDistance;

  /// No description provided for @filterAmenities.
  ///
  /// In ru, this message translates to:
  /// **'Что должно быть'**
  String get filterAmenities;

  /// No description provided for @upTo.
  ///
  /// In ru, this message translates to:
  /// **'до {value}'**
  String upTo(String value);

  /// No description provided for @distanceKm.
  ///
  /// In ru, this message translates to:
  /// **'{km} км'**
  String distanceKm(String km);

  /// No description provided for @filterShow.
  ///
  /// In ru, this message translates to:
  /// **'Показать {count, plural, one{{count} клуб} few{{count} клуба} other{{count} клубов}}'**
  String filterShow(int count);

  /// No description provided for @filterNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не подходит'**
  String get filterNoMatches;

  /// No description provided for @filtersOpen.
  ///
  /// In ru, this message translates to:
  /// **'Фильтры'**
  String get filtersOpen;

  /// No description provided for @hoursCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} час} few{{count} часа} other{{count} часов}}'**
  String hoursCount(int count);

  /// No description provided for @invitePlayers.
  ///
  /// In ru, this message translates to:
  /// **'Позвать игроков по ссылке'**
  String get invitePlayers;

  /// No description provided for @remindToPay.
  ///
  /// In ru, this message translates to:
  /// **'Отправить напоминание об оплате'**
  String get remindToPay;

  /// No description provided for @payReminderText.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание: оплатите свою долю {amount}. {venue}, {when}.'**
  String payReminderText(String amount, String venue, String when);

  /// No description provided for @payReminderDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить нужно до {deadline}, иначе бронь снимется.'**
  String payReminderDeadline(String deadline);

  /// No description provided for @payReminderCopied.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание скопировано. Отправьте его в чат игроков'**
  String get payReminderCopied;

  /// No description provided for @linkCopied.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка скопирована'**
  String get linkCopied;

  /// No description provided for @perHourSuffix.
  ///
  /// In ru, this message translates to:
  /// **'/час'**
  String get perHourSuffix;

  /// No description provided for @pricePerHour.
  ///
  /// In ru, this message translates to:
  /// **'{price}/час'**
  String pricePerHour(String price);

  /// No description provided for @bookingRowSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'{time} · {status}'**
  String bookingRowSubtitle(String time, String status);

  /// No description provided for @skipSports.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить и показывать все виды'**
  String get skipSports;

  /// No description provided for @sportQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Какой спорт?'**
  String get sportQuestion;

  /// No description provided for @sportHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно выбрать несколько'**
  String get sportHint;

  /// No description provided for @sportsUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Виды спорта пока недоступны'**
  String get sportsUnavailable;

  /// No description provided for @continueLabel.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get continueLabel;

  /// No description provided for @continueWithSports.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить · {count, plural, one{{count} вид} few{{count} вида} other{{count} видов}}'**
  String continueWithSports(int count);

  /// No description provided for @sportsSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить выбор'**
  String get sportsSaveFailed;

  /// No description provided for @greeting.
  ///
  /// In ru, this message translates to:
  /// **'Привет, {name}'**
  String greeting(String name);

  /// No description provided for @city.
  ///
  /// In ru, this message translates to:
  /// **'Москва'**
  String get city;

  /// No description provided for @notifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notifications;

  /// No description provided for @profileOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть профиль'**
  String get profileOpen;

  /// No description provided for @noNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомлений пока нет'**
  String get noNotifications;

  /// No description provided for @todayShort.
  ///
  /// In ru, this message translates to:
  /// **'сегодня'**
  String get todayShort;

  /// No description provided for @noNotificationsHint.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появится, когда вас возьмут в игру, подтвердят оплату или игру отменят.'**
  String get noNotificationsHint;

  /// No description provided for @notificationNew.
  ///
  /// In ru, this message translates to:
  /// **'Новое'**
  String get notificationNew;

  /// No description provided for @notificationsUnread.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Уведомления: {count} новое} few{Уведомления: {count} новых} many{Уведомления: {count} новых} other{Уведомления: {count} новых}}'**
  String notificationsUnread(int count);

  /// No description provided for @searchPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Найти площадку или игру'**
  String get searchPlaceholder;

  /// No description provided for @upcomingBooking.
  ///
  /// In ru, this message translates to:
  /// **'Предстоящая бронь'**
  String get upcomingBooking;

  /// No description provided for @seeAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get seeAll;

  /// No description provided for @recommendedVenues.
  ///
  /// In ru, this message translates to:
  /// **'Рекомендованные площадки'**
  String get recommendedVenues;

  /// No description provided for @openGames.
  ///
  /// In ru, this message translates to:
  /// **'Открытые игры'**
  String get openGames;

  /// No description provided for @noUpcomingBookings.
  ///
  /// In ru, this message translates to:
  /// **'У вас пока нет предстоящих броней'**
  String get noUpcomingBookings;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @personalData.
  ///
  /// In ru, this message translates to:
  /// **'Личные данные'**
  String get personalData;

  /// No description provided for @fillFullName.
  ///
  /// In ru, this message translates to:
  /// **'Заполнить ФИО'**
  String get fillFullName;

  /// No description provided for @editFullName.
  ///
  /// In ru, this message translates to:
  /// **'Изменить ФИО'**
  String get editFullName;

  /// No description provided for @profileNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Укажите фамилию, имя и отчество'**
  String get profileNameHint;

  /// No description provided for @lastNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия'**
  String get lastNameLabel;

  /// No description provided for @firstNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get firstNameLabel;

  /// No description provided for @middleNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Отчество'**
  String get middleNameLabel;

  /// No description provided for @middleNameOptional.
  ///
  /// In ru, this message translates to:
  /// **'Необязательно'**
  String get middleNameOptional;

  /// No description provided for @lastNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите фамилию'**
  String get lastNameRequired;

  /// No description provided for @firstNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите имя'**
  String get firstNameRequired;

  /// No description provided for @nameTooLong.
  ///
  /// In ru, this message translates to:
  /// **'Не больше 80 символов'**
  String get nameTooLong;

  /// No description provided for @saveProfile.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get saveProfile;

  /// No description provided for @savingProfile.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняем…'**
  String get savingProfile;

  /// No description provided for @profileNameSaved.
  ///
  /// In ru, this message translates to:
  /// **'ФИО сохранено'**
  String get profileNameSaved;

  /// No description provided for @accountSportVenue.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт «Место»'**
  String get accountSportVenue;

  /// No description provided for @demoAccountSportVenue.
  ///
  /// In ru, this message translates to:
  /// **'Демо-аккаунт «Место»'**
  String get demoAccountSportVenue;

  /// No description provided for @userSportVenue.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь «Места»'**
  String get userSportVenue;

  /// No description provided for @noPhone.
  ///
  /// In ru, this message translates to:
  /// **'Номер не указан'**
  String get noPhone;

  /// No description provided for @sportPreferences.
  ///
  /// In ru, this message translates to:
  /// **'Спортивные предпочтения'**
  String get sportPreferences;

  /// No description provided for @change.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get change;

  /// No description provided for @history.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get history;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта'**
  String get logout;

  /// No description provided for @logoutQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutQuestion;

  /// No description provided for @logoutMessage.
  ///
  /// In ru, this message translates to:
  /// **'Брони и игры останутся на месте. Чтобы вернуться к ним, придётся снова подтвердить номер телефона.'**
  String get logoutMessage;

  /// No description provided for @logoutConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logoutConfirm;

  /// No description provided for @logoutCancel.
  ///
  /// In ru, this message translates to:
  /// **'Остаться'**
  String get logoutCancel;

  /// No description provided for @statBookings.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Бронь} few{Брони} many{Броней} other{Брони}}'**
  String statBookings(int count);

  /// No description provided for @statMyGames.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Моя игра} few{Мои игры} many{Моих игр} other{Моих игр}}'**
  String statMyGames(int count);

  /// No description provided for @statSports.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Вид спорта} few{Вида спорта} many{Видов спорта} other{Видов спорта}}'**
  String statSports(int count);

  /// No description provided for @historyEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся ваши брони и игры'**
  String get historyEmpty;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока пусто'**
  String get historyEmptyTitle;

  /// No description provided for @noBookingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Броней пока нет'**
  String get noBookingsTitle;

  /// No description provided for @noGamesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Игр пока нет'**
  String get noGamesTitle;

  /// No description provided for @findGame.
  ///
  /// In ru, this message translates to:
  /// **'Найти игру'**
  String get findGame;

  /// No description provided for @findVenue.
  ///
  /// In ru, this message translates to:
  /// **'Найти площадку'**
  String get findVenue;

  /// No description provided for @bookingsSection.
  ///
  /// In ru, this message translates to:
  /// **'Брони'**
  String get bookingsSection;

  /// No description provided for @gamesSection.
  ///
  /// In ru, this message translates to:
  /// **'Игры'**
  String get gamesSection;

  /// No description provided for @historySummary.
  ///
  /// In ru, this message translates to:
  /// **'{bookings, plural, one{{bookings} бронь} few{{bookings} брони} other{{bookings} броней}} · {games, plural, one{{games} игра} few{{games} игры} other{{games} игр}}'**
  String historySummary(int bookings, int games);

  /// No description provided for @venuePickerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Площадка'**
  String get venuePickerTitle;

  /// No description provided for @venuePickerSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Название или адрес'**
  String get venuePickerSearchHint;

  /// No description provided for @clear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get clear;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не нашлось'**
  String get nothingFound;

  /// No description provided for @nothingFoundFor.
  ///
  /// In ru, this message translates to:
  /// **'По запросу «{query}» нет ни клуба, ни адреса.'**
  String nothingFoundFor(String query);

  /// No description provided for @reset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get reset;

  /// No description provided for @search.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get search;

  /// No description provided for @searchSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Клубы на карте · Москва'**
  String get searchSubtitle;

  /// No description provided for @centreOnMoscow.
  ///
  /// In ru, this message translates to:
  /// **'Центр Москвы'**
  String get centreOnMoscow;

  /// No description provided for @allFilter.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get allFilter;

  /// No description provided for @mapLoading.
  ///
  /// In ru, this message translates to:
  /// **'Карта загружается'**
  String get mapLoading;

  /// No description provided for @searchFieldHint.
  ///
  /// In ru, this message translates to:
  /// **'Клуб, площадка или район'**
  String get searchFieldHint;

  /// No description provided for @clearSearch.
  ///
  /// In ru, this message translates to:
  /// **'Очистить поиск'**
  String get clearSearch;

  /// No description provided for @noVenuesForSport.
  ///
  /// In ru, this message translates to:
  /// **'Площадок этого вида нет'**
  String get noVenuesForSport;

  /// No description provided for @noVenuesForSportHint.
  ///
  /// In ru, this message translates to:
  /// **'В Москве пока нет клубов для этого вида спорта.'**
  String get noVenuesForSportHint;

  /// No description provided for @noClubsYet.
  ///
  /// In ru, this message translates to:
  /// **'Клубов пока нет'**
  String get noClubsYet;

  /// No description provided for @noClubsYetHint.
  ///
  /// In ru, this message translates to:
  /// **'Мы подключаем клубы Москвы. Скоро здесь появится, где поиграть.'**
  String get noClubsYetHint;

  /// No description provided for @noVenuesForQueryHint.
  ///
  /// In ru, this message translates to:
  /// **'По запросу «{query}» ничего не нашлось. Проверьте написание или сбросьте фильтры.'**
  String noVenuesForQueryHint(String query);

  /// No description provided for @resetSearch.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить поиск'**
  String get resetSearch;

  /// No description provided for @skipSplash.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить заставку'**
  String get skipSplash;

  /// No description provided for @signInTitle.
  ///
  /// In ru, this message translates to:
  /// **'Войти или\nзарегистрироваться'**
  String get signInTitle;

  /// No description provided for @signInWithEmail.
  ///
  /// In ru, this message translates to:
  /// **'Войти по почте'**
  String get signInWithEmail;

  /// No description provided for @addToCalendar.
  ///
  /// In ru, this message translates to:
  /// **'В календарь'**
  String get addToCalendar;

  /// No description provided for @openRoute.
  ///
  /// In ru, this message translates to:
  /// **'Маршрут'**
  String get openRoute;

  /// No description provided for @calendarBookingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Игра · {venue}'**
  String calendarBookingTitle(String venue);

  /// No description provided for @calendarGameTitle.
  ///
  /// In ru, this message translates to:
  /// **'{sport} · {venue}'**
  String calendarGameTitle(String sport, String venue);

  /// No description provided for @linkOpenFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось открыть. Попробуйте ещё раз.'**
  String get linkOpenFailed;

  /// No description provided for @callHint.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердим номер звонком, вводить код не нужно.'**
  String get callHint;

  /// No description provided for @requestBeforePaid.
  ///
  /// In ru, this message translates to:
  /// **'Организатор решает, кого взять. Платить {price} нужно только после одобрения'**
  String requestBeforePaid(String price);

  /// No description provided for @requestBeforeFree.
  ///
  /// In ru, this message translates to:
  /// **'Организатор решает, кого взять. Ответ придёт в уведомления'**
  String get requestBeforeFree;

  /// No description provided for @requestPendingHint.
  ///
  /// In ru, this message translates to:
  /// **'Организатор ответит здесь и в уведомлениях. Платить не нужно, пока заявку не одобрят.'**
  String get requestPendingHint;

  /// No description provided for @emailSignInTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход по коду из письма'**
  String get emailSignInTitle;

  /// No description provided for @emailSignInHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите вашу электронную почту. Мы отправим шестизначный код для входа.'**
  String get emailSignInHint;

  /// No description provided for @emailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Электронная почта'**
  String get emailLabel;

  /// No description provided for @sendEmailCode.
  ///
  /// In ru, this message translates to:
  /// **'Получить код'**
  String get sendEmailCode;

  /// No description provided for @emailCodeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите код из письма'**
  String get emailCodeTitle;

  /// No description provided for @emailCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код из 6 цифр'**
  String get emailCodeLabel;

  /// No description provided for @emailCodeSent.
  ///
  /// In ru, this message translates to:
  /// **'Отправили код на {email}'**
  String emailCodeSent(String email);

  /// No description provided for @emailCodeExpiresIn.
  ///
  /// In ru, this message translates to:
  /// **'Код действителен ещё {time}'**
  String emailCodeExpiresIn(String time);

  /// No description provided for @verifyEmailCode.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get verifyEmailCode;

  /// No description provided for @emailCheckSpam.
  ///
  /// In ru, this message translates to:
  /// **'Если письма нет, проверьте папку «Спам».'**
  String get emailCheckSpam;

  /// No description provided for @resendEmailCode.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код повторно'**
  String get resendEmailCode;

  /// No description provided for @resendEmailCodeIn.
  ///
  /// In ru, this message translates to:
  /// **'Повторная отправка через {seconds} сек.'**
  String resendEmailCodeIn(int seconds);

  /// No description provided for @changeEmail.
  ///
  /// In ru, this message translates to:
  /// **'Изменить почту'**
  String get changeEmail;

  /// No description provided for @errorBadEmail.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте адрес электронной почты'**
  String get errorBadEmail;

  /// No description provided for @errorInvalidEmailCode.
  ///
  /// In ru, this message translates to:
  /// **'Неверный код. Проверьте 6 цифр в последнем письме.'**
  String get errorInvalidEmailCode;

  /// No description provided for @errorEmailChallengeExpired.
  ///
  /// In ru, this message translates to:
  /// **'Код больше не действует. Запросите новый код.'**
  String get errorEmailChallengeExpired;

  /// No description provided for @errorEmailAttemptsExceeded.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много неверных попыток. Запросите новый код.'**
  String get errorEmailAttemptsExceeded;

  /// No description provided for @errorEmailUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить письмо. Попробуйте позже.'**
  String get errorEmailUnavailable;

  /// No description provided for @errorEmailTooManyRequests.
  ///
  /// In ru, this message translates to:
  /// **'Слишком частая отправка кодов. Попробуйте позже.'**
  String get errorEmailTooManyRequests;

  /// No description provided for @consent.
  ///
  /// In ru, this message translates to:
  /// **'Даю согласие на обработку персональных данных'**
  String get consent;

  /// No description provided for @consentRequired.
  ///
  /// In ru, this message translates to:
  /// **'Отметьте обе галочки, чтобы продолжить'**
  String get consentRequired;

  /// No description provided for @sportKind.
  ///
  /// In ru, this message translates to:
  /// **'Вид спорта'**
  String get sportKind;

  /// No description provided for @venueStep.
  ///
  /// In ru, this message translates to:
  /// **'Площадка'**
  String get venueStep;

  /// No description provided for @noVenuesForChosenSport.
  ///
  /// In ru, this message translates to:
  /// **'Для выбранного спорта площадок пока нет'**
  String get noVenuesForChosenSport;

  /// No description provided for @chooseVenue.
  ///
  /// In ru, this message translates to:
  /// **'Выберите площадку'**
  String get chooseVenue;

  /// No description provided for @venuesToChoose.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} площадка в Москве} few{{count} площадки в Москве} many{{count} площадок в Москве} other{{count} площадки в Москве}}'**
  String venuesToChoose(int count);

  /// No description provided for @moreVenues.
  ///
  /// In ru, this message translates to:
  /// **'ещё {count}'**
  String moreVenues(int count);

  /// No description provided for @dateStep.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get dateStep;

  /// No description provided for @startStep.
  ///
  /// In ru, this message translates to:
  /// **'Начало'**
  String get startStep;

  /// No description provided for @pickVenueFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала выберите площадку'**
  String get pickVenueFirst;

  /// No description provided for @durationStep.
  ///
  /// In ru, this message translates to:
  /// **'Продолжительность'**
  String get durationStep;

  /// No description provided for @placesStep.
  ///
  /// In ru, this message translates to:
  /// **'Сколько игроков'**
  String get placesStep;

  /// No description provided for @removePlace.
  ///
  /// In ru, this message translates to:
  /// **'Убрать место'**
  String get removePlace;

  /// No description provided for @addPlace.
  ///
  /// In ru, this message translates to:
  /// **'Добавить место'**
  String get addPlace;

  /// No description provided for @whoCanJoin.
  ///
  /// In ru, this message translates to:
  /// **'Кто может вступить'**
  String get whoCanJoin;

  /// No description provided for @approveManually.
  ///
  /// In ru, this message translates to:
  /// **'Одобрять вручную'**
  String get approveManually;

  /// No description provided for @approveManuallyHint.
  ///
  /// In ru, this message translates to:
  /// **'Вы будете подтверждать каждого игрока'**
  String get approveManuallyHint;

  /// No description provided for @participantFilter.
  ///
  /// In ru, this message translates to:
  /// **'Кто может играть'**
  String get participantFilter;

  /// No description provided for @participantFilterHint.
  ///
  /// In ru, this message translates to:
  /// **'Игру увидят все, а вступить смогут только выбранные. Это для женских или мужских составов. В остальных случаях оставьте «Любой».'**
  String get participantFilterHint;

  /// No description provided for @genderOnlyMen.
  ///
  /// In ru, this message translates to:
  /// **'только мужчины'**
  String get genderOnlyMen;

  /// No description provided for @genderOnlyWomen.
  ///
  /// In ru, this message translates to:
  /// **'только женщины'**
  String get genderOnlyWomen;

  /// No description provided for @genderAny.
  ///
  /// In ru, this message translates to:
  /// **'Любой'**
  String get genderAny;

  /// No description provided for @genderMen.
  ///
  /// In ru, this message translates to:
  /// **'Мужчины'**
  String get genderMen;

  /// No description provided for @genderWomen.
  ///
  /// In ru, this message translates to:
  /// **'Женщины'**
  String get genderWomen;

  /// No description provided for @pricePerPerson.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость с человека'**
  String get pricePerPerson;

  /// No description provided for @emptyValue.
  ///
  /// In ru, this message translates to:
  /// **'—'**
  String get emptyValue;

  /// No description provided for @createGame.
  ///
  /// In ru, this message translates to:
  /// **'Создать игру'**
  String get createGame;

  /// No description provided for @pickSportAndVenue.
  ///
  /// In ru, this message translates to:
  /// **'Выберите вид спорта и площадку'**
  String get pickSportAndVenue;

  /// No description provided for @gameCreated.
  ///
  /// In ru, this message translates to:
  /// **'Игра создана'**
  String get gameCreated;

  /// No description provided for @booking.
  ///
  /// In ru, this message translates to:
  /// **'Бронирование'**
  String get booking;

  /// No description provided for @newGame.
  ///
  /// In ru, this message translates to:
  /// **'Новая игра'**
  String get newGame;

  /// No description provided for @modeOwn.
  ///
  /// In ru, this message translates to:
  /// **'Для своих'**
  String get modeOwn;

  /// No description provided for @modeOwnHint.
  ///
  /// In ru, this message translates to:
  /// **'бронь и доли'**
  String get modeOwnHint;

  /// No description provided for @modeGame.
  ///
  /// In ru, this message translates to:
  /// **'Нужны игроки'**
  String get modeGame;

  /// No description provided for @modeGameHint.
  ///
  /// In ru, this message translates to:
  /// **'открытая игра'**
  String get modeGameHint;

  /// No description provided for @createGameShare.
  ///
  /// In ru, this message translates to:
  /// **'Создать игру · доля {price}'**
  String createGameShare(String price);

  /// No description provided for @timeStep.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get timeStep;

  /// No description provided for @playersStep.
  ///
  /// In ru, this message translates to:
  /// **'Игроки'**
  String get playersStep;

  /// No description provided for @paySharePrice.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить свою долю · {price}'**
  String paySharePrice(String price);

  /// No description provided for @payFullPrice.
  ///
  /// In ru, this message translates to:
  /// **'Забронировать целиком · {price}'**
  String payFullPrice(String price);

  /// No description provided for @confirmation.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение'**
  String get confirmation;

  /// No description provided for @payConsent.
  ///
  /// In ru, this message translates to:
  /// **'Нажимая «Забронировать», вы соглашаетесь с условиями сервиса и политикой конфиденциальности'**
  String get payConsent;

  /// Начало фразы payConsent до первой ссылки, с пробелом в конце
  ///
  /// In ru, this message translates to:
  /// **'Нажимая «Забронировать», вы соглашаетесь с '**
  String get payConsentPrefix;

  /// No description provided for @payConsentTermsLink.
  ///
  /// In ru, this message translates to:
  /// **'условиями сервиса'**
  String get payConsentTermsLink;

  /// No description provided for @payConsentAnd.
  ///
  /// In ru, this message translates to:
  /// **' и '**
  String get payConsentAnd;

  /// No description provided for @payConsentPrivacyLink.
  ///
  /// In ru, this message translates to:
  /// **'политикой конфиденциальности'**
  String get payConsentPrivacyLink;

  /// No description provided for @goToPayment.
  ///
  /// In ru, this message translates to:
  /// **'Забронировать · {price}'**
  String goToPayment(String price);

  /// No description provided for @goBack.
  ///
  /// In ru, this message translates to:
  /// **'Вернуться назад'**
  String get goBack;

  /// No description provided for @bookingCreated.
  ///
  /// In ru, this message translates to:
  /// **'Бронь создана'**
  String get bookingCreated;

  /// No description provided for @bookingCreatedShares.
  ///
  /// In ru, this message translates to:
  /// **'Позовите игроков: им осталось оплатить {count, plural, one{{count} долю} few{{count} доли} other{{count} долей}}. Если за 2 часа до начала оплачены не все доли, бронь отменится, а деньги вернутся.'**
  String bookingCreatedShares(int count);

  /// No description provided for @bookingCreatedFull.
  ///
  /// In ru, this message translates to:
  /// **'Площадка ваша целиком, искать игроков не нужно.'**
  String get bookingCreatedFull;

  /// No description provided for @openBooking.
  ///
  /// In ru, this message translates to:
  /// **'Открыть бронь'**
  String get openBooking;

  /// No description provided for @bookingSuccessDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get bookingSuccessDone;

  /// No description provided for @successHeld.
  ///
  /// In ru, this message translates to:
  /// **'Время за вами до {when}'**
  String successHeld(String when);

  /// No description provided for @successFullBody.
  ///
  /// In ru, this message translates to:
  /// **'Оплатите бронь до этого срока, и площадка ваша. Не успеете, и бронь отменится.'**
  String get successFullBody;

  /// No description provided for @bookingDetails.
  ///
  /// In ru, this message translates to:
  /// **'Бронь'**
  String get bookingDetails;

  /// No description provided for @statusLabel.
  ///
  /// In ru, this message translates to:
  /// **'Статус'**
  String get statusLabel;

  /// No description provided for @onlyOrganizerCancels.
  ///
  /// In ru, this message translates to:
  /// **'Отменить бронь может только организатор'**
  String get onlyOrganizerCancels;

  /// No description provided for @cancelBooking.
  ///
  /// In ru, this message translates to:
  /// **'Отменить бронь'**
  String get cancelBooking;

  /// No description provided for @cancelBookingQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Отменить бронь?'**
  String get cancelBookingQuestion;

  /// No description provided for @cancelBookingMessage.
  ///
  /// In ru, this message translates to:
  /// **'{venue}, {date}, {time}. Место освободится для других, вернуть его не получится. Игрокам вернём деньги полностью в течение 1 рабочего дня. Если бронь уже подтверждена и бесплатный срок прошёл, из вашей доли удержат расходы клуба.'**
  String cancelBookingMessage(String venue, String date, String time);

  /// No description provided for @keepBooking.
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get keepBooking;

  /// No description provided for @bookingCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Бронь отменена'**
  String get bookingCancelled;

  /// No description provided for @howPaymentWorks.
  ///
  /// In ru, this message translates to:
  /// **'Как это работает'**
  String get howPaymentWorks;

  /// No description provided for @payShareTitle.
  ///
  /// In ru, this message translates to:
  /// **'Своя доля · {price}'**
  String payShareTitle(String price);

  /// No description provided for @payShareExplainer.
  ///
  /// In ru, this message translates to:
  /// **'Вы платите свою долю, остальные {others, plural, one{{others} долю} few{{others} доли} other{{others} долей}} оплачивают другие игроки. Всего {total}. Если за 2 часа до начала доли не собраны, бронь отменяется, а деньги возвращаются в течение 1 рабочего дня.'**
  String payShareExplainer(int others, String total);

  /// No description provided for @payFullTitle.
  ///
  /// In ru, this message translates to:
  /// **'Целиком · {price}'**
  String payFullTitle(String price);

  /// No description provided for @payFullExplainer.
  ///
  /// In ru, this message translates to:
  /// **'Площадка ваша сразу, искать игроков не нужно.'**
  String get payFullExplainer;

  /// No description provided for @cancellationTerms.
  ///
  /// In ru, this message translates to:
  /// **'Условия отмены'**
  String get cancellationTerms;

  /// No description provided for @cancellationTermAuto.
  ///
  /// In ru, this message translates to:
  /// **'Если за 2 часа до начала оплачены не все доли, бронь отменяется автоматически'**
  String get cancellationTermAuto;

  /// No description provided for @cancellationTermRefund.
  ///
  /// In ru, this message translates to:
  /// **'Если бронь отменена, деньги возвращаются в течение 1 рабочего дня'**
  String get cancellationTermRefund;

  /// No description provided for @removePlayer.
  ///
  /// In ru, this message translates to:
  /// **'Убрать игрока'**
  String get removePlayer;

  /// No description provided for @addPlayer.
  ///
  /// In ru, this message translates to:
  /// **'Добавить игрока'**
  String get addPlayer;

  /// No description provided for @playersCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} игрок} few{{count} игрока} other{{count} игроков}}'**
  String playersCount(int count);

  /// No description provided for @unknownSport.
  ///
  /// In ru, this message translates to:
  /// **'Спорт'**
  String get unknownSport;

  /// No description provided for @games.
  ///
  /// In ru, this message translates to:
  /// **'Игры'**
  String get games;

  /// No description provided for @gamesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'открытые игры, куда можно вписаться'**
  String get gamesSubtitle;

  /// No description provided for @youAreIn.
  ///
  /// In ru, this message translates to:
  /// **'Вы в игре'**
  String get youAreIn;

  /// No description provided for @nothingMatchesFilters.
  ///
  /// In ru, this message translates to:
  /// **'Под фильтры ничего не подошло'**
  String get nothingMatchesFilters;

  /// No description provided for @nothingMatchesFiltersHint.
  ///
  /// In ru, this message translates to:
  /// **'Игры есть, но не в этом виде спорта или не в это время.'**
  String get nothingMatchesFiltersHint;

  /// No description provided for @showAllGames.
  ///
  /// In ru, this message translates to:
  /// **'Показать все игры'**
  String get showAllGames;

  /// No description provided for @noOpenGames.
  ///
  /// In ru, this message translates to:
  /// **'Открытых игр пока нет'**
  String get noOpenGames;

  /// No description provided for @noOpenGamesHint.
  ///
  /// In ru, this message translates to:
  /// **'Создайте свою, и участники смогут вступить и оплатить долю.'**
  String get noOpenGamesHint;

  /// No description provided for @gameWhen.
  ///
  /// In ru, this message translates to:
  /// **'{date} · {time}'**
  String gameWhen(String date, String time);

  /// No description provided for @freePlaces.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} место} few{{count} места} other{{count} мест}} свободно'**
  String freePlaces(int count);

  /// No description provided for @join.
  ///
  /// In ru, this message translates to:
  /// **'Вступить'**
  String get join;

  /// No description provided for @joined.
  ///
  /// In ru, this message translates to:
  /// **'Вы присоединились к игре'**
  String get joined;

  /// No description provided for @alreadyJoined.
  ///
  /// In ru, this message translates to:
  /// **'Вы уже в этой игре'**
  String get alreadyJoined;

  /// No description provided for @price.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость'**
  String get price;

  /// No description provided for @organizer.
  ///
  /// In ru, this message translates to:
  /// **'Организатор'**
  String get organizer;

  /// No description provided for @players.
  ///
  /// In ru, this message translates to:
  /// **'Игроки'**
  String get players;

  /// No description provided for @leaveGame.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из игры'**
  String get leaveGame;

  /// No description provided for @sendRequest.
  ///
  /// In ru, this message translates to:
  /// **'Подать заявку'**
  String get sendRequest;

  /// No description provided for @requestSent.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отправлена, ждём ответа организатора'**
  String get requestSent;

  /// No description provided for @game.
  ///
  /// In ru, this message translates to:
  /// **'Игра'**
  String get game;

  /// No description provided for @joinGame.
  ///
  /// In ru, this message translates to:
  /// **'Присоединиться к игре'**
  String get joinGame;

  /// No description provided for @leaveGameQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из игры?'**
  String get leaveGameQuestion;

  /// No description provided for @leaveGameMessage.
  ///
  /// In ru, this message translates to:
  /// **'{venue}, {date} · {time}. Место вернётся в игру, и его сможет занять кто-то другой.'**
  String leaveGameMessage(String venue, String date, String time);

  /// No description provided for @leaveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get leaveConfirm;

  /// No description provided for @stay.
  ///
  /// In ru, this message translates to:
  /// **'Остаться'**
  String get stay;

  /// No description provided for @leftGame.
  ///
  /// In ru, this message translates to:
  /// **'Вы вышли из игры'**
  String get leftGame;

  /// No description provided for @wasNotInGame.
  ///
  /// In ru, this message translates to:
  /// **'Вас не было в этой игре'**
  String get wasNotInGame;

  /// No description provided for @evening.
  ///
  /// In ru, this message translates to:
  /// **'Вечер'**
  String get evening;

  /// No description provided for @anyTime.
  ///
  /// In ru, this message translates to:
  /// **'В любое время'**
  String get anyTime;

  /// No description provided for @rating.
  ///
  /// In ru, this message translates to:
  /// **'Рейтинг {value}'**
  String rating(String value);

  /// No description provided for @freeSlot.
  ///
  /// In ru, this message translates to:
  /// **'Свободно'**
  String get freeSlot;

  /// No description provided for @openGame.
  ///
  /// In ru, this message translates to:
  /// **'Открытая игра'**
  String get openGame;

  /// No description provided for @approvalGame.
  ///
  /// In ru, this message translates to:
  /// **'Игра по одобрению'**
  String get approvalGame;

  /// No description provided for @closedGame.
  ///
  /// In ru, this message translates to:
  /// **'Закрытая игра'**
  String get closedGame;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @noFreeSlots.
  ///
  /// In ru, this message translates to:
  /// **'На эту дату свободных слотов нет'**
  String get noFreeSlots;

  /// No description provided for @errorNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с сервером. Проверьте интернет и попробуйте ещё раз.'**
  String get errorNetwork;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так на нашей стороне. Попробуйте ещё раз чуть позже.'**
  String get errorInvalidResponse;

  /// No description provided for @errorSessionExpired.
  ///
  /// In ru, this message translates to:
  /// **'Вход устарел. Войдите снова.'**
  String get errorSessionExpired;

  /// No description provided for @errorSlotTaken.
  ///
  /// In ru, this message translates to:
  /// **'Это время уже заняли. Выберите другое.'**
  String get errorSlotTaken;

  /// No description provided for @errorGameFull.
  ///
  /// In ru, this message translates to:
  /// **'В игре больше нет свободных мест.'**
  String get errorGameFull;

  /// No description provided for @errorCancelNotOrganizer.
  ///
  /// In ru, this message translates to:
  /// **'Отменить бронь может только организатор.'**
  String get errorCancelNotOrganizer;

  /// No description provided for @errorBadPhone.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте номер телефона.'**
  String get errorBadPhone;

  /// No description provided for @errorChallengeExpired.
  ///
  /// In ru, this message translates to:
  /// **'Время проверки истекло. Получите новый номер для звонка'**
  String get errorChallengeExpired;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In ru, this message translates to:
  /// **'Подождите минуту перед новой попыткой'**
  String get errorTooManyAttempts;

  /// No description provided for @errorTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Сервер долго не отвечает. Попробуйте ещё раз.'**
  String get errorTimeout;

  /// No description provided for @errorUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось. Попробуйте ещё раз.'**
  String get errorUnknown;

  /// No description provided for @bookingStatusCollecting.
  ///
  /// In ru, this message translates to:
  /// **'ожидает участников'**
  String get bookingStatusCollecting;

  /// No description provided for @bookingStatusConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'подтверждена'**
  String get bookingStatusConfirmed;

  /// No description provided for @bookingStatusCancelled.
  ///
  /// In ru, this message translates to:
  /// **'отменена'**
  String get bookingStatusCancelled;

  /// No description provided for @bookingStatusExpired.
  ///
  /// In ru, this message translates to:
  /// **'истекла'**
  String get bookingStatusExpired;

  /// No description provided for @bookingStatusCollectingPaid.
  ///
  /// In ru, this message translates to:
  /// **'оплатили {paid} из {total}'**
  String bookingStatusCollectingPaid(int paid, int total);

  /// No description provided for @collectSharesBy.
  ///
  /// In ru, this message translates to:
  /// **'Собрать доли до {deadline}, иначе бронь снимется'**
  String collectSharesBy(String deadline);

  /// No description provided for @sharesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оплата долей'**
  String get sharesTitle;

  /// No description provided for @sharePaid.
  ///
  /// In ru, this message translates to:
  /// **'Оплачено'**
  String get sharePaid;

  /// No description provided for @paymentScreenTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оплата доли'**
  String get paymentScreenTitle;

  /// No description provided for @payYourShare.
  ///
  /// In ru, this message translates to:
  /// **'Ваша доля'**
  String get payYourShare;

  /// No description provided for @payRecipient.
  ///
  /// In ru, this message translates to:
  /// **'Получатель: {name}, {bank}'**
  String payRecipient(String name, String bank);

  /// No description provided for @payTestBanner.
  ///
  /// In ru, this message translates to:
  /// **'Тестовая оплата: счёт ещё не открыт, деньги не отправляйте.'**
  String get payTestBanner;

  /// No description provided for @payCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код доли'**
  String get payCodeLabel;

  /// No description provided for @payCodeHint.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте код в комментарий к переводу: по нему мы найдём вашу оплату.'**
  String get payCodeHint;

  /// No description provided for @payCopyCode.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать'**
  String get payCopyCode;

  /// No description provided for @payViaBank.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить через банк'**
  String get payViaBank;

  /// No description provided for @payBankFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось открыть банк. Отсканируйте QR с другого телефона.'**
  String get payBankFailed;

  /// No description provided for @payQrHint.
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте камерой телефона или в приложении банка'**
  String get payQrHint;

  /// No description provided for @payQrShow.
  ///
  /// In ru, this message translates to:
  /// **'Показать QR для другого устройства'**
  String get payQrShow;

  /// No description provided for @payQrHide.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть QR'**
  String get payQrHide;

  /// No description provided for @payIPaid.
  ///
  /// In ru, this message translates to:
  /// **'Я оплатил'**
  String get payIPaid;

  /// No description provided for @payDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Все доли нужно оплатить до {when}'**
  String payDeadline(String when);

  /// No description provided for @payIfNotCollected.
  ///
  /// In ru, this message translates to:
  /// **'Если к сроку не соберут всю сумму, бронь снимется, а ваша доля вернётся в течение 1 рабочего дня. Доплачивать за других не придётся.'**
  String get payIfNotCollected;

  /// No description provided for @payPendingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверяем оплату'**
  String get payPendingTitle;

  /// No description provided for @payPendingBody.
  ///
  /// In ru, this message translates to:
  /// **'Сверяем перевод с выпиской банка. Обычно это занимает несколько часов, днём быстрее. Когда проверим, придёт уведомление. Если не найдём перевод, скажем здесь же.'**
  String get payPendingBody;

  /// No description provided for @payPaidTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оплата получена'**
  String get payPaidTitle;

  /// No description provided for @payPaidBody.
  ///
  /// In ru, this message translates to:
  /// **'Ваша доля оплачена. Бронь подтвердится, когда оплатят все.'**
  String get payPaidBody;

  /// No description provided for @payNotFoundTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не нашли перевод'**
  String get payNotFoundTitle;

  /// No description provided for @payNotFoundBody.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте сумму и код в комментарии и нажмите «Я оплатил» ещё раз.'**
  String get payNotFoundBody;

  /// No description provided for @payAdminNote.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий: {note}'**
  String payAdminNote(String note);

  /// No description provided for @payRefundDue.
  ///
  /// In ru, this message translates to:
  /// **'Бронь отменена. Деньги вернутся в течение 1 рабочего дня.'**
  String get payRefundDue;

  /// No description provided for @payRefunded.
  ///
  /// In ru, this message translates to:
  /// **'Деньги за эту долю вернули.'**
  String get payRefunded;

  /// No description provided for @payNothing.
  ///
  /// In ru, this message translates to:
  /// **'У вас нет доли в этой брони.'**
  String get payNothing;

  /// No description provided for @payMyShare.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить свою долю · {price}'**
  String payMyShare(String price);

  /// No description provided for @payMyPlace.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить своё место · {price}'**
  String payMyPlace(String price);

  /// No description provided for @payToBooking.
  ///
  /// In ru, this message translates to:
  /// **'Открыть бронь'**
  String get payToBooking;

  /// No description provided for @bookingStatusAwaiting.
  ///
  /// In ru, this message translates to:
  /// **'проверяем оплату'**
  String get bookingStatusAwaiting;

  /// No description provided for @shareOpenSeat.
  ///
  /// In ru, this message translates to:
  /// **'Свободное место'**
  String get shareOpenSeat;

  /// No description provided for @shareStatusOpen.
  ///
  /// In ru, this message translates to:
  /// **'Свободно'**
  String get shareStatusOpen;

  /// No description provided for @shareStatusPending.
  ///
  /// In ru, this message translates to:
  /// **'Проверяем оплату'**
  String get shareStatusPending;

  /// No description provided for @shareStatusNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Не нашли оплату'**
  String get shareStatusNotFound;

  /// No description provided for @shareStatusRefundDue.
  ///
  /// In ru, this message translates to:
  /// **'Вернём деньги'**
  String get shareStatusRefundDue;

  /// No description provided for @shareStatusRefunded.
  ///
  /// In ru, this message translates to:
  /// **'Деньги вернули'**
  String get shareStatusRefunded;

  /// No description provided for @errorSharePaid.
  ///
  /// In ru, this message translates to:
  /// **'Место уже оплачено. Чтобы отказаться, напишите в поддержку: в бесплатный срок вернём всю долю, позже за вычетом расходов клуба.'**
  String get errorSharePaid;

  /// No description provided for @errorDeadlinePassed.
  ///
  /// In ru, this message translates to:
  /// **'Срок оплаты уже прошёл.'**
  String get errorDeadlinePassed;

  /// No description provided for @shareUnpaid.
  ///
  /// In ru, this message translates to:
  /// **'Ждём оплату'**
  String get shareUnpaid;

  /// No description provided for @sharesLeft.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{осталась {count} доля} few{осталось {count} доли} other{осталось {count} долей}}'**
  String sharesLeft(int count);

  /// No description provided for @sharesAllPaid.
  ///
  /// In ru, this message translates to:
  /// **'все доли оплачены'**
  String get sharesAllPaid;

  /// No description provided for @player.
  ///
  /// In ru, this message translates to:
  /// **'Игрок'**
  String get player;

  /// No description provided for @playerOrganizer.
  ///
  /// In ru, this message translates to:
  /// **'Организатор'**
  String get playerOrganizer;

  /// No description provided for @playerGames.
  ///
  /// In ru, this message translates to:
  /// **'Игры этого участника'**
  String get playerGames;

  /// No description provided for @playerNoGames.
  ///
  /// In ru, this message translates to:
  /// **'Других игр этого участника здесь нет'**
  String get playerNoGames;

  /// No description provided for @playerPending.
  ///
  /// In ru, this message translates to:
  /// **'ждёт одобрения'**
  String get playerPending;

  /// Заголовок ряда категорий на ярком главном экране
  ///
  /// In ru, this message translates to:
  /// **'Виды спорта'**
  String get sportsSection;

  /// Подпись над календарём на ярком главном экране
  ///
  /// In ru, this message translates to:
  /// **'Когда играете'**
  String get whenToPlay;

  /// Сколько игр в выбранный день
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} игра} few{{count} игры} other{{count} игр}}'**
  String gamesCount(int count);

  /// Заголовок ряда площадок с выбранной датой
  ///
  /// In ru, this message translates to:
  /// **'Свободно {date}'**
  String freeOnDate(String date);

  /// Сколько слотов свободно у площадки в выбранный день
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} слот} few{{count} слота} other{{count} слотов}}'**
  String slotsFree(int count);

  /// Подпись на карточке игры, когда свободных мест не осталось
  ///
  /// In ru, this message translates to:
  /// **'мест нет'**
  String get gameFull;

  /// Сколько осталось до начала игры, когда больше часа
  ///
  /// In ru, this message translates to:
  /// **'через {hours} ч {minutes} мин'**
  String startsInHours(int hours, int minutes);

  /// Сколько осталось до начала игры, когда меньше часа
  ///
  /// In ru, this message translates to:
  /// **'через {count, plural, one{{count} минуту} few{{count} минуты} other{{count} минут}}'**
  String startsInMinutes(int count);

  /// Метка на картинке игры: время уже написано строкой ниже
  ///
  /// In ru, this message translates to:
  /// **'завтра'**
  String get startsTomorrowShort;

  /// Подпись под ценой в карточке игры
  ///
  /// In ru, this message translates to:
  /// **'с человека'**
  String get perPersonShort;

  /// Игра начинается завтра
  ///
  /// In ru, this message translates to:
  /// **'завтра в {time}'**
  String startsTomorrow(String time);

  /// Игра уже началась
  ///
  /// In ru, this message translates to:
  /// **'идёт сейчас'**
  String get gameRunning;

  /// Примерное время пешком до площадки
  ///
  /// In ru, this message translates to:
  /// **'{count} мин пешком'**
  String walkMinutes(int count);

  /// Рейтинг и число отзывов
  ///
  /// In ru, this message translates to:
  /// **'{rating} · {count, plural, one{{count} отзыв} few{{count} отзыва} other{{count} отзывов}}'**
  String ratingWithReviews(String rating, int count);

  /// Сколько часов свободно у площадки в выбранный день
  ///
  /// In ru, this message translates to:
  /// **'Свободно {count, plural, one{{count} час} few{{count} часа} other{{count} часов}}'**
  String freeHoursToday(int count);

  /// Кнопка на главной и заголовок экрана с бронями
  ///
  /// In ru, this message translates to:
  /// **'Мои брони'**
  String get myBookings;

  /// Кнопка на главной и заголовок экрана с играми игрока
  ///
  /// In ru, this message translates to:
  /// **'Мои игры'**
  String get myGames;

  /// Пустой экран «Мои игры»
  ///
  /// In ru, this message translates to:
  /// **'Вы пока не вступили ни в одну игру'**
  String get noMyGames;

  /// Сколько у игрока броней
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} бронь} few{{count} брони} other{{count} броней}}'**
  String bookingsCount(int count);

  /// Сколько игроков набрано из нужного
  ///
  /// In ru, this message translates to:
  /// **'{taken} из {capacity}'**
  String playersOfCapacity(int taken, int capacity);

  /// Строка «Уровень» в карточке игры
  ///
  /// In ru, this message translates to:
  /// **'Уровень'**
  String get gameLevel;

  /// Строка «Формат» в карточке игры
  ///
  /// In ru, this message translates to:
  /// **'Формат'**
  String get gameFormat;

  /// No description provided for @callToSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Позвоните для входа'**
  String get callToSignIn;

  /// No description provided for @callFromPhone.
  ///
  /// In ru, this message translates to:
  /// **'Позвоните с вашего номера {phone} на номер ниже. Если у вас две SIM-карты, выберите нужную.'**
  String callFromPhone(String phone);

  /// No description provided for @callInstructions.
  ///
  /// In ru, this message translates to:
  /// **'Звонок бесплатный и автоматически сбросится. После звонка вернитесь в приложение, и вход произойдёт автоматически.'**
  String get callInstructions;

  /// No description provided for @callPhone.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get callPhone;

  /// No description provided for @copyPhoneNumber.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать номер'**
  String get copyPhoneNumber;

  /// No description provided for @phoneCopied.
  ///
  /// In ru, this message translates to:
  /// **'Номер скопирован'**
  String get phoneCopied;

  /// No description provided for @waitingForCall.
  ///
  /// In ru, this message translates to:
  /// **'Ждём ваш звонок'**
  String get waitingForCall;

  /// No description provided for @callConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Номер подтверждён'**
  String get callConfirmed;

  /// No description provided for @callExpiresIn.
  ///
  /// In ru, this message translates to:
  /// **'Осталось времени: {time}'**
  String callExpiresIn(String time);

  /// No description provided for @checkCall.
  ///
  /// In ru, this message translates to:
  /// **'Я позвонил, проверить'**
  String get checkCall;

  /// No description provided for @restartCall.
  ///
  /// In ru, this message translates to:
  /// **'Получить новый номер'**
  String get restartCall;

  /// No description provided for @changePhone.
  ///
  /// In ru, this message translates to:
  /// **'Изменить свой номер'**
  String get changePhone;

  /// No description provided for @dialerUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть приложение для звонков. Наберите указанный номер вручную с вашего телефона.'**
  String get dialerUnavailable;

  /// No description provided for @bookingStateCollectingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Собираем оплату'**
  String get bookingStateCollectingTitle;

  /// No description provided for @bookingStateCollectingBody.
  ///
  /// In ru, this message translates to:
  /// **'Все доли нужно оплатить до {when}. Если не успеть, бронь снимется, а деньги вернутся в течение 1 рабочего дня.'**
  String bookingStateCollectingBody(String when);

  /// No description provided for @bookingStateAwaitingBody.
  ///
  /// In ru, this message translates to:
  /// **'Сверяем переводы с выпиской банка. Бронь подтвердится, когда найдём все.'**
  String get bookingStateAwaitingBody;

  /// No description provided for @bookingStateConfirmedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бронь подтверждена'**
  String get bookingStateConfirmedTitle;

  /// No description provided for @bookingStateConfirmedBody.
  ///
  /// In ru, this message translates to:
  /// **'Время за вами: {when}.'**
  String bookingStateConfirmedBody(String when);

  /// No description provided for @bookingStateExpiredTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не собрали вовремя'**
  String get bookingStateExpiredTitle;

  /// No description provided for @bookingStateExpiredBody.
  ///
  /// In ru, this message translates to:
  /// **'Доли не оплатили до срока, поэтому бронь снята.'**
  String get bookingStateExpiredBody;

  /// No description provided for @bookingStateCancelledTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бронь отменена'**
  String get bookingStateCancelledTitle;

  /// No description provided for @bookingStateRefundDue.
  ///
  /// In ru, this message translates to:
  /// **'Деньги вернём в течение 1 рабочего дня.'**
  String get bookingStateRefundDue;

  /// No description provided for @bookingStateRefunded.
  ///
  /// In ru, this message translates to:
  /// **'Деньги вернули.'**
  String get bookingStateRefunded;

  /// No description provided for @bookingStateNoMoney.
  ///
  /// In ru, this message translates to:
  /// **'Оплат не было, возвращать нечего.'**
  String get bookingStateNoMoney;

  /// No description provided for @takeShareButton.
  ///
  /// In ru, this message translates to:
  /// **'Занять место · {price}'**
  String takeShareButton(String price);

  /// No description provided for @takeShareNoPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Свободных мест в этой брони нет.'**
  String get takeShareNoPlaces;

  /// No description provided for @takeShareClosed.
  ///
  /// In ru, this message translates to:
  /// **'Места в этой брони больше не раздают.'**
  String get takeShareClosed;

  /// No description provided for @joinGamePaid.
  ///
  /// In ru, this message translates to:
  /// **'Присоединиться · {price}'**
  String joinGamePaid(String price);

  /// No description provided for @adminPaymentsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оплаты'**
  String get adminPaymentsTitle;

  /// No description provided for @adminPaymentsMenu.
  ///
  /// In ru, this message translates to:
  /// **'Проверить переводы и вернуть деньги'**
  String get adminPaymentsMenu;

  /// No description provided for @adminTabCheck.
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get adminTabCheck;

  /// No description provided for @adminTabRefund.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть'**
  String get adminTabRefund;

  /// No description provided for @adminEmptyCheck.
  ///
  /// In ru, this message translates to:
  /// **'Проверять нечего: все «Я оплатил» разобраны.'**
  String get adminEmptyCheck;

  /// No description provided for @adminEmptyRefund.
  ///
  /// In ru, this message translates to:
  /// **'Возвращать никому не нужно.'**
  String get adminEmptyRefund;

  /// No description provided for @adminPayer.
  ///
  /// In ru, this message translates to:
  /// **'В банке: {name}'**
  String adminPayer(String name);

  /// No description provided for @adminClaimed.
  ///
  /// In ru, this message translates to:
  /// **'Нажал «Я оплатил»: {when}'**
  String adminClaimed(String when);

  /// No description provided for @adminDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Срок сбора: {when}'**
  String adminDeadline(String when);

  /// No description provided for @adminGameAt.
  ///
  /// In ru, this message translates to:
  /// **'{venue} · {when}'**
  String adminGameAt(String venue, String when);

  /// No description provided for @adminFound.
  ///
  /// In ru, this message translates to:
  /// **'Нашёл перевод'**
  String get adminFound;

  /// No description provided for @adminNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Не нашёл'**
  String get adminNotFound;

  /// No description provided for @adminRefunded.
  ///
  /// In ru, this message translates to:
  /// **'Деньги вернул'**
  String get adminRefunded;

  /// No description provided for @adminConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить оплату?'**
  String get adminConfirmTitle;

  /// No description provided for @adminConfirmMessage.
  ///
  /// In ru, this message translates to:
  /// **'{name}, {amount}, код {code}. Доля станет оплаченной.'**
  String adminConfirmMessage(String name, String amount, String code);

  /// No description provided for @adminRejectTitle.
  ///
  /// In ru, this message translates to:
  /// **'Почему не нашли перевод?'**
  String get adminRejectTitle;

  /// No description provided for @adminRejectHint.
  ///
  /// In ru, this message translates to:
  /// **'Причину увидит игрок на экране оплаты.'**
  String get adminRejectHint;

  /// No description provided for @adminRejectAmount.
  ///
  /// In ru, this message translates to:
  /// **'Сумма не совпадает'**
  String get adminRejectAmount;

  /// No description provided for @adminRejectCode.
  ///
  /// In ru, this message translates to:
  /// **'Нет кода в комментарии'**
  String get adminRejectCode;

  /// No description provided for @adminRejectMissing.
  ///
  /// In ru, this message translates to:
  /// **'Перевода нет в выписке'**
  String get adminRejectMissing;

  /// No description provided for @adminRefundTitle.
  ///
  /// In ru, this message translates to:
  /// **'Деньги вернули?'**
  String get adminRefundTitle;

  /// No description provided for @adminRefundMessage.
  ///
  /// In ru, this message translates to:
  /// **'{name}, {amount}. Сначала верните возвратом по операции СБП в банке, потом отметьте здесь.'**
  String adminRefundMessage(String name, String amount);

  /// No description provided for @adminMarked.
  ///
  /// In ru, this message translates to:
  /// **'Отмечено'**
  String get adminMarked;

  /// No description provided for @adminPhoneCopied.
  ///
  /// In ru, this message translates to:
  /// **'Номер скопирован'**
  String get adminPhoneCopied;

  /// No description provided for @adminOnly.
  ///
  /// In ru, this message translates to:
  /// **'Этот раздел только для администратора оплат.'**
  String get adminOnly;

  /// No description provided for @adminOnlyHint.
  ///
  /// In ru, this message translates to:
  /// **'Здесь владелец сервиса проверяет переводы и возвращает деньги.'**
  String get adminOnlyHint;

  /// No description provided for @adminEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Всё разобрано'**
  String get adminEmptyTitle;

  /// No description provided for @bookingStateYouDidNotPay.
  ///
  /// In ru, this message translates to:
  /// **'Вы не платили за это место, возвращать нечего.'**
  String get bookingStateYouDidNotPay;

  /// No description provided for @bookAgain.
  ///
  /// In ru, this message translates to:
  /// **'Забронировать заново'**
  String get bookAgain;

  /// No description provided for @deleteAccount.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт'**
  String get deleteAccount;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In ru, this message translates to:
  /// **'Имя, телефон и почта удалятся. Неоплаченные места в будущих бронях освободятся, а деньги за оплаченные вернём в течение 1 рабочего дня. Отменить удаление нельзя.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить навсегда'**
  String get deleteAccountConfirm;

  /// No description provided for @mapFailed.
  ///
  /// In ru, this message translates to:
  /// **'Карта не загрузилась. Список клубов ниже работает.'**
  String get mapFailed;

  /// No description provided for @loadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить данные. Проверьте интернет.'**
  String get loadFailed;

  /// No description provided for @requestWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отправлена'**
  String get requestWaiting;

  /// No description provided for @withdrawRequest.
  ///
  /// In ru, this message translates to:
  /// **'Отозвать заявку'**
  String get withdrawRequest;

  /// No description provided for @withdrawRequestQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Отозвать заявку?'**
  String get withdrawRequestQuestion;

  /// No description provided for @withdrawRequestMessage.
  ///
  /// In ru, this message translates to:
  /// **'Организатор её больше не увидит. Подать заявку снова можно в любой момент, пока есть места.'**
  String get withdrawRequestMessage;

  /// No description provided for @withdrawConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Отозвать'**
  String get withdrawConfirm;

  /// No description provided for @keepRequest.
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get keepRequest;

  /// No description provided for @requestWithdrawn.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отозвана'**
  String get requestWithdrawn;

  /// No description provided for @gameRequests.
  ///
  /// In ru, this message translates to:
  /// **'Заявки'**
  String get gameRequests;

  /// No description provided for @requestApprove.
  ///
  /// In ru, this message translates to:
  /// **'Принять'**
  String get requestApprove;

  /// No description provided for @requestReject.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get requestReject;

  /// No description provided for @requestApproved.
  ///
  /// In ru, this message translates to:
  /// **'Игрок принят в игру'**
  String get requestApproved;

  /// No description provided for @requestRejected.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отклонена'**
  String get requestRejected;

  /// No description provided for @gamesOnDate.
  ///
  /// In ru, this message translates to:
  /// **'Игры {date}'**
  String gamesOnDate(String date);

  /// No description provided for @cancelGame.
  ///
  /// In ru, this message translates to:
  /// **'Отменить игру'**
  String get cancelGame;

  /// No description provided for @cancelGameQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Отменить игру?'**
  String get cancelGameQuestion;

  /// No description provided for @cancelGameMessage.
  ///
  /// In ru, this message translates to:
  /// **'{venue}, {date}, {time}. Бронь под игрой отменится, игроки получат уведомление и деньги полностью в течение 1 рабочего дня. Если бронь уже подтверждена и бесплатный срок прошёл, из вашей доли удержат расходы клуба.'**
  String cancelGameMessage(String venue, String date, String time);

  /// No description provided for @gameCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Игра отменена'**
  String get gameCancelled;

  /// No description provided for @keepGame.
  ///
  /// In ru, this message translates to:
  /// **'Не отменять'**
  String get keepGame;

  /// No description provided for @clubDashboardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет клуба'**
  String get clubDashboardTitle;

  /// No description provided for @refresh.
  ///
  /// In ru, this message translates to:
  /// **'Обновить'**
  String get refresh;

  /// No description provided for @clubDeletedReloadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Удаление выполнено, но обновить кабинет не удалось.'**
  String get clubDeletedReloadFailed;

  /// No description provided for @clubLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить кабинет клуба.'**
  String get clubLoadFailed;

  /// No description provided for @deleteClubQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Удалить клуб «{name}»?'**
  String deleteClubQuestion(String name);

  /// No description provided for @deleteVenueQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Удалить площадку «{name}»?'**
  String deleteVenueQuestion(String name);

  /// No description provided for @deleteClubBody.
  ///
  /// In ru, this message translates to:
  /// **'Клуб и все его площадки исчезнут с карты. Опубликованное расписание будет скрыто. История бронирований сохранится. Аккаунт клуба останется.'**
  String get deleteClubBody;

  /// No description provided for @deleteVenueBody.
  ///
  /// In ru, this message translates to:
  /// **'Площадка и её расписание больше не будут доступны для новых бронирований. История бронирований сохранится.'**
  String get deleteVenueBody;

  /// No description provided for @deleteAction.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteAction;

  /// No description provided for @clubDeleteBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя удалить клуб: есть предстоящие бронирования, игры или временные блокировки. Дождитесь их завершения.'**
  String get clubDeleteBlocked;

  /// No description provided for @venueDeleteBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя удалить площадку: есть предстоящие бронирования, игры или временные блокировки. Дождитесь их завершения.'**
  String get venueDeleteBlocked;

  /// No description provided for @clubDeleteFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось удалить клуб. Попробуйте ещё раз.'**
  String get clubDeleteFailed;

  /// No description provided for @venueDeleteFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось удалить площадку. Попробуйте ещё раз.'**
  String get venueDeleteFailed;

  /// No description provided for @clubOnMapTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваш клуб на карте'**
  String get clubOnMapTitle;

  /// No description provided for @clubOnMapBody.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте клуб и его площадки, затем опубликуйте свободное время. Игроки увидят их на карте и смогут бронировать.'**
  String get clubOnMapBody;

  /// No description provided for @clubStartTitle.
  ///
  /// In ru, this message translates to:
  /// **'Начнём с адреса'**
  String get clubStartTitle;

  /// No description provided for @clubStartBody.
  ///
  /// In ru, this message translates to:
  /// **'Укажите название, адрес и отметьте клуб на карте'**
  String get clubStartBody;

  /// No description provided for @addClub.
  ///
  /// In ru, this message translates to:
  /// **'Добавить клуб'**
  String get addClub;

  /// No description provided for @clubPicker.
  ///
  /// In ru, this message translates to:
  /// **'Клуб'**
  String get clubPicker;

  /// No description provided for @editClub.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать клуб'**
  String get editClub;

  /// No description provided for @deleteClub.
  ///
  /// In ru, this message translates to:
  /// **'Удалить клуб'**
  String get deleteClub;

  /// No description provided for @clubNeedsVenue.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы появиться в поиске, добавьте первую площадку'**
  String get clubNeedsVenue;

  /// No description provided for @clubVisible.
  ///
  /// In ru, this message translates to:
  /// **'Клуб на карте, игроки могут бронировать'**
  String get clubVisible;

  /// No description provided for @clubVenuesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Спортивные площадки'**
  String get clubVenuesTitle;

  /// No description provided for @clubVenuesBody.
  ///
  /// In ru, this message translates to:
  /// **'У каждого корта, зала или поля своё расписание'**
  String get clubVenuesBody;

  /// No description provided for @editVenue.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать площадку'**
  String get editVenue;

  /// No description provided for @deleteVenue.
  ///
  /// In ru, this message translates to:
  /// **'Удалить площадку'**
  String get deleteVenue;

  /// No description provided for @venuePriceCapacity.
  ///
  /// In ru, this message translates to:
  /// **'{price}/час · до {count, plural, one{{count} игрока} other{{count} игроков}}'**
  String venuePriceCapacity(String price, int count);

  /// No description provided for @venueSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Расписание и свободное время'**
  String get venueSchedule;

  /// No description provided for @addVenue.
  ///
  /// In ru, this message translates to:
  /// **'Добавить площадку'**
  String get addVenue;

  /// No description provided for @addAnotherClub.
  ///
  /// In ru, this message translates to:
  /// **'Добавить ещё один клуб'**
  String get addAnotherClub;

  /// No description provided for @clubSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить клуб. Попробуйте ещё раз.'**
  String get clubSaveFailed;

  /// No description provided for @newClub.
  ///
  /// In ru, this message translates to:
  /// **'Новый клуб'**
  String get newClub;

  /// No description provided for @clubNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название клуба'**
  String get clubNameLabel;

  /// No description provided for @clubAddressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get clubAddressLabel;

  /// No description provided for @clubAddressHint.
  ///
  /// In ru, this message translates to:
  /// **'Москва, улица и номер дома'**
  String get clubAddressHint;

  /// No description provided for @pickOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Указать на карте'**
  String get pickOnMap;

  /// No description provided for @changeMapPoint.
  ///
  /// In ru, this message translates to:
  /// **'Изменить точку на карте'**
  String get changeMapPoint;

  /// No description provided for @clubLocationMissing.
  ///
  /// In ru, this message translates to:
  /// **'Отметьте расположение клуба на карте'**
  String get clubLocationMissing;

  /// No description provided for @clubLocationHint.
  ///
  /// In ru, this message translates to:
  /// **'Игроки увидят клуб в этой точке'**
  String get clubLocationHint;

  /// No description provided for @clubAboutLabel.
  ///
  /// In ru, this message translates to:
  /// **'О клубе (необязательно)'**
  String get clubAboutLabel;

  /// No description provided for @saveClub.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить клуб'**
  String get saveClub;

  /// No description provided for @clubLocationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Расположение клуба'**
  String get clubLocationTitle;

  /// No description provided for @clubLocationBody.
  ///
  /// In ru, this message translates to:
  /// **'Приблизьте карту и нажмите на место, где находится вход в клуб'**
  String get clubLocationBody;

  /// No description provided for @confirmLocation.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить расположение'**
  String get confirmLocation;

  /// No description provided for @venueSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить площадку. Попробуйте ещё раз.'**
  String get venueSaveFailed;

  /// No description provided for @newVenue.
  ///
  /// In ru, this message translates to:
  /// **'Новая площадка'**
  String get newVenue;

  /// No description provided for @venueNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название площадки'**
  String get venueNameLabel;

  /// No description provided for @venueNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, теннисный корт №1'**
  String get venueNameHint;

  /// No description provided for @venueSportsMissing.
  ///
  /// In ru, this message translates to:
  /// **'Выберите хотя бы один вид спорта'**
  String get venueSportsMissing;

  /// No description provided for @playersFrom.
  ///
  /// In ru, this message translates to:
  /// **'Игроков от'**
  String get playersFrom;

  /// No description provided for @playersTo.
  ///
  /// In ru, this message translates to:
  /// **'Игроков до'**
  String get playersTo;

  /// No description provided for @lessThanMin.
  ///
  /// In ru, this message translates to:
  /// **'Меньше минимума'**
  String get lessThanMin;

  /// No description provided for @venueAboutLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание (необязательно)'**
  String get venueAboutLabel;

  /// No description provided for @venueAboutHint.
  ///
  /// In ru, this message translates to:
  /// **'Покрытие, оборудование и другие особенности'**
  String get venueAboutHint;

  /// No description provided for @saveVenue.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить площадку'**
  String get saveVenue;

  /// No description provided for @scheduleLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить расписание.'**
  String get scheduleLoadFailed;

  /// No description provided for @unpublishQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Снять время с публикации?'**
  String get unpublishQuestion;

  /// No description provided for @unpublishBody.
  ///
  /// In ru, this message translates to:
  /// **'Этот промежуток больше не будет доступен для бронирования. Если на него уже есть бронь, снять публикацию не получится.'**
  String get unpublishBody;

  /// No description provided for @keepPublished.
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get keepPublished;

  /// No description provided for @unpublish.
  ///
  /// In ru, this message translates to:
  /// **'Снять с публикации'**
  String get unpublish;

  /// No description provided for @unpublishBlocked.
  ///
  /// In ru, this message translates to:
  /// **'На это время есть бронь или временная блокировка. Снять публикацию сейчас нельзя.'**
  String get unpublishBlocked;

  /// No description provided for @unpublishFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось снять публикацию. Попробуйте ещё раз.'**
  String get unpublishFailed;

  /// No description provided for @venueScheduleTitle.
  ///
  /// In ru, this message translates to:
  /// **'Расписание площадки'**
  String get venueScheduleTitle;

  /// No description provided for @publishFreeTime.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать свободное время'**
  String get publishFreeTime;

  /// No description provided for @scheduleBody.
  ///
  /// In ru, this message translates to:
  /// **'Публикуйте только время, когда площадка свободна. Внутри этих промежутков игроки выбирают время и длительность бронирования.'**
  String get scheduleBody;

  /// No description provided for @moscowTime.
  ///
  /// In ru, this message translates to:
  /// **'Московское время (UTC+3)'**
  String get moscowTime;

  /// No description provided for @scheduleEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Свободное время пока не опубликовано. Добавьте первый промежуток, чтобы открыть бронирование.'**
  String get scheduleEmpty;

  /// No description provided for @endBeforeStart.
  ///
  /// In ru, this message translates to:
  /// **'Окончание должно быть позже начала'**
  String get endBeforeStart;

  /// No description provided for @windowTooShort.
  ///
  /// In ru, this message translates to:
  /// **'Промежуток должен быть не короче 1 часа'**
  String get windowTooShort;

  /// No description provided for @pickFutureTime.
  ///
  /// In ru, this message translates to:
  /// **'Выберите время в будущем'**
  String get pickFutureTime;

  /// No description provided for @windowOverlaps.
  ///
  /// In ru, this message translates to:
  /// **'Это время пересекается с уже опубликованным промежутком. Выберите другое время.'**
  String get windowOverlaps;

  /// No description provided for @publishFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось опубликовать время. Попробуйте ещё раз.'**
  String get publishFailed;

  /// No description provided for @freeTimeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Свободное время'**
  String get freeTimeTitle;

  /// No description provided for @venueBookAnHour.
  ///
  /// In ru, this message translates to:
  /// **'Выберите время'**
  String get venueBookAnHour;

  /// Последняя плитка в часах на странице клуба: открывает бронь со всеми часами дня
  ///
  /// In ru, this message translates to:
  /// **'Ещё {count, plural, one{{count} час} few{{count} часа} other{{count} часов}}'**
  String venueMoreHours(int count);

  /// Условие отмены на странице клуба, под свободными часами
  ///
  /// In ru, this message translates to:
  /// **'Бесплатная отмена не позднее чем за {hours, plural, one{{hours} час} few{{hours} часа} other{{hours} часов}} до начала'**
  String venueFreeCancel(int hours);

  /// No description provided for @todayHours.
  ///
  /// In ru, this message translates to:
  /// **'сегодня {hours}'**
  String todayHours(String hours);

  /// No description provided for @clubLogoutMessage.
  ///
  /// In ru, this message translates to:
  /// **'Клуб и расписание останутся на месте. Чтобы вернуться, войдите снова по логину клуба.'**
  String get clubLogoutMessage;

  /// No description provided for @copied.
  ///
  /// In ru, this message translates to:
  /// **'Скопировано'**
  String get copied;

  /// No description provided for @placesLeft.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Осталось {count} место} few{Осталось {count} места} other{Осталось {count} мест}}'**
  String placesLeft(int count);

  /// No description provided for @freeTimeBody.
  ///
  /// In ru, this message translates to:
  /// **'Выберите день и время, когда площадка свободна. Можно сразу повторить на другие дни недели.'**
  String get freeTimeBody;

  /// No description provided for @windowStart.
  ///
  /// In ru, this message translates to:
  /// **'Начало'**
  String get windowStart;

  /// No description provided for @windowEnd.
  ///
  /// In ru, this message translates to:
  /// **'Окончание'**
  String get windowEnd;

  /// No description provided for @freeTimeNote.
  ///
  /// In ru, this message translates to:
  /// **'Московское время (UTC+3). Шаг 30 минут.'**
  String get freeTimeNote;

  /// No description provided for @publish.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать'**
  String get publish;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @deleting.
  ///
  /// In ru, this message translates to:
  /// **'Удаляем'**
  String get deleting;

  /// No description provided for @fieldRequired.
  ///
  /// In ru, this message translates to:
  /// **'Заполните это поле'**
  String get fieldRequired;

  /// No description provided for @fieldMinLength.
  ///
  /// In ru, this message translates to:
  /// **'Минимум {count, plural, one{{count} символ} few{{count} символа} other{{count} символов}}'**
  String fieldMinLength(int count);

  /// No description provided for @wholeNumberFromOne.
  ///
  /// In ru, this message translates to:
  /// **'Введите целое число от 1'**
  String get wholeNumberFromOne;

  /// No description provided for @notMoreThan.
  ///
  /// In ru, this message translates to:
  /// **'Не больше {max}'**
  String notMoreThan(int max);

  /// No description provided for @sessionEnded.
  ///
  /// In ru, this message translates to:
  /// **'Сессия завершилась. Войдите в аккаунт снова.'**
  String get sessionEnded;

  /// No description provided for @noClubAccess.
  ///
  /// In ru, this message translates to:
  /// **'У этого аккаунта нет доступа к клубу'**
  String get noClubAccess;

  /// No description provided for @checkFields.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте заполненные поля и попробуйте ещё раз'**
  String get checkFields;

  /// No description provided for @checkConnection.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте подключение к интернету.'**
  String get checkConnection;

  /// No description provided for @surfaceAsphalt.
  ///
  /// In ru, this message translates to:
  /// **'Асфальт'**
  String get surfaceAsphalt;

  /// No description provided for @surfaceRubber.
  ///
  /// In ru, this message translates to:
  /// **'Резиновое покрытие'**
  String get surfaceRubber;

  /// No description provided for @surfaceArtificialGrass.
  ///
  /// In ru, this message translates to:
  /// **'Искусственная трава'**
  String get surfaceArtificialGrass;

  /// No description provided for @surfaceGrass.
  ///
  /// In ru, this message translates to:
  /// **'Газон'**
  String get surfaceGrass;

  /// No description provided for @surfaceSand.
  ///
  /// In ru, this message translates to:
  /// **'Песок'**
  String get surfaceSand;

  /// No description provided for @surfaceOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get surfaceOther;

  /// No description provided for @surfaceUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Не указано'**
  String get surfaceUnknown;

  /// No description provided for @submissionPending.
  ///
  /// In ru, this message translates to:
  /// **'На модерации'**
  String get submissionPending;

  /// No description provided for @submissionApproved.
  ///
  /// In ru, this message translates to:
  /// **'Одобрено · на карте'**
  String get submissionApproved;

  /// No description provided for @submissionRejected.
  ///
  /// In ru, this message translates to:
  /// **'Отклонено'**
  String get submissionRejected;

  /// No description provided for @showOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Посмотреть на карте'**
  String get showOnMap;

  /// No description provided for @surfaceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Покрытие'**
  String get surfaceLabel;

  /// No description provided for @lightingLabel.
  ///
  /// In ru, this message translates to:
  /// **'Освещение'**
  String get lightingLabel;

  /// No description provided for @lightingYes.
  ///
  /// In ru, this message translates to:
  /// **'Есть'**
  String get lightingYes;

  /// No description provided for @lightingNo.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get lightingNo;

  /// No description provided for @accessLabel.
  ///
  /// In ru, this message translates to:
  /// **'Доступ'**
  String get accessLabel;

  /// No description provided for @publicAccessValue.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатно, без бронирования'**
  String get publicAccessValue;

  /// No description provided for @submittedOn.
  ///
  /// In ru, this message translates to:
  /// **'Отправлено {date}'**
  String submittedOn(String date);

  /// No description provided for @publicVenueTag.
  ///
  /// In ru, this message translates to:
  /// **'Общественная'**
  String get publicVenueTag;

  /// No description provided for @freeOfCharge.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатно'**
  String get freeOfCharge;

  /// No description provided for @publicVenues.
  ///
  /// In ru, this message translates to:
  /// **'Общественные площадки'**
  String get publicVenues;

  /// No description provided for @publicVenuesHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавить площадку и проверить свои заявки'**
  String get publicVenuesHint;

  /// No description provided for @mySubmissionsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои заявки на площадки'**
  String get mySubmissionsTitle;

  /// No description provided for @submissionsLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить заявки'**
  String get submissionsLoadFailed;

  /// No description provided for @submissionNeedsServer.
  ///
  /// In ru, this message translates to:
  /// **'Для отправки заявки нужно подключение к серверу'**
  String get submissionNeedsServer;

  /// No description provided for @submissionSent.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отправлена на модерацию. После одобрения площадка появится на карте.'**
  String get submissionSent;

  /// No description provided for @addPublicVenueLong.
  ///
  /// In ru, this message translates to:
  /// **'Добавить общественную площадку'**
  String get addPublicVenueLong;

  /// No description provided for @publicVenueIntro.
  ///
  /// In ru, this message translates to:
  /// **'Предложите бесплатную площадку во дворе, парке или другом общественном месте. Модератор проверит данные перед публикацией.'**
  String get publicVenueIntro;

  /// No description provided for @noSubmissionsYet.
  ///
  /// In ru, this message translates to:
  /// **'Вы пока не отправляли заявки'**
  String get noSubmissionsYet;

  /// No description provided for @submissionCheckData.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте данные площадки и выбранные виды спорта'**
  String get submissionCheckData;

  /// No description provided for @submissionSendFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить заявку. Данные сохранены в форме, попробуйте ещё раз.'**
  String get submissionSendFailed;

  /// No description provided for @publicVenueTitle.
  ///
  /// In ru, this message translates to:
  /// **'Общественная площадка'**
  String get publicVenueTitle;

  /// No description provided for @publicVenueFormIntro.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте бесплатную общественную площадку в Москве. Она появится на карте после проверки модератором.'**
  String get publicVenueFormIntro;

  /// No description provided for @enterVenueName.
  ///
  /// In ru, this message translates to:
  /// **'Введите название (минимум 2 символа)'**
  String get enterVenueName;

  /// No description provided for @enterAddress.
  ///
  /// In ru, this message translates to:
  /// **'Введите адрес'**
  String get enterAddress;

  /// No description provided for @markVenueOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Отметьте площадку на карте'**
  String get markVenueOnMap;

  /// No description provided for @sportsUpToSix.
  ///
  /// In ru, this message translates to:
  /// **'Виды спорта (до 6)'**
  String get sportsUpToSix;

  /// No description provided for @pickSurface.
  ///
  /// In ru, this message translates to:
  /// **'Выберите покрытие'**
  String get pickSurface;

  /// No description provided for @hasLighting.
  ///
  /// In ru, this message translates to:
  /// **'Есть освещение'**
  String get hasLighting;

  /// No description provided for @publicVenueAbout.
  ///
  /// In ru, this message translates to:
  /// **'Описание и как пройти (необязательно)'**
  String get publicVenueAbout;

  /// No description provided for @publicVenueConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Это общественная площадка с бесплатным доступом, не принадлежащая спортивному клубу'**
  String get publicVenueConfirm;

  /// No description provided for @publicVenueConfirmMissing.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что площадка общественная и бесплатная'**
  String get publicVenueConfirmMissing;

  /// No description provided for @sendToModeration.
  ///
  /// In ru, this message translates to:
  /// **'Отправить на модерацию'**
  String get sendToModeration;

  /// No description provided for @venueLocationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Расположение площадки'**
  String get venueLocationTitle;

  /// No description provided for @venueLocationReadOnly.
  ///
  /// In ru, this message translates to:
  /// **'Расположение площадки из заявки'**
  String get venueLocationReadOnly;

  /// No description provided for @venueLocationPick.
  ///
  /// In ru, this message translates to:
  /// **'Приблизьте карту и нажмите на место, где находится площадка'**
  String get venueLocationPick;

  /// No description provided for @closeMap.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть карту'**
  String get closeMap;

  /// No description provided for @wrongLoginOrPassword.
  ///
  /// In ru, this message translates to:
  /// **'Неверный логин или пароль'**
  String get wrongLoginOrPassword;

  /// No description provided for @tooManyAttempts.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Попробуйте позже.'**
  String get tooManyAttempts;

  /// No description provided for @moderatorSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Вход для модераторов'**
  String get moderatorSignIn;

  /// No description provided for @signInFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти. Попробуйте ещё раз.'**
  String get signInFailed;

  /// No description provided for @clubSignInTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход для клубов'**
  String get clubSignInTitle;

  /// No description provided for @moderationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Модерация площадок'**
  String get moderationTitle;

  /// No description provided for @manageYourClub.
  ///
  /// In ru, this message translates to:
  /// **'Управляйте своим клубом'**
  String get manageYourClub;

  /// No description provided for @loginPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите логин и пароль, которые вам выдали'**
  String get loginPasswordHint;

  /// No description provided for @loginLabel.
  ///
  /// In ru, this message translates to:
  /// **'Логин'**
  String get loginLabel;

  /// No description provided for @enterLogin.
  ///
  /// In ru, this message translates to:
  /// **'Введите логин'**
  String get enterLogin;

  /// No description provided for @passwordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get passwordLabel;

  /// No description provided for @hidePassword.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть пароль'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In ru, this message translates to:
  /// **'Показать пароль'**
  String get showPassword;

  /// No description provided for @enterPassword.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль'**
  String get enterPassword;

  /// No description provided for @signingIn.
  ///
  /// In ru, this message translates to:
  /// **'Входим…'**
  String get signingIn;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @clubNameSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить название. Попробуйте ещё раз.'**
  String get clubNameSaveFailed;

  /// No description provided for @signOutShort.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get signOutShort;

  /// No description provided for @clubNameQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Как называется ваш клуб?'**
  String get clubNameQuestion;

  /// No description provided for @clubNameBody.
  ///
  /// In ru, this message translates to:
  /// **'Укажите название клуба. Адрес, площадки и расписание добавим в личном кабинете.'**
  String get clubNameBody;

  /// No description provided for @clubNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, Спортклуб «Арена»'**
  String get clubNameHint;

  /// No description provided for @enterClubName.
  ///
  /// In ru, this message translates to:
  /// **'Введите название клуба'**
  String get enterClubName;

  /// No description provided for @saving.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняем…'**
  String get saving;

  /// No description provided for @venueApproved.
  ///
  /// In ru, this message translates to:
  /// **'Площадка одобрена и добавлена на карту'**
  String get venueApproved;

  /// No description provided for @submissionRejectedSnack.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отклонена'**
  String get submissionRejectedSnack;

  /// No description provided for @submissionAlreadyReviewed.
  ///
  /// In ru, this message translates to:
  /// **'Заявка уже рассмотрена другим модератором'**
  String get submissionAlreadyReviewed;

  /// No description provided for @moderationQueueTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заявки на площадки'**
  String get moderationQueueTitle;

  /// No description provided for @noSubmissionsToReview.
  ///
  /// In ru, this message translates to:
  /// **'Нет заявок на модерацию'**
  String get noSubmissionsToReview;

  /// No description provided for @reviewSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить решение. Попробуйте ещё раз.'**
  String get reviewSaveFailed;

  /// No description provided for @approve.
  ///
  /// In ru, this message translates to:
  /// **'Одобрить'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get reject;

  /// No description provided for @mapClusterLabel.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} площадка} few{{count} площадки} many{{count} площадок} other{{count} площадки}}, приблизить'**
  String mapClusterLabel(int count);

  /// No description provided for @openPlacesInView.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} бесплатная площадка на карте} few{{count} бесплатные площадки на карте} many{{count} бесплатных площадок на карте} other{{count} бесплатной площадки на карте}}'**
  String openPlacesInView(int count);

  /// No description provided for @openPlacesNearestHint.
  ///
  /// In ru, this message translates to:
  /// **'Показаны ближайшие к центру карты. Сдвиньте карту, чтобы увидеть другие.'**
  String get openPlacesNearestHint;

  /// No description provided for @openDataCredit.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатные площадки: Портал открытых данных Москвы'**
  String get openDataCredit;

  /// No description provided for @restrictedPlace.
  ///
  /// In ru, this message translates to:
  /// **'На территории школы'**
  String get restrictedPlace;

  /// No description provided for @supportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get supportTitle;

  /// No description provided for @supportHint.
  ///
  /// In ru, this message translates to:
  /// **'Напишите, если что-то не работает'**
  String get supportHint;

  /// No description provided for @privacyPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Политика конфиденциальности'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyHint.
  ///
  /// In ru, this message translates to:
  /// **'Какие данные мы храним и зачем'**
  String get privacyPolicyHint;

  /// No description provided for @termsOfService.
  ///
  /// In ru, this message translates to:
  /// **'Условия сервиса'**
  String get termsOfService;

  /// No description provided for @licensesLink.
  ///
  /// In ru, this message translates to:
  /// **'Лицензии и источники данных'**
  String get licensesLink;

  /// No description provided for @acceptTerms.
  ///
  /// In ru, this message translates to:
  /// **'Принимаю условия Пользовательского соглашения'**
  String get acceptTerms;

  /// No description provided for @consentDocument.
  ///
  /// In ru, this message translates to:
  /// **'Согласие на обработку данных'**
  String get consentDocument;

  /// No description provided for @consentPublicDocument.
  ///
  /// In ru, this message translates to:
  /// **'Согласие на распространение'**
  String get consentPublicDocument;

  /// No description provided for @showMyName.
  ///
  /// In ru, this message translates to:
  /// **'Показывать моё имя и мои игры другим игрокам'**
  String get showMyName;

  /// No description provided for @showMyNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Если выключено, в играх видно только занятое место без имени'**
  String get showMyNameHint;

  /// No description provided for @seatTaken.
  ///
  /// In ru, this message translates to:
  /// **'Место занято'**
  String get seatTaken;

  /// No description provided for @phoneIncomplete.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер полностью: 10 цифр после +7'**
  String get phoneIncomplete;

  /// No description provided for @acceptTermsPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Принимаю условия '**
  String get acceptTermsPrefix;

  /// No description provided for @acceptTermsLink.
  ///
  /// In ru, this message translates to:
  /// **'Пользовательского соглашения'**
  String get acceptTermsLink;

  /// No description provided for @consentPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Даю '**
  String get consentPrefix;

  /// No description provided for @consentLink.
  ///
  /// In ru, this message translates to:
  /// **'согласие на обработку персональных данных'**
  String get consentLink;

  /// No description provided for @termsDocumentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пользовательское соглашение'**
  String get termsDocumentTitle;

  /// No description provided for @termsHint.
  ///
  /// In ru, this message translates to:
  /// **'Бронь, оплата долями, отмена и возврат'**
  String get termsHint;

  /// No description provided for @freeCancelUntil.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатная отмена: не позднее чем за {hours, plural, one{{hours} час} few{{hours} часа} other{{hours} часов}} до начала. Позже вернём долю за вычетом расходов клуба.'**
  String freeCancelUntil(int hours);

  /// No description provided for @shortCollectTitle.
  ///
  /// In ru, this message translates to:
  /// **'У друзей мало времени'**
  String get shortCollectTitle;

  /// No description provided for @shortCollectBody.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить доли нужно до {deadline}, это всего {left}. Если не соберут, бронь отменится, а деньги вернутся.'**
  String shortCollectBody(String deadline, String left);

  /// No description provided for @payWholeInstead.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить целиком · {price}'**
  String payWholeInstead(String price);

  /// No description provided for @sharesClosedHint.
  ///
  /// In ru, this message translates to:
  /// **'До начала меньше 2 часов: доли уже не собрать, только оплата целиком'**
  String get sharesClosedHint;

  /// No description provided for @freeCancelBefore.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатная отмена до {moment}. Позже вернём долю за вычетом расходов клуба.'**
  String freeCancelBefore(String moment);

  /// No description provided for @freeCancelGone.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатная отмена уже недоступна: до начала меньше {hours, plural, one{{hours} часа} few{{hours} часов} other{{hours} часов}}. При отмене вернём долю за вычетом расходов клуба.'**
  String freeCancelGone(int hours);

  /// No description provided for @hoursMinutesLeft.
  ///
  /// In ru, this message translates to:
  /// **'{hours} ч {minutes} мин'**
  String hoursMinutesLeft(int hours, int minutes);

  /// No description provided for @minutesLeft.
  ///
  /// In ru, this message translates to:
  /// **'{minutes} мин'**
  String minutesLeft(int minutes);

  /// No description provided for @clubNeedsFreeTime.
  ///
  /// In ru, this message translates to:
  /// **'Площадки добавлены, но свободного времени нет: игроки пока не могут забронировать'**
  String get clubNeedsFreeTime;

  /// No description provided for @venueNoFreeTime.
  ///
  /// In ru, this message translates to:
  /// **'Свободное время не опубликовано'**
  String get venueNoFreeTime;

  /// No description provided for @pickWeekdays.
  ///
  /// In ru, this message translates to:
  /// **'Выберите хотя бы один день недели'**
  String get pickWeekdays;

  /// No description provided for @repeatOnWeekdays.
  ///
  /// In ru, this message translates to:
  /// **'По каким дням'**
  String get repeatOnWeekdays;

  /// No description provided for @repeatForWeeks.
  ///
  /// In ru, this message translates to:
  /// **'На сколько недель вперёд'**
  String get repeatForWeeks;

  /// No description provided for @weeksCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} неделя} few{{count} недели} other{{count} недель}}'**
  String weeksCount(int count);

  /// No description provided for @windowsToPublish.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} промежуток} few{{count} промежутка} other{{count} промежутков}}, с {first} по {last}.'**
  String windowsToPublish(int count, String first, String last);

  /// No description provided for @publishWindows.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать {count, plural, one{{count} промежуток} few{{count} промежутка} other{{count} промежутков}}'**
  String publishWindows(int count);

  /// No description provided for @publishedWindows.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовано: {count, plural, one{{count} промежуток} few{{count} промежутка} other{{count} промежутков}}.'**
  String publishedWindows(int count);

  /// No description provided for @skippedOverlapping.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} пропущен} few{{count} пропущено} other{{count} пропущено}}: это время уже было опубликовано.'**
  String skippedOverlapping(int count);

  /// No description provided for @publishedPartly.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовано {published} из {total}.'**
  String publishedPartly(int published, int total);

  /// No description provided for @startingFrom.
  ///
  /// In ru, this message translates to:
  /// **'Начиная с {date}'**
  String startingFrom(String date);

  /// No description provided for @figureFreeHours.
  ///
  /// In ru, this message translates to:
  /// **'Свободных часов'**
  String get figureFreeHours;

  /// No description provided for @figureNextWeek.
  ///
  /// In ru, this message translates to:
  /// **'на ближайшие 7 дней'**
  String get figureNextWeek;

  /// No description provided for @figurePotential.
  ///
  /// In ru, this message translates to:
  /// **'Можно заработать'**
  String get figurePotential;

  /// No description provided for @figurePotentialNote.
  ///
  /// In ru, this message translates to:
  /// **'если раскупят всё время за 7 дней'**
  String get figurePotentialNote;

  /// No description provided for @figureNearest.
  ///
  /// In ru, this message translates to:
  /// **'Ближайшее окно'**
  String get figureNearest;

  /// No description provided for @figureNothingPublished.
  ///
  /// In ru, this message translates to:
  /// **'ничего не опубликовано'**
  String get figureNothingPublished;

  /// No description provided for @figureVenues.
  ///
  /// In ru, this message translates to:
  /// **'Площадок'**
  String get figureVenues;

  /// No description provided for @figureAllVenuesOpen.
  ///
  /// In ru, this message translates to:
  /// **'у всех есть свободное время'**
  String get figureAllVenuesOpen;

  /// No description provided for @figureVenuesWithoutTime.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} без свободного времени} few{{count} без свободного времени} other{{count} без свободного времени}}'**
  String figureVenuesWithoutTime(int count);

  /// No description provided for @figuresBookingsLater.
  ///
  /// In ru, this message translates to:
  /// **'Брони, загрузка и выручка появятся здесь, когда сервер начнёт отдавать брони клуба.'**
  String get figuresBookingsLater;

  /// No description provided for @demoClubLoginHint.
  ///
  /// In ru, this message translates to:
  /// **'Это демо: подойдут любые логин и пароль. Откроется пример клуба с тремя площадками.'**
  String get demoClubLoginHint;

  /// No description provided for @venuePreviewNote.
  ///
  /// In ru, this message translates to:
  /// **'Так игроки видят эту площадку. Свободные часы — из вашего расписания.'**
  String get venuePreviewNote;

  /// No description provided for @venuePreviewNoBooking.
  ///
  /// In ru, this message translates to:
  /// **'Это предпросмотр: бронируют игроки в приложении'**
  String get venuePreviewNoBooking;

  /// No description provided for @venueAsPlayersSee.
  ///
  /// In ru, this message translates to:
  /// **'Как видят игроки'**
  String get venueAsPlayersSee;

  /// No description provided for @previousWeek.
  ///
  /// In ru, this message translates to:
  /// **'Прошлая неделя'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In ru, this message translates to:
  /// **'Следующая неделя'**
  String get nextWeek;

  /// No description provided for @weekFreeHours.
  ///
  /// In ru, this message translates to:
  /// **'Свободно часов: {hours}'**
  String weekFreeHours(String hours);

  /// No description provided for @copyWeekToNext.
  ///
  /// In ru, this message translates to:
  /// **'Повторить эту неделю на следующей'**
  String get copyWeekToNext;

  /// No description provided for @weekAlreadyCopied.
  ///
  /// In ru, this message translates to:
  /// **'На следующей неделе это время уже опубликовано.'**
  String get weekAlreadyCopied;

  /// No description provided for @allPublishedWindows.
  ///
  /// In ru, this message translates to:
  /// **'Все опубликованные промежутки'**
  String get allPublishedWindows;

  /// No description provided for @firstStepsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Первые шаги'**
  String get firstStepsTitle;

  /// No description provided for @firstStepsBody.
  ///
  /// In ru, this message translates to:
  /// **'Три шага — и игроки смогут бронировать ваш клуб.'**
  String get firstStepsBody;

  /// No description provided for @firstStepClub.
  ///
  /// In ru, this message translates to:
  /// **'Клуб с адресом и точкой на карте'**
  String get firstStepClub;

  /// No description provided for @firstStepVenue.
  ///
  /// In ru, this message translates to:
  /// **'Хотя бы одна площадка с ценой'**
  String get firstStepVenue;

  /// No description provided for @firstStepTime.
  ///
  /// In ru, this message translates to:
  /// **'Свободное время в расписании'**
  String get firstStepTime;

  /// No description provided for @firstStepAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get firstStepAdd;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return LRu();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
