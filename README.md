# OrbitWeaver

An interactive gravity-simulation sandbox: place celestial bodies, watch N-body physics weave orbital trails into art, and save your favorite weaves to a gallery.

## Features

- **Sandbox**: drag bodies into the scene and watch gravity simulate their orbits in real time
- **Presets**: a catalog of ready-made scenes to load and remix
- **Gallery**: revisit your saved orbital weaves
- Live physics simulation via a built-in N-body `GravitySimulator`
- **Settings** and About screens
- Deep-link support for jumping straight into screens
- Fully offline — no accounts, no tracking

## Tech Stack

SwiftUI · Swift 6 · iOS 17+ · XcodeGen

## Getting Started

Generate the Xcode project and build:

```bash
xcodegen generate
xcodebuild -project OrbitWeaver.xcodeproj -scheme OrbitWeaver \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

Run the unit tests:

```bash
xcodebuild -project OrbitWeaver.xcodeproj -scheme OrbitWeaver \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```
