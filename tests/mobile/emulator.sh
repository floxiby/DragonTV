#!/usr/bin/env bash
set -euo pipefail
id=fr.floxiby.dragonstream.phone
capture() {
  adb exec-out screencap -p > upgraded.png || true
  adb logcat -d -b crash > crash.txt || true
  adb logcat -d -s AndroidRuntime flutter ActivityManager ActivityTaskManager > mobile.txt || true
  tail -70 crash.txt
  tail -40 mobile.txt
}
trap capture EXIT
for attempt in {1..15}; do
  timeout 12 adb wait-for-device || true
  if adb shell getprop sys.boot_completed | grep -q 1; then
    sleep 5
    adb root || true
    sleep 4
    timeout 12 adb wait-for-device || true
    if adb shell id | grep -q uid=0; then break; fi
  fi
  sleep 3
done
adb shell input keyevent 82 || true
adb shell id | grep 'uid=0'
adb install qa19.apk
adb shell pm grant "$id" android.permission.POST_NOTIFICATIONS
adb shell dumpsys package "$id" > previous.txt
grep 'versionCode=19 ' previous.txt
sleep 5
adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -n "$id/org.moonfin.androidtv.AppIconClassic"
sleep 15
adb shell pidof "$id"
adb shell am force-stop "$id"
uid=$(adb shell stat -c %u "/data/data/$id")
check="/data/data/$id/files/dragon-upgrade-check"
adb shell "mkdir -p /data/data/$id/files && echo 'profil-test:fr:8Mbit' > $check && chown $uid:$uid $check"
if adb install -r foreign.apk > reject.txt 2>&1; then echo 'Signature différente acceptée'; exit 1; fi
cat reject.txt
grep -q 'INSTALL_FAILED_UPDATE_INCOMPATIBLE' reject.txt
adb install -r qa20.apk
adb shell dumpsys package "$id" > after-install.txt
grep "android.permission.POST_NOTIFICATIONS: granted=true" after-install.txt
adb shell dumpsys package "$id" > current.txt
grep 'versionCode=20 ' current.txt
grep 'versionName=0.2.0' current.txt
diff <(grep 'firstInstallTime=' previous.txt) <(grep 'firstInstallTime=' current.txt)
test "$(adb shell stat -c %u "/data/data/$id")" = "$uid"
adb shell cat "$check" | grep 'profil-test:fr:8Mbit'
sleep 5
adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -n "$id/org.moonfin.androidtv.AppIconClassic"
sleep 15
adb shell pidof "$id"
adb shell cat "$check" | grep 'profil-test:fr:8Mbit'
adb exec-out screencap -p > upgraded.png
