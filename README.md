# Remote Ludo

## Status

| Phase | State |
|---|---|
| 1. Local Ludo game and engine | Written. Engine and controller tests pass. **Not yet built or run on a phone.** |
| 2-11. Controller screen, connections, remote dice, recovery, APKs | Not started |

The app is currently a pass-and-play Ludo game with random dice only.

Checked during development: 18 engine and controller tests with Dart 3.14.5,
using small stand-ins for `flutter_test` and `ChangeNotifier`; static analysis
of `lib/` against the Flutter 3.47.9 framework source. **Not** run: `flutter
test`, `test/widget_test.dart`, any Android build.

## Option A: get an APK without installing Flutter

1. Create an empty repository on github.com.
2. Unzip the project, open a terminal inside the `remote_ludo` folder and run
   (replace the address with yours):

```bash
git init
git add .
git commit -m "Phase 1"
git branch -M main
git remote add origin https://github.com/YOUR_NAME/remote_ludo.git
git push -u origin main
```

3. On GitHub open **Actions**, wait for the run to finish, and download
   `remote-ludo-debug-apk`.
4. Unzip it, copy `app-debug.apk` to the phone, open it and allow installing
   from that source.

Use `git` rather than dragging files into the website, so the hidden `.github`
folder is included.

## Option B: build on your computer

1. Install Flutter and Android Studio: https://docs.flutter.dev/get-started
2. On the phone enable Developer options and USB debugging, then plug it in.
3. In the `remote_ludo` folder:

```bash
flutter doctor
flutter create --platforms=android --org com.example --project-name remote_ludo .
flutter pub get
flutter test
flutter run
```

`flutter create` adds the `android/` folder and keeps the existing files.
For an APK: `flutter build apk --debug`, found at
`build/app/outputs/flutter-apk/app-debug.apk`.

A signed release APK comes in Phase 11.

## Phone test checklist for Phase 1

- [ ] Start games with 2, 3 and 4 colours
- [ ] A token leaves the yard only on a six
- [ ] Capture works; no capture on stars or start squares
- [ ] Exact number needed to finish
- [ ] Restart during a moving token works
- [ ] Portrait, landscape, light and dark mode look right
- [ ] Tokens are easy to tap, including stacked ones

## Files

```
lib/main.dart            start-up
lib/app/                 app, routes, theme
lib/models/              player, game_state, dice_request
lib/game/                rules, engine, controller, dice source, board geometry
lib/screens/             home, setup, game
lib/widgets/             board, token, dice, player card
test/                    engine, controller and screen tests
.github/workflows/       cloud test and APK build
```

See `ARCHITECTURE.md` for the design and risks.
