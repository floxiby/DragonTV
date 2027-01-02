#!/usr/bin/env bash
# Package the existing Dragon Stream artwork at the sizes requested by each OS.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mark="$ROOT/branding/android-res/drawable-nodpi/dragon_stream_mark.png"
launcher="$ROOT/branding/android-res/mipmap-xxxhdpi/dragon_stream_launcher.png"
im=convert
if command -v magick >/dev/null; then im=magick; fi
res=android/app/src/main/res
mkdir -p assets/icons/app_icons assets/images web/icons
cp "$mark" assets/icons/dragon_stream.png
for dest in assets/icons/moonfin.png assets/images/logo_and_text.png assets/images/splash.png; do
  cp "$mark" "$dest"
done
cp "$launcher" assets/icons/app_icon.png
cp "$launcher" assets/icons/app_icons/classic.png
i=0
for density in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  dir="$res/mipmap-$density"
  mkdir -p "$dir"
  sizes=(48 72 96 144 192)
  side=${sizes[$i]}
  "$im" "$launcher" -resize "${side}x${side}" "$dir/ic_launcher.png"
  edge=$((side*9/4))
  "$im" "$mark" -resize "$((edge*74/100))x" -gravity center -background none -extent "${edge}x${edge}" "$dir/ic_launcher_foreground.png"
  i=$((i+1))
done
"$im" "$dir/ic_launcher_foreground.png" -channel RGB -evaluate set 100% +channel "$dir/ic_launcher_monochrome.png"
cp "$launcher" web/icons/Icon-192.png
"$im" "$launcher" -resize 512x512 web/icons/Icon-512.png
"$im" "$launcher" -resize 48x48 web/favicon.png
for side in 192 512 1024; do
  "$im" "$mark" -resize "$((side*78/100))x" -gravity center -background '#100D26' -extent "${side}x${side}" -alpha remove -alpha off "PNG24:web/icons/Icon-maskable-$side.png"
done
icons=ios/Runner/Assets.xcassets
while read -r name size; do
  "$im" web/icons/Icon-maskable-1024.png -resize "${size}x${size}" "PNG24:$icons/AppIcon.appiconset/$name"
done < <(python3 -c 'import json
for row in json.load(open("ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json"))["images"]:
    if "filename" in row:
        print(row["filename"], round(float(row["size"].split("x")[0])*int(row["scale"][0])))')
test -s "$icons/AppIcon.appiconset/Icon-App-1024x1024@1x.png"
rm web/icons/Icon-maskable-1024.png
for scale in 1 2 3; do
  suffix="@${scale}x"
  if [[ $scale == 1 ]]; then suffix=""; fi
  "$im" "$mark" -resize "$((scale*112))x" "$icons/LaunchImage.imageset/LaunchImage$suffix.png"
done

# All Flutter callers now use the same transparent Dragon artwork.
if grep -R -F --include='*.dart' 'assets/icons/moonfin_logo.svg' lib; then
  echo "Ancien logo encore référencé" >&2
  exit 1
fi
rm -f assets/icons/moonfin_logo.svg
for preview in assets/icons/app_icons/*.png; do cp "$launcher" "$preview"; done
for alternate in "$icons"/AppIcon-*.appiconset; do
  for png in "$alternate"/*.png; do
    original="$icons/AppIcon.appiconset/${png##*/}"
    if [[ -f "$original" ]]; then cp "$original" "$png"; fi
  done
done
for alias in "$res"/mipmap-anydpi-v26/ic_launcher_*.xml; do
  cp "$res/mipmap-anydpi-v26/ic_launcher.xml" "$alias"
done
for png in "$res"/mipmap-*/ic_launcher_*.png; do
  case "${png##*/}" in
    ic_launcher_foreground.png|ic_launcher_monochrome.png) continue ;;
  esac
  dir="${png%/*}"
  if [[ -f "$dir/ic_launcher.png" ]]; then cp "$dir/ic_launcher.png" "$png"; fi
done
rm -f "$res/drawable/ic_stat_moonfin.xml"
for density in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  mkdir -p "$res/drawable-$density"
  width=$("$im" "$res/mipmap-$density/ic_launcher.png" -format '%w' info:)
  "$im" "$mark" -resize "$((width/2))x" -channel RGB -evaluate set 100% +channel "$res/drawable-$density/ic_stat_moonfin.png"
done
