#!/usr/bin/env bash
# Abre o APK num Android de verdade (emulador do GitHub), joga um pouco e guarda telas e registros.
set -x
cd "$(dirname "$0")/.."; O=saida-teste; mkdir -p $O; P=com.kurofunways.brumal
adb shell settings put global window_animation_scale 0; adb logcat -c
adb install -r dist/brumal.apk 2>&1 | tee $O/instalar.txt
adb shell am start -W -n $P/.MainActivity | tee $O/abrir.txt; sleep 40
tela() { adb exec-out screencap -p > $O/$1.png; }
tela 1-titulo
S=$(adb shell wm size | tail -1 | grep -oE '[0-9]+x[0-9]+'); A=${S%x*}; B=${S#*x}; if [ $A -gt $B ]; then W=$A; H=$B; else W=$B; H=$A; fi; echo "tela $W x $H" | tee $O/tela.txt
pt() { echo $((W * $1 / 1000)) $((H * $2 / 1000)); }
adb shell input tap $(pt 200 730); sleep 14; tela 2-jogo
adb shell input swipe $(pt 110 740) $(pt 110 480) 3500; sleep 2; tela 3-andou
adb shell input tap $(pt 905 800); sleep 1; tela 4-ataque
adb shell input gamepad keyevent 108; sleep 4; tela 5-controle-start
adb shell input gamepad keyevent 103; sleep 3; tela 6-controle-aba
adb shell input gamepad keyevent 97; sleep 3; adb shell input gamepad keyevent 99; sleep 2; tela 7-controle-voltou
adb shell input keyevent 3; sleep 4; adb shell am force-stop $P; sleep 2; adb logcat -c -b crash || true
adb shell am start -W -n $P/.MainActivity; sleep 30; tela 8-reabriu
adb logcat -d -s Brumal:V AndroidRuntime:E chromium:W cr_:W | tail -150 > $O/registro.txt
adb shell dumpsys webviewupdate | head -8 > $O/webview.txt; adb shell pidof $P > $O/vivo.txt; ls -la $O
