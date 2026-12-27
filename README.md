<p align="center">
  <img src="docs/icon.png" width="128" alt="addictshun app icon: the word addict struck through above the word shun">
</p>

<h1 align="center">addictshun</h1>

<p align="center">
  An iOS app that makes doom-scrolling cost something.<br>
  Block the apps that pull you in, and walk to get five minutes back.
</p>

<p align="center">
  <img src="docs/screenshots/walk.png" width="24%" alt="Home, showing 360 steps to go">
  <img src="docs/screenshots/ready.png" width="24%" alt="Five minutes earned, with a button to hold to open">
  <img src="docs/screenshots/open.png" width="24%" alt="A pass running, counting down until everything locks again">
  <img src="docs/screenshots/notes.png" width="24%" alt="Notes written instead of scrolling, each with what led to it">
</p>

<p align="center"><sub>Simulator screenshots with made-up data.</sub></p>

## What it does

**Blocks the apps you choose.** You pick apps and websites with Apple's Screen Time picker. New blocks start right away.

**1,000 steps earn 5 minutes.** Passes don't stack. Only steps you take after the last pass ended count towards the next one, so a long morning walk is still one pass. When the five minutes are up, everything blocks again, even if addictshun is closed.

**Unblocking is slow on purpose.** Untick an app and it stays blocked for an hour. Then it opens for five minutes and blocks again. You can change your mind while you wait.

**Gives you something else to do.** Write down what's pulling at you, tag what led to it, and read it back later. The app tells you what pulled you most this week. Notes stay on your phone.

## The shield

When you open a blocked app you get a shield instead. It has two buttons: close it, or write it down.

Each time you close it, the branch on the shield climbs higher. The third try within 30 minutes crosses the red line, and you get a notification asking you to write down what's going on.

<p align="center">
  <img src="docs/screenshots/emblem1.png" width="30%" alt="The shield art on the first try: a short branch off a timeline">
  <img src="docs/screenshots/emblem2.png" width="30%" alt="On the second try the branch is near the red line">
  <img src="docs/screenshots/emblem3.png" width="30%" alt="On the third try the branch crosses the red line">
</p>

<p align="center"><sub>The shield's artwork. Shields only appear on a real device.</sub></p>

## What it can't stop

It adds friction. It isn't a lock.

- **You can turn it off in Settings.** Removing addictshun's Screen Time access there lifts every block.
- **You can delete it.** That removes the blocks too.
- **Pick apps one by one.** Ticking a whole category in the picker doesn't block it yet.
- **Only this iPhone's steps count.** It reads the phone's motion sensor, not Health or your watch.
- **Changing the clock won't skip the wait**, because addictshun requires automatic date and time while anything is blocked.

## Building it

You need Xcode 27 (developed with 27.3), an iPhone on iOS 18 or later, and an Apple Developer account that can use the Family Controls capability. Blocking and step counting don't work in the simulator.

1. Open `addictshun.xcodeproj`.
2. For all four targets (`addictshun`, `ShunBlock`, `ShunAction`, `ShunMonitor`), choose your own team and change the bundle identifiers.
3. Replace the app group `group.aaravgupta.addictshun` with your own, both under Signing & Capabilities and in [`AddictionReliefStore.swift`](Shared/AddictionReliefStore.swift).
4. Run on your phone and allow Screen Time, Motion & Fitness and notifications.

There are no third-party packages.

## How it's put together

SwiftUI, plus three Screen Time extensions that share state through an app group.

| Folder | What's in it |
|---|---|
| `addictshun` | The app: home, choosing blocks and writing notes |
| `ShunBlock` | Draws the shield |
| `ShunAction` | Handles the shield's buttons |
| `ShunMonitor` | Opens and closes blocks on time while the app is closed |
| `Shared` | The blocking rules, storage and colours |

The rules for steps, passes and the one-hour wait are all in [`BlockState.swift`](Shared/BlockState.swift).

A second app icon is included. Tap the title on the home screen to switch.

## Licence

Copyright © 2025–2026 Aarav Gupta

addictshun is free software under the [GNU General Public License v3.0](LICENSE). You can use, study, change and share it, and if you distribute a version of it, you have to share that version's source under the same licence. It comes with no warranty.
