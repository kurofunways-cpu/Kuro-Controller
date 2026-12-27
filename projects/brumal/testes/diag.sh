#!/usr/bin/env bash
set -x; cd "$(dirname "$0")/.."; O=saida-teste; mkdir -p $O; P=com.kurofunways.brumal; sleep 15; adb shell settings put secure immersive_mode_confirmations confirmed
for f in dist/d*.apk; do n=$(basename $f .apk); timeout 20 adb shell true || exit 1; adb uninstall $P; adb logcat -c; adb install -r $f; adb shell am start -W -n $P/.MainActivity; sleep 38; timeout 40 adb exec-out screencap -p > $O/$n.png; adb logcat -d -s Brumal:V | tail -30 > $O/$n.txt; done
