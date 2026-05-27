# Image Vocabulary iOS App Design

## Overview

This project is a native iPhone app for capturing, saving, and reviewing English vocabulary from real visual sources. The main workflow is:

1. Take a photo or import an image.
2. Run OCR on the image.
3. Tap words directly on the image.
4. Save selected words as vocabulary cards.
5. Review saved words later with image-backed flashcards.

The first version is a local-first SwiftUI app. It should be usable without network access for capture, storage, browsing, and review. AI explanations and iCloud sync are planned extension points, not required for the core workflow.

## Goals

- Let the user capture vocabulary from books, exams, paper materials, real-world scenes, menus, packaging, screenshots, and web images.
- Make word saving fast: select words directly from the OCR image instead of typing them manually.
- Preserve visual memory by linking each word to its source image and a cropped local image region.
- Keep word cards focused on the most important study content: word, phonetic transcription, Chinese meaning, source context, and review status.
- Provide a simple daily review flow with a due list and flashcards.
- Keep the app installable on the user's iPhone through Xcode during early development.

## Non-Goals For The First Version

- Public App Store release.
- Account system.
- Social sharing.
- Multi-device sync as a shipped feature.
- Full Anki compatibility.
- Automatic AI explanation for every saved word.
- Complex learning analytics.

## Product Structure

The app uses four bottom tabs:

### Capture

Capture is the primary entry point for adding new words.

- Take a photo with the camera.
- Import from Photos or screenshots.
- Run OCR on the selected image.
- Display recognized words as tappable regions over the image.
- Support selecting multiple words before saving.
- Save each selected word with its source image, local crop, context, and OCR metadata.

### Wordbook

Wordbook is the main vocabulary library.

- List all saved words.
- Search by word, Chinese meaning, tag, and source.
- Filter by tag, date, source type, and review status.
- Open a word detail card.
- Edit word, phonetic transcription, meaning, context, tags, and notes.

### Review

Review is the daily study area.

- Show a list/count of words due today.
- Enter flashcard mode.
- Show word with image/context first.
- Reveal meaning and phonetic transcription on tap.
- Let the user mark the result as "unknown", "uncertain", or "known".
- Use the result to update the next review date.

### Settings

Settings contains configuration and future expansion points.

- AI explanation configuration.
- Dictionary source preferences.
- Data backup/export options.
- Future iCloud sync entry.
- Privacy notes for local storage and optional network use.

## Word Card Design

The default card should stay focused. The primary visible fields are:

- Word
- Phonetic transcription
- Chinese meaning
- Source sentence or surrounding context
- Source image or cropped image region
- Review status

Secondary fields can exist but should not dominate the card:

- Part of speech
- Example sentence
- User notes
- Tags
- AI explanation
- AI memory hint

AI content is shown only after the user explicitly requests it.

## Technical Architecture

### Platform

- Native iOS app.
- SwiftUI for UI.
- Minimum deployment target should be chosen during implementation based on Xcode and device support. Prefer a modern target that supports SwiftData and current Vision APIs.

### OCR

Use Apple's Vision framework for local OCR.

Responsibilities:

- Accept an image from camera or Photos.
- Run text recognition.
- Normalize recognized text into word-level items.
- Preserve each item's bounding box for image overlay selection.
- Preserve line or sentence context when possible.

### Storage

Use SwiftData for structured local data.

Store image files in the app sandbox file system. Database records should store file references, not large image blobs.

This keeps the model easier to migrate later to CloudKit and avoids bloating the database with original images.

### Services

The app should be split into clear service boundaries:

- `ImageImportService`: handles camera and photo import.
- `OCRService`: wraps Vision text recognition.
- `WordSelectionService`: maps OCR results to tappable image regions and selected words.
- `DictionaryService`: provides phonetic transcription and Chinese meaning.
- `WordRepository`: reads and writes SwiftData models.
- `ReviewScheduler`: calculates due dates and review state.
- `AIExplanationService`: optional interface for AI-generated explanations.
- `SyncService`: future interface for iCloud/CloudKit sync.

`AIExplanationService` and `SyncService` can start as protocols or placeholders so the app architecture does not need to be rewritten later.

## Data Model

### CapturedImage

Represents an imported or captured image.

Fields:

- id
- createdAt
- sourceType: camera, photoLibrary, screenshot, other
- originalImagePath
- thumbnailImagePath
- ocrCompletedAt
- ocrRawText
- recognitionLanguage

### RecognizedTextItem

Represents a recognized text unit from OCR.

Fields:

- id
- capturedImageId
- text
- normalizedText
- boundingBox
- lineIndex
- contextBefore
- contextAfter
- confidence

### WordEntry

Represents a saved vocabulary word.

