# StoriesApp

An Instagram Stories-like feature demo built for iOS using SwiftUI. It showcases a horizontally scrollable story rail with full-screen viewer, auto-advancing slides, like/unlike interactions, and persistent seen/like state — all implemented without third-party dependencies.

## Features

- **Story rail** — horizontal scrollable list of story bubbles with seen/unseen ring indicators
- **Infinite pagination** — base story content repeats as the user scrolls, cycling pages seamlessly
- **Full-screen viewer** — tap a bubble to open a viewer with a 3-item sliding window (previous / current / next) for smooth transitions
- **Auto-advance** — each slide advances automatically after 5 seconds with an animated segmented progress bar
- **Tap navigation** — tap the left half to go back, tap the right half to advance or dismiss
- **Like / Unlike** — toggle a like on any story from within the viewer
- **Persistence** — seen state and like state survive app restarts via `UserDefaults`
- **Image prefetching** — lookahead prefetching while scrolling the story rail for fluid performance

## Things to improve

There are a few things that I would have improved with more time.
- I would add more tests, specially testing more the repository layer. That said, the implementation is testable already. There are some tests for View Models.
- Better review the SwiftUI views and see what can be simplified, what can be reused, improve readability.
- The UX has the core functionality, but could have more finer details. Also, the person's avatar loading is not a snappy as it should be.
- Add router to handle flow navigation

## Architecture

The architecture of the project is MVVM with Repository and DataSource.

## Project Structure

```
StoriesApp/
├── Core/
│   ├── ImagePrefetcher.swift        # URLSession-based image prefetcher
│   └── RemoteImageView.swift        # AsyncImage wrapper with NSCache-backed cache
├── Flows/
│   └── Stories/
│       ├── Models/                  # Nested Model types for each view model
│       ├── Views/                   # Reusable sub-views (StoryBubbleView, StoryProgressView)
│       ├── StoriesFeedViewModel     # Shared feed state: pagination, seen, likes
│       ├── StoryListScreen          # Horizontal story rail screen
│       ├── StoryListViewModel       # Drives the story rail
│       ├── StoryViewerScreen        # Full-screen story viewer
│       └── StoryViewerViewModel     # Drives the viewer (slide position, auto-advance)
├── Services/
│   ├── StoryContentDataSource       # Loads stories.json from bundle
│   ├── StoryContentAPIClient        # (Scaffolded) remote API client stub
│   ├── StoryRepository              # Maps DTOs to domain models
│   ├── StoryStateDataSource         # UserDefaults-backed seen/like persistence
│   └── StoryStateRepository         # Read/write user state for stories
└── StoriesFlowRootScreen            # Composition root — wires the full dependency graph
```


## Requirements

- Xcode 15+
- iOS 17+
- No third-party dependencies

## Running the App

1. Open `StoriesApp.xcodeproj` in Xcode.
2. Select a simulator or device running iOS 17+.
3. Press **Run** (⌘R).

To run the tests: **⌘U**.
