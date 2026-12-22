# Otto: how we work

One SwiftUI screen and its animation, made to be recorded and posted on X. `README.md` says what it is and how to run it.

- **Work on `main`** (the user, 22 Dec). Pull before starting, push each change.
- **Check it on GitHub's Mac before handing over.** This repo is public, so those minutes are free. Every push that touches the app runs `.github/workflows/snap.yml`: it builds, photographs every `OTTO_STATE` and records both demos. Look at the shots, and at the recordings frame by frame.
- **End a reply that changed the app with the command that opens it**: `cd ~/bottom-sheet-animation-1 && git pull && OTTO_DEMO=always ./scripts/run.sh`.
- **Never copy a reference.** Take the idea (dark metal, one light, a counter), not the object, the layout or the wireframe moment.
- This repo is public: nothing from client projects goes in it.

## Where things are

| Path | What |
| --- | --- |
| `Otto/Approval/KeyTravel.swift` | The key's depths and what each allows. Read from where the key rests, never from a flick |
| `Otto/Approval/ApprovalModel.swift` | State, the order things happen in after letting go, the demo |
| `Otto/Approval/LockBlock.swift` | The machine: counter, plate, slot, lamps, the drag |
| `Otto/Approval/Key.swift`, `Reel.swift`, `Paint.swift` | The key, a counter wheel, colours and grain |
| `Otto/Approval/Copy.swift` | The sheet's words |
| `Otto/App/TripScreen.swift` | The screen behind |

The project uses a synchronized folder: a file added under `Otto/` is in the app. Everything has a Reduce Motion version and works from VoiceOver's actions.
