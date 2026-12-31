# Remote Ludo

## Status

Built: local Ludo game, controller screen, remote dice over **Local Wi-Fi**.
Not built: Internet (Firebase), Wi-Fi Direct, Bluetooth, release APK.
**Not yet built or run on a phone.**

Checked during development: 21 engine, controller and socket tests with Dart
3.14.5 (small stand-ins for `flutter_test` and `foundation`), and static
analysis of `lib/` against Flutter 3.47.9. `flutter test`, the screen test and
the Android build first run in your GitHub build.

## Four players: 2 v 2

Red + Yellow against Green + Blue. Partners cannot capture each other. A player
whose tokens are all home keeps rolling and moves the partner's tokens. The team
wins when all eight tokens are home.

## Using the remote

1. Install the same APK on both phones. Join both to the same Wi-Fi, or turn on
   Phone 1's hotspot and join Phone 2 to it.
2. Phone 1: Play Ludo, choose players, tap the remote icon at the top.
3. Phone 2: open the top-right menu, Remote controller, type the address and PIN, Connect.
4. Phone 1: ALLOW.
5. Phone 2: SELECT PLAYER tab, switch on the colours. DICE NUMBER tab: when a
   colour's turn arrives, pick a number and SEND DICE.

Keep Phone 1's screen on. Leaving the game screen ends the connection. A small
remote icon marks controlled colours. The connection is not encrypted, so use a
network you trust.

## Option A: get an APK without installing Flutter

1. Create an empty repository on github.com.
2. Unzip the project, open a terminal inside the `remote_ludo` folder and run
   (replace the address with yours):

```bash
git init
git add .
git commit -m "Remote dice"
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

## Two-phone test checklist

- [ ] Phone 2 connects and Phone 1 asks to ALLOW
- [ ] Wrong PIN is refused
- [ ] Blue and Green controlled, Red and Yellow random
- [ ] Turn Phone 2's Wi-Fi off during a request, then on: same request returns
- [ ] Restart the game during a request
- [ ] Capture, six-to-enter and winning still work

## Files

```
lib/main.dart            start-up
lib/app/                 app, routes, theme
lib/models/              player, game_state, dice_request
lib/game/                rules, engine, controller, dice source, board geometry
lib/screens/             home, setup, game, controller
lib/connection/          transport interface, Wi-Fi transport
lib/remote/              host and controller sessions
lib/controller/          the two controller tabs
lib/widgets/             board, token, dice, player card
test/                    engine, controller and screen tests
.github/workflows/       cloud test and APK build
```

See `ARCHITECTURE.md` for the design and risks.