Fields:

- id
- word
- normalizedWord
- phonetic
- chineseMeaning
- partOfSpeech
- sourceContext
- capturedImageId
- sourceTextItemId
- cropImagePath
- notes
- createdAt
- updatedAt
- reviewStateId

### ReviewState

Represents review scheduling state.

Fields:

- id
- wordEntryId
- familiarityLevel
- reviewCount
- lastReviewedAt
- nextReviewAt
- lastReviewResult

### Tag

Represents a user-defined label.

Fields:

- id
- name
- color
- createdAt

### WordTag

Represents the many-to-many relationship between words and tags.

Fields:

- wordEntryId
- tagId

## Review Algorithm

The first version uses a lightweight spaced repetition model:

- Unknown: review again today or tomorrow.
- Uncertain: review after a short interval.
- Known: increase the interval gradually.

The model should be deterministic and easy to test. It can later be replaced by an SM-2 style algorithm without changing the review UI.

## AI Explanation

AI is an enhancement, not a dependency.

Behavior:

- The app does not call AI automatically when saving words.
- A word card has an "AI Explain" action.
- When tapped, the app sends only the required word and context.
- If the source image is used in a future multimodal request, the UI must clearly indicate that image data may be sent.
- AI results are cached on the word card.
- Network or API failure must not block local word saving or review.

Possible AI outputs:

- Context-aware Chinese explanation.
- Example sentence.
- Memory hint.
- Common confusion warning.

## iCloud Expansion

The first version stores data locally. The model should stay CloudKit-friendly:

- Stable IDs.
- Avoid storing large image blobs directly in SwiftData records.
- Keep image references separate from structured word records.
- Avoid app logic that assumes only one device forever.

The future sync layer can be introduced through `SyncService`.

## Error Handling

OCR inaccuracies:

- Allow manual editing of selected words.
- Allow deleting incorrect OCR regions.

Large or dense images:

- Support image zoom.
- Support multi-select.
- Keep selection state visible.

Missing dictionary result:

- Allow the word card to be saved.
- Mark missing phonetic or meaning fields as incomplete.
- Let the user edit them later.

AI failure:

- Show a non-blocking error.
- Keep the original word card usable.

Image file missing:

- Keep the text card available.
- Show a missing-image placeholder.

Duplicate words:

- Detect existing normalized words.
- Offer to merge, add another source, or create a separate entry.

## Testing Strategy

Core tests should cover:

- OCR result normalization.
- Mapping OCR bounding boxes to image overlay coordinates.
- Multi-select save behavior.
- Duplicate word handling.
- Dictionary lookup fallback behavior.
- Review scheduling after unknown, uncertain, and known results.
- Word card loading without network.
- Image file reference integrity.
- AI service failure handling.

Manual device testing should cover:

- Camera capture.
- Photo import.
- Screenshot import.
- Zoom and tap selection on dense text.
- Offline use.
- Xcode install on the user's iPhone.

## iPhone Installation Plan

Early development should use direct Xcode installation:

1. Create a SwiftUI iOS project.
2. Configure signing with the user's Apple ID.
3. Connect the iPhone by USB or wireless debugging.
4. Build and run from Xcode.
5. Iterate on device with real photos and screenshots.

If the app later needs longer-term distribution or installation on other devices, consider Apple Developer Program and TestFlight.

## Implementation Phases

### Phase 1: Project Foundation

- Create SwiftUI project.
- Add tab navigation.
- Add SwiftData models.
- Add local image file storage helpers.

### Phase 2: Capture And OCR

- Add camera/photo import.
- Run Vision OCR.
- Display recognized word overlays.
- Support word selection.

### Phase 3: Word Cards

- Save selected words.
- Create word detail UI.
- Add dictionary lookup for phonetic transcription and Chinese meaning.
- Add manual editing.

### Phase 4: Wordbook

- Add list, search, filters, and tags.
- Add source image previews.

### Phase 5: Review

- Add due list.
- Add flashcard flow.
- Add review scheduling.

### Phase 6: Optional Enhancements

- Add AI explanation service.
- Add export/backup.
- Prepare CloudKit/iCloud sync path.

## Default Implementation Decisions

- Minimum iOS version: target iOS 17 or newer so SwiftData can be used cleanly.
- Dictionary source: start with a bundled local dictionary data file for phonetic transcription and Chinese meaning. Keep the lookup API replaceable.
- AI integration: first build the `AIExplanationService` interface and a disabled UI state. Add a working OpenAI-backed implementation after the local capture, wordbook, and review flows are stable.
- Duplicate behavior: if a normalized word already exists, add the new image/context as an additional source on the existing word by default. Allow the user to create a separate entry from the save confirmation UI.
