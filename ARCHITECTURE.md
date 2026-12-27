# Remote Ludo: architecture and technical risks

## Architecture

```
PHONE 1 (host)                                    PHONE 2 (controller)
UI (board, dice)                                  UI (2 tabs)
   |                                                 |
GameController ---- LudoEngine (pure rules)       ControllerSession
   |
DiceSource
   |-- RandomDiceSource      (uncontrolled colours)
   |-- RemoteDiceSource      (controlled colours, Phase 8)
            |                                        |
       ConnectionManager  <== one message format ==> ConnectionManager
            |-- Firebase | Local Wi-Fi | Wi-Fi Direct | Bluetooth
```

- Phone 1 owns the only game state. Phone 2 never sends state, only a number.
- The rules engine has no UI, network or randomness, so it can be tested alone.
- The game asks a `DiceSource` for a number and waits. That is the only place
  remote control touches the game.
- Every roll has its own `turnId`. A late, repeated or wrong-turn answer is
  dropped. A failed request never becomes a random number.

## Message checks (Phase 3 and 8)

Phone 1 accepts a dice response only if all of these hold: approved session,
`requestId` and `turnId` equal the pending request, colour matches and is
remotely controlled, result is a whole number 1-6, request not already answered
or expired. It then sends an acknowledgement. A resent response gets the same
acknowledgement again and changes nothing.

Choosing colours on Phone 2 takes effect from the next roll, and only if the
host allows changes.

## Technical risks

| Risk | Effect | Plan |
|---|---|---|
| Android 17 (apps targeting SDK 37+) needs the `ACCESS_LOCAL_NETWORK` runtime permission for local TCP connections and discovery | Local Wi-Fi fails without it | Request it in Phase 5; handle refusal |
| Routers with client/AP isolation (common on public and guest Wi-Fi) | Phones cannot see each other | Detect timeout; offer QR with IP and port, or another mode |
| Network discovery (NSD) is unreliable on some phones | Host not found | QR / manual address fallback |
| Wi-Fi Direct differs between manufacturers | Discovery or connection fails, system invitation popups | Check support, show clear errors, test on your two phones |
| Wi-Fi Direct permissions differ by version | Permission failures | `NEARBY_WIFI_DEVICES` on Android 13+, fine location (with Location on) below that |
| Bluetooth permissions differ by version | Permission failures | `BLUETOOTH_CONNECT`, `SCAN`, `ADVERTISE` on 12+; legacy Bluetooth plus location below |
| Classic Bluetooth has no "advertising"; the host becomes *discoverable* for a few minutes at most | Phone 2 may not find Phone 1 | Pair once, then connect to the paired device |
| Android may suspend a backgrounded app | Connection drops mid-turn | Keep screen on, keep the pending request, resume on reconnect |
| Local sockets are not encrypted | Someone on the same network could read or inject messages | Secret from QR or approval, signed messages or TLS |
| A 6-digit PIN can be guessed | Stranger joins an online room | Long random room ID, short-lived PIN, Auth, host approval, database rules |
| Package versions and Firebase setup change | Build failures | Check each package when its phase starts; you create the Firebase project |
| No real devices in the development workspace | Networking cannot be proven there | Each networking phase ends with your two-phone test |

## Suggested change to the phase order

Do Phase 3, then Phase 5 (Local Wi-Fi), then Phase 8 (remote dice) before the
other transports. That proves the main feature end to end early, without needing
a Firebase project, and the other transports then plug into a working loop.

## House rules used in Phase 1

- Turn order is clockwise: Red, Green, Yellow, Blue.
- A six is needed to leave the yard. The exact number is needed to reach home.
- Extra roll for a six, a capture, or getting a token home. A third six in a
  row is lost.
- Eight safe squares (four start squares, four stars). No blockades.
- Play continues for 2nd and 3rd place.
