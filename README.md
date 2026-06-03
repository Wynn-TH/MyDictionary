# Dictionary

Native iPhone vocabulary app for capturing English words from photos and screenshots.

## Website

The project intro page lives at `docs/index.html`. After pushing to GitHub, enable GitHub Pages with the `docs/` folder as the source to publish it.

## Run In Simulator

```bash
xcodebuild -project Dictionary.xcodeproj -scheme Dictionary -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' CODE_SIGNING_ALLOWED=NO build
```

If that simulator is not available, list installed devices:

```bash
xcrun simctl list devices available
```

Then replace the destination with an installed simulator.

## Install On iPhone

1. Open `Dictionary.xcodeproj` in Xcode.
2. Select the `Dictionary` target.
3. Set Signing & Capabilities to your Apple ID team.
4. Connect the iPhone by USB or enable wireless debugging.
5. Select the iPhone as the run destination.
6. Press Run.

## First Manual Test

1. Open the app.
2. Go to 捕捉.
3. Import a screenshot or photo with English text.
4. Wait for OCR labels.
5. Tap several words.
6. Save them.
7. Open 单词本 and confirm the words appear.
8. Open 复习 and complete one flashcard round.
