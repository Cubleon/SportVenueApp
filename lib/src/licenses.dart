import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds what the app carries that is not a Dart package to the licence page
/// (Профиль → «Лицензии и источники»). Packages register themselves; the
/// font, the icons and the data do not, and each of them asks to be credited.
void registerAppLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Geologica',
    ], await rootBundle.loadString('assets/fonts/Geologica-OFL.txt'));
    yield const LicenseEntryWithLineBreaks(['Lucide'], _lucide);
    yield const LicenseEntryWithLineBreaks([
      'OpenStreetMap',
      'OpenFreeMap',
    ], _map);
    yield const LicenseEntryWithLineBreaks([
      'Портал открытых данных Москвы',
    ], _moscowOpenData);
  });
}

const _lucide = '''ISC License

Copyright (c) for portions of Lucide are held by Cole Bemis 2013-2022 as part of Feather (MIT). All other copyright (c) for Lucide are held by Lucide Contributors 2022.

Permission to use, copy, modify, and/or distribute this software for any purpose with or without fee is hereby granted, provided that the above copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.''';

const _map =
    '''Картографические данные © участники OpenStreetMap, лицензия Open Database License (ODbL): https://www.openstreetmap.org/copyright

Картографические подложки: OpenFreeMap (https://openfreemap.org), стиль на основе OpenMapTiles © OpenMapTiles.''';

const _moscowOpenData =
    '''Сведения о бесплатных спортивных площадках взяты с Портала открытых данных Правительства Москвы (https://data.mos.ru) и показываются с указанием источника.''';
