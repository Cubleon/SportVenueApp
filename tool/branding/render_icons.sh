#!/usr/bin/env bash
# Собирает все PNG иконок и экрана запуска из SVG в этой папке.
# Запуск из корня репозитория: bash tool/branding/render_icons.sh
# Нужны rsvg-convert (librsvg) и convert (ImageMagick).
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
icon="$here/icon-r4.svg"
glyph="$here/glyph-r4.svg"
fore="$here/android-foreground-r4.svg"

# Квадрат без прозрачности: App Store отклоняет иконки с альфа-каналом.
opaque() { # size out
  rsvg-convert -w "$1" -h "$1" "$icon" | convert - -background '#3D48F5' -alpha remove -alpha off "PNG24:$2"
}
clear_png() { # svg size out
  rsvg-convert -w "$2" -h "$2" "$1" -o "$3"
}

# iOS: все размеры из Contents.json.
ios="$root/ios/Runner/Assets.xcassets/AppIcon.appiconset"
for spec in 20:1 20:2 20:3 29:1 29:2 29:3 40:1 40:2 40:3 60:2 60:3 76:1 76:2 83.5:2 1024:1; do
  size="${spec%%:*}"; scale="${spec##*:}"
  px=$(python3 -c "print(round($size*$scale))")
  opaque "$px" "$ios/Icon-App-${size}x${size}@${scale}x.png"
done

# iOS: знак на экране запуска (168 pt, фон задан в LaunchScreen.storyboard).
launch="$root/ios/Runner/Assets.xcassets/LaunchImage.imageset"
clear_png "$glyph" 168 "$launch/LaunchImage.png"
clear_png "$glyph" 336 "$launch/LaunchImage@2x.png"
clear_png "$glyph" 504 "$launch/LaunchImage@3x.png"

# Android: обычная иконка и передний слой адаптивной (108 dp).
res="$root/android/app/src/main/res"
for d in mdpi:1 hdpi:1.5 xhdpi:2 xxhdpi:3 xxxhdpi:4; do
  name="${d%%:*}"; k="${d##*:}"
  opaque "$(python3 -c "print(round(48*$k))")" "$res/mipmap-$name/ic_launcher.png"
  mkdir -p "$res/drawable-$name"
  clear_png "$fore" "$(python3 -c "print(round(108*$k))")" "$res/drawable-$name/ic_launcher_foreground.png"
done

# Веб.
opaque 192 "$root/web/icons/Icon-192.png"
opaque 512 "$root/web/icons/Icon-512.png"
opaque 192 "$root/web/icons/Icon-maskable-192.png"
opaque 512 "$root/web/icons/Icon-maskable-512.png"
opaque 32 "$root/web/favicon.png"

echo "Готово"
