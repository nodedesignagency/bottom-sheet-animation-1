# Otto

A bottom sheet for approving an AI agent's payment. Otto wants to pay $240; you push a gold key up into a slot. The first click allows it once, all the way in allows it always. Let go and the key turns, and the counter rolls from $240 to PAID.

A concept piece, built in SwiftUI. Otto and the trip are made up.

## Run it

Needs Xcode 26 or later. iOS 17 and up.

```bash
./scripts/run.sh
```

| Before the command | What it does |
| --- | --- |
| `OTTO_DEMO=always` | Plays by itself, for recording. `once` or `always` |
| `OTTO_STATE=always` | Holds one state still: `trip`, `sheet`, `once`, `always`, `turning`, `paidOnce`, `paidAlways`, `tripPaid` |

After paying, tap Otto's orb to start again.
