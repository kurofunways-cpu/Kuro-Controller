#!/usr/bin/env bash
# Abre o APK num Android de verdade (emulador do GitHub), joga um pouco e guarda telas e registros.
set -x
cd "$(dirname "$0")/.."; O=saida-teste; mkdir -p $O; MODO=${1:-blocos}; P=com.kurofunways.brumal
adb shell settings put global window_animation_scale 0; adb shell settings put global hide_error_dialogs 1; sleep 25; adb shell settings put secure immersive_mode_confirmations confirmed; adb logcat -G 16M; adb logcat -c
# logo depois de ligar, o Google Play Services se atualiza e o Android fecha junto quem usa as fontes dele: esperar ele parar quieto
A0=; Q=0; for i in $(seq 1 40); do A1=$(adb shell pidof com.google.android.gms.persistent); if [ -n "$A1" ] && [ "$A1" = "$A0" ]; then Q=$((Q + 1)); else Q=0; fi; A0=$A1; [ $Q -ge 12 ] && break; sleep 5; done; echo "gms quieto: $Q voltas em $i" | tee $O/espera-$MODO.txt
adb install -r dist/brumal.apk 2>&1 | tee $O/instalar.txt
adb shell am start -W -n $P/.MainActivity | tee $O/abrir.txt; sleep 40
[ -n "$(adb shell pidof $P)" ] || { echo "o Android fechou o jogo na primeira abertura; abrindo de novo" | tee $O/reabriu-$MODO.txt; adb logcat -b events -d | grep -E "am_kill|am_crash|am_proc_died" | grep $P >> $O/reabriu-$MODO.txt; adb shell am start -W -n $P/.MainActivity; sleep 40; }
rm -f $O/fora-$MODO.txt
# o jogo tem que estar na frente em cada tela; senão o teste reprova no fim
frente() { adb shell dumpsys activity activities | grep -m1 topResumedActivity | grep -q $P || { echo "$1: o jogo não estava na frente" | tee -a $O/fora-$MODO.txt; }; }
vivo() { timeout 20 adb shell true || { echo "o emulador caiu antes de $1" | tee -a $O/caiu.txt; exit 1; }; }
tela() { vivo $1; [ $1 = 13-instalar ] || frente $1; timeout 40 adb exec-out screencap -p > $O/$1.png; }
[ $MODO = blocos ] && tela 1-titulo
S=$(adb shell wm size | tail -1 | grep -oE '[0-9]+x[0-9]+'); A=${S%x*}; B=${S#*x}; if [ $A -gt $B ]; then W=$A; H=$B; else W=$B; H=$A; fi; echo "tela $W x $H" | tee $O/tela.txt
pt() { echo $((W * $1 / 1000)) $((H * $2 / 1000)); }
if [ $MODO = sombrio ]; then # escolher o estilo na tela inicial, jogar, montar no cavalo, fechar e voltar
  adb shell input tap $(pt 154 897); sleep 4; tela 14-estilos; adb shell input tap $(pt 519 578); sleep 40; tela 15-sombrio-titulo; adb shell input tap $(pt 276 640); sleep 20; tela 16-sombrio-jogo
  adb shell input tap $(pt 808 487); sleep 6; tela 17-sombrio-cavalo; adb shell input swipe $(pt 110 740) $(pt 110 480) 4000; sleep 1; tela 18-sombrio-andou; adb shell input tap $(pt 896 80); sleep 6; tela 19-sombrio-mapa; adb shell input tap $(pt 145 103); sleep 12; tela 19b-sombrio-bestiario
  echo "sombrio $(adb shell pidof $P)" > $O/vivo-sombrio.txt; adb logcat -d -s Brumal:V AndroidRuntime:E chromium:W cr_:W | tail -80 > $O/registro-sombrio.txt
  adb shell am force-stop $P; sleep 6; adb shell am start -W -n $P/.MainActivity; sleep 40; tela 20-sombrio-reabriu; echo "reabriu $(adb shell pidof $P)" >> $O/vivo-sombrio.txt; timeout 60 adb shell dumpsys meminfo $P | grep -E "TOTAL|Graphics|Native Heap" > $O/memoria-sombrio.txt; [ ! -s $O/fora-$MODO.txt ]; exit $?
fi
adb shell input tap $(pt 276 640); sleep 14; tela 2-jogo
adb shell input swipe $(pt 110 740) $(pt 110 480) 3500; sleep 2; tela 3-andou
adb shell input tap $(pt 905 800); sleep 1; tela 4-ataque; adb shell input tap $(pt 440 910); sleep 2; tela 4b-guardou
# controle Xbox virtual: o Android enxerga como um aparelho ligado de verdade
adb push testes/controle.json /data/local/tmp/controle.json; T0=$(date +%s); (adb shell uinput /data/local/tmp/controle.json > $O/uinput.txt 2>&1 &)
ate() { while [ $(( $(date +%s) - T0 )) -lt $1 ]; do sleep .3; done; }
ate 4; adb shell dumpsys input | grep -A3 -i "xbox" | head -20 > $O/controle.txt
ate 11; tela 5-controle-anda; ate 21; tela 6-controle-camera; ate 26; tela 7-controle-bloqueio; ate 37; tela 7b-controle-menu; ate 47; tela 7c-controle-aba; ate 56; tela 7d-controle-fechou; sleep 12
timeout 60 adb shell dumpsys meminfo $P | grep -E "TOTAL|Graphics|Native Heap" > $O/memoria.txt; adb shell cat /proc/meminfo | head -3 >> $O/memoria.txt; adb shell pidof $P > $O/vivo.txt
# ir para a tela inicial e voltar
adb shell input keyevent 3; sleep 5; adb shell am start -W -n $P/.MainActivity; sleep 8; tela 8-voltou-do-inicio; adb shell pidof $P >> $O/vivo.txt
# fechar de vez e abrir de novo: o save tem que estar lá
adb shell am force-stop $P; sleep 12; adb shell am start -W -n $P/.MainActivity | tee -a $O/abrir.txt; sleep 6; adb shell pidof $P >> $O/vivo.txt; sleep 24; tela 9-reabriu; adb shell pidof $P >> $O/vivo.txt
adb shell input tap $(pt 270 511); sleep 10; tela 10-continuou; adb shell pidof $P >> $O/vivo.txt
adb logcat -d -s Brumal:V AndroidRuntime:E chromium:W cr_:W | tail -150 > $O/registro.txt
adb logcat -b all -d | grep -vE "NamespaceManager|Access denied finding|Can't format flag" | grep -E "kurofunways|lowmemorykiller|lmkd|am_kill|am_proc_died|am_low_memory|F DEBUG|Fatal signal|wm_finish|wm_destroy|wm_task_removed" | tail -200 > $O/sistema.txt
# botão de atualizar: um aplicativo mais velho procura, baixa a versão publicada e pede a instalação
if [ -f dist/velho.apk ]; then adb uninstall $P; adb install -r dist/velho.apk; adb shell appops set $P REQUEST_INSTALL_PACKAGES allow; adb shell am start -W -n $P/.MainActivity; sleep 30; tela 11-velho; adb shell input tap $(pt 393 770); sleep 7; tela 12-achou; adb shell input tap $(pt 393 770); sleep 14; tela 13-instalar; adb shell dumpsys activity activities | grep -iE "ResumedActivity|packageinstaller" | head -5 > $O/atualizar.txt; adb logcat -d -s Brumal:V PackageInstaller:V | tail -20 >> $O/atualizar.txt; fi
ls -la $O
[ ! -s $O/fora-$MODO.txt ]
