#!/usr/bin/env bash
# Starts the PC side of AnyLens next to the emulator. It finds the phone with adb, as over a USB cable.
# It gets only what the emulator leaves of the processor: its window is drawn without a graphics card.
set -euo pipefail
# Android explains the full screen once per phone, over the whole app: not what is tested here
adb shell settings put secure immersive_mode_confirmations confirmed
sudo apt-get update -qq
sudo apt-get install -y -qq xvfb libxkbcommon-x11-0 libgl1-mesa-dri libgl1 libegl1 >/dev/null
COMPUTERNAME=TEST-PC LP_NUM_THREADS=1 nohup nice -n 19 xvfb-run -a -s "-screen 0 800x600x24" \
  ./companion --tray --data "$(mktemp -d)" > results/companion.log 2>&1 &
for _ in $(seq 30); do adb forward --list | grep -q localabstract:anylens && break; sleep 1; done
adb forward --list | grep -q localabstract:anylens || { echo "::warning::The PC side of AnyLens did not find the phone"; tail -5 results/companion.log; }
adb shell am start -n com.younes.phonecam/.MainActivity >/dev/null   # on a slow phone the first start can still be on its way
