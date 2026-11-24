# Mindly (iOS)

> **⚠️ This is a shadow project and a work in progress (WIP). Only the `main` branch is public. All development happens privately.**

**A health and wellness app for iOS, currently in shadow mode.**

---

## What it is

Mindly is an AI-powered timer for iPhone. It helps you build better habits around **meditation**, **breathwork**, and **focused time**.

It isn't a plain countdown. The app learns from your sessions and your feedback, and it changes your sessions as you improve.

## Use cases

- **Learning to meditate.** Start with short, guided sessions. The timer adjusts length and pacing based on how each session went.
- **Improving your breathing.** Breathing exercises with rhythm cues that adapt as your control improves.
- **Getting better at managing your time.** Use it for any routine where steady, structured practice helps.

## How it works

- **AI + feedback loop.** After each session, you give quick feedback. The app uses it, along with your session history, to tune your next session.
- **Runs on your iPhone.** All AI runs on the iPhone's built-in AI hardware (Apple Neural Engine / Apple silicon) using Apple's frameworks such as Core ML. Your data stays on your phone. No cloud is needed.
- **Private by design.** Health and wellness data never leaves your phone for AI processing.

## Status

| | |
|---|---|
| **Category** | Health & Wellness |
| **Platform** | iOS 17+ (iPhone) |
| **Built with** | Swift, SwiftUI |
| **Stage** | 🌑 Shadow mode, WIP |
| **Public branch** | `main` only |

## What's in `main` today

An early SwiftUI app:

- **Meditate** and **Breathe** timers with a progress ring. Breathe adds an animated guide (in, hold, out, hold).
- **Feedback after every session.** Rate it 1 to 5, say if it was too easy, just right or too hard, and add a note.
- **Adaptive next session.** A coach suggests the next session's length and breath pattern from your history and feedback. It's a simple rule-based version for now. It will be replaced by an on-device Core ML model behind the same `SessionCoach` protocol.
- **History** of past sessions, stored only on the phone.

## Project structure

```
Mindly/
├── App/        MindlyApp.swift: app entry point
├── Models/     Session, Feedback, BreathPattern
├── Services/   TimerEngine, SessionStore (on-device storage), SessionCoach (adaptive logic)
└── Views/      Tabs, session screen, feedback sheet, history
project.yml     XcodeGen project spec
```

## Getting started

You need a Mac with Xcode 15 or later, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
```

```bash
xcodegen
```

```bash
open Mindly.xcodeproj
```

The `.xcodeproj` is generated from `project.yml` and isn't committed.

## About shadow mode

This project is being built in **shadow mode**. Development happens in a private repository. This public repo only receives the `main` branch, which is mirrored automatically when the private `main` is updated (see `.github/workflows/mirror-main.yml`). Roadmap details and releases will be shared when the project comes out of shadow mode.

---

© profoundr. All rights reserved.
