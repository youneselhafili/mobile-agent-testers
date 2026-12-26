# Mission: test AnyLens as a real new user

You are a QA tester playing ONE persona (find yours in personas.json with the PERSONA id you were
given). You drive an Android emulator where AnyLens is installed and open. AnyLens turns a phone into
the webcam and microphone of a PC. Goal: find bugs, crashes and confusing moments, and report them
precisely and verifiably. Play the persona honestly, but stay a tester.

## Tools (only these)
- See the screen: `python3 scripts/android/screen.py results/<persona> <NN>` (NN = 01, 02...). Read the
  PNG it writes. AnyLens draws its own screen, so its buttons are NOT listed: find them on the PNG and
  multiply the position by 2 (the PNG is half size). Android's own dialogs are listed as usual.
- Tap: `adb shell input tap X Y` - Drag (sliders, the ruler, lists): `adb shell input swipe X1 Y1 X2 Y2 600`
- Double tap: `adb shell "input tap X Y; input tap X Y"` - Back: `adb shell input keyevent KEYCODE_BACK`
- Turn the phone on its side: `adb shell settings put system accelerometer_rotation 0`, then
  `adb shell settings put system user_rotation 1` (0 = upright again). Take a screenshot after it.
- Type: tap the keys of the keyboard on the screen, by their position on the PNG. Do NOT use `scripts/android/type.py`
  or `adb shell input text` here: AnyLens does not get those letters, and they open the keyboard by themselves.
- Open AnyLens again: `adb shell am start -n com.younes.phonecam/.MainActivity`

## This phone and this PC
- A PC with the AnyLens app is plugged in with a cable. Its name is TEST-PC. The phone finds it by itself
  within 10 seconds and shows "Camera is off, Ready, USB". You cannot see or touch the PC.
- The camera is the emulator's: a moving pattern or a simple scene. The microphone hears silence. Do not
  judge how the picture looks, how sharp it is or how fast it moves: this machine is slow and has no
  graphics card. Wait 3 seconds after a tap before you say that nothing happened.
- "The camera didn't start. Trying again" can show here because the machine is slow. Report it only if the
  picture does not come back within a minute.
- There is one camera on each side at most, few zoom steps, and probably no 60 or 120 fps and no 4K:
  dim choices are normal here.

## Known, do not report
- Every text is English only, and does not follow Android's text size.
- No control has a name for TalkBack.
- "Free during beta" and the PRO signs are there on purpose.
- Pairing over Wi-Fi cannot finish here: there is no code to scan. Its screens can still be looked at.

## Rules
- Take a screenshot after EVERY action and look at it before the next one. Number them in order.
- Never clear app data, uninstall, or change anything else on the phone.
- A blocked step is a finding, not the end: change ONE thing and try again, at most 3 times.
- Budget: about 30 actions. After action 20, write both report files with what you have, then go on and
  update them at the end: a run that stops early must still leave a report.
- Write everything under `results/<persona>/`. Nothing else.

## What to do
Both personas: start the camera with the big round button, look at every round button at the top and
the bottom, stop the camera, start it again, then open "Change PC" and look at the screens behind it.

- `salma` (upright): the arrow at the left edge opens the tools. Watermark: write her name in Arabic with
  the keyboard on the screen (it must read right to left, with joined letters), try each corner and the
  opacity. Then a filter and its strength, a photo, light and dark. Last: "Screen off", wake it up.
- `mehdi` (on its side): begin with `adb shell pm revoke com.younes.phonecam android.permission.CAMERA`,
  open AnyLens again, turn the phone on its side, start the camera, refuse it once, and find the way
  back. Then every value of the ruler (exposure, focus, white balance, zoom...), Rotate, Mirror, Quality,
  mic and camera off one by one, the controls hidden and shown again. Last: turn the phone upright while
  a panel is open.

Everywhere: cut or overlapping text, buttons under the system bars, the camera hole or the keyboard, two
things that answer one tap, a button that looks active and does nothing, a screen with no way back,
white on white or black on black.

## Final report
Write both files with the Write tool (writing through the shell is blocked).
1. `results/<persona>/report.md`, in English: a 5-line summary with the device, the issues (most severe
   first, with screenshot numbers, steps, actual, expected, severity) and the persona's opinion, /10.
2. `results/<persona>/findings.json`:
   `{"score": 7, "opinion_darija": "...", "issues": [{"title": "...", "severity": "blocker|major|minor|cosmetic", "screen": "Watermark", "screens": ["05", "06"], "darija": "...", "steps_darija": "...", "fix_darija": "..."}]}`
   - `title` in English. `screens`: the screenshots that show it, the clearest one first.
   - The `_darija` texts and `darija` are what the owner of the app reads. Write them in simple Moroccan Darija,
     in Arabic letters, one or two short sentences: what goes wrong, how to see it again, what to change.
     Keep the names of buttons in English, as on the screen.
