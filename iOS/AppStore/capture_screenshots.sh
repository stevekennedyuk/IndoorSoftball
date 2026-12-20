#!/bin/zsh
# Captures real App Store screens from the simulators, using the app's DEBUG demo
# mode (Shared/Engine/DemoMode.swift). make_screenshots.py then puts these into
# the headline + device-frame layouts.
#
#   AppStore/capture_screenshots.sh            # all devices
#   IS_ONLY=iphone AppStore/capture_screenshots.sh
#
# Devices can be overridden with IS_PHONE, IS_PAD, IS_DUO, IS_WATCH (name or UDID).
set -euo pipefail
cd "${0:A:h}/.."
OUT=AppStore/captures
DD=/tmp/ISShotsDD
BUNDLE=uk.nettek.IndoorSoftball
WBUNDLE=uk.nettek.IndoorSoftball.watchkitapp
PHONE=${IS_PHONE:-"iPhone 18 Pro Max"}
PAD=${IS_PAD:-"iPad Pro 13-inch (M5)"}
DUO=${IS_DUO:-93D7757C-4C4C-4285-90EC-C25EE2DF04DA}
WATCH=${IS_WATCH:-"Apple Watch Ultra 4 (49mm)"}
ONLY=${IS_ONLY:-all}
mkdir -p $OUT

echo "== building (Debug, simulator)"
xcodebuild -project IndoorSoftball.xcodeproj -scheme IndoorSoftball -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath $DD CODE_SIGNING_ALLOWED=NO \
  -quiet build
xcodebuild -project IndoorSoftball.xcodeproj -scheme "IndoorSoftball Watch App" -configuration Debug \
  -destination 'generic/platform=watchOS Simulator' -derivedDataPath $DD CODE_SIGNING_ALLOWED=NO \
  -quiet build
APP=$DD/Build/Products/Debug-iphonesimulator/IndoorSoftball.app
WAPP=$(ls -d $DD/Build/Products/Debug-watchsimulator/*.app | head -1)

udid_for() {
  local u=$1
  [[ $u =~ '^[0-9A-F-]{36}$' ]] || u=$(xcrun simctl list devices available | grep -F "$1 (" | head -1 | grep -oE '[0-9A-F-]{36}')
  echo $u
}

prepare() { # udid app bundle
  xcrun simctl boot "$1" 2>/dev/null || true
  xcrun simctl bootstatus "$1" -b >/dev/null
  xcrun simctl status_bar "$1" override --time 9:41 --batteryState charged --batteryLevel 100 \
    --cellularMode active --cellularBars 4 --wifiBars 3 --dataNetwork wifi 2>/dev/null || true
  xcrun simctl uninstall "$1" "$3" 2>/dev/null || true
  xcrun simctl install "$1" "$2"
  xcrun simctl privacy "$1" grant notifications "$3" 2>/dev/null || true
}

shoot() { # udid bundle screen file [display] [wait]
  SIMCTL_CHILD_IS_DEMO=$3 xcrun simctl launch --terminate-running-process "$1" "$2" >/dev/null
  sleep ${6:-4}
  xcrun simctl io "$1" screenshot --type=png ${5:+--display=$5} "$OUT/$4" >/dev/null 2>&1
  echo "   $4"
}

SCREENS=(live timeup final outdoor newgame history)

if [[ $ONLY == all || $ONLY == iphone ]]; then
  u=$(udid_for "$PHONE"); echo "== iPhone $u"; prepare $u $APP $BUNDLE
  for s in $SCREENS; do shoot $u $BUNDLE $s iphone_$s.png; done
fi
if [[ $ONLY == all || $ONLY == ipad ]]; then
  u=$(udid_for "$PAD"); echo "== iPad $u"; prepare $u $APP $BUNDLE
  for s in live final history; do shoot $u $BUNDLE $s ipad_$s.png; done
fi
if [[ $ONLY == all || $ONLY == duo ]]; then
  # The pose is set in Device Hub: Open -> inner screen (display 3), Closed -> outer (display 1).
  # IS_DUO_POSE=open|closed says which one the simulator is in now.
  u=$(udid_for "$DUO"); echo "== iPhone Duo $u (${IS_DUO_POSE:-open})"; prepare $u $APP $BUNDLE
  if [[ ${IS_DUO_POSE:-open} == open ]]; then side=inner disp=3; else side=outer disp=1; fi
  for s in live timeup final; do shoot $u $BUNDLE $s duo_${side}_$s.png $disp; done
fi
if [[ $ONLY == all || $ONLY == watch ]]; then
  u=$(udid_for "$WATCH"); echo "== Watch $u"; prepare $u $WAPP $WBUNDLE
  for s in live timeup final; do shoot $u $WBUNDLE $s watch_$s.png "" 6; done
fi
# App Store previews: IS_ONLY=preview records the IS_DEMO=play game on iPhone and iPad.
record() { # udid file.mov seconds
  # Close other apps first, or iOS shows a "◂ App" back link in the status bar.
  for b in $BUNDLE uk.nettek.Tern uk.nettek.UmpireClicker; do xcrun simctl terminate "$1" $b 2>/dev/null || true; done
  xcrun simctl io "$1" recordVideo --codec=h264 --force "$2" >/dev/null 2>&1 &
  local rec=$!
  sleep 1.5
  SIMCTL_CHILD_IS_DEMO=play xcrun simctl launch "$1" $BUNDLE >/dev/null
  sleep $3
  kill -INT $rec; wait $rec 2>/dev/null || true
}
if [[ $ONLY == preview ]]; then
  ENC=AppStore/encode-preview.sh
  u=$(udid_for "$PHONE"); echo "== iPhone preview $u"; prepare $u $APP $BUNDLE
  record $u /tmp/is-iphone.mov 30
  $ENC /tmp/is-iphone.mov AppStore/screenshots/IndoorSoftball-preview-iPhone-886x1920.mp4 886x1920 2.8 27
  u=$(udid_for "$PAD"); echo "== iPad preview $u"; prepare $u $APP $BUNDLE
  record $u /tmp/is-ipad.mov 30
  $ENC /tmp/is-ipad.mov AppStore/screenshots/IndoorSoftball-preview-iPad-1200x1600.mp4 1200x1600 2.8 27
fi
echo "done -> $OUT"
