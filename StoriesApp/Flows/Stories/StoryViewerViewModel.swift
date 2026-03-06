import Combine
import Foundation

@MainActor
final class StoryViewerViewModel: ObservableObject {
    @Published private(set) var model: Model

    let slideDuration: TimeInterval
    private let feedViewModel: StoriesFeedViewModel
    private let imagePrefetcher: ImagePrefetching
    private var cancellables: Set<AnyCancellable> = []
    private var autoAdvanceTask: Task<Void, Never>?

    init(
        feedViewModel: StoriesFeedViewModel,
        imagePrefetcher: ImagePrefetching,
        startingFeedEntryID: String,
        slideDuration: TimeInterval = 5
    ) {
        self.feedViewModel = feedViewModel
        self.imagePrefetcher = imagePrefetcher
        self.slideDuration = slideDuration
        self.model = .init()
        self.model.startingFeedEntryID = startingFeedEntryID
        bindContainer()
        refreshFromContainer(resetIndexIfNeeded: true)
    }

    func onAppear() async {
        await markCurrentSeen()
        prefetchAroundCurrent()
        scheduleAutoAdvance()
    }

    func onDisappear() {
        autoAdvanceTask?.cancel()
        autoAdvanceTask = nil
    }

    func clearShouldDismiss() {
        model.shouldDismiss = false
    }

    /// Toggles the like state for the story currently being viewed.
    func toggleLikeCurrentStory() async {
        guard let storyID = model.currentEntry?.storyID else { return }
        await feedViewModel.toggleLike(storyID: storyID)
        refreshFromContainer(resetIndexIfNeeded: false)
    }

    /// Marks the currently displayed story as seen in the container.
    private func markCurrentSeen() async {
        guard let storyID = model.currentEntry?.storyID else { return }
        await feedViewModel.markSeen(storyID: storyID)
    }
}

// MARK: - Navigation

extension StoryViewerViewModel {
    /// Advance to the next slide within the current story, or to the next story.
    /// Returns `true` when the viewer should dismiss (past the last slide of the last story).
    func goToNextOrDismiss() async -> Bool {
        let group = model.currentStoryGroup
        if model.currentSlideIndex + 1 < group.count {
            model.currentSlideIndex += 1
        } else {
            let groups = model.storyGroups
            if model.currentStoryGroupIndex + 1 < groups.count {
                model.currentStoryGroupIndex += 1
                model.currentSlideIndex = 0
            } else {
                return true
            }
        }
        await markCurrentSeen()
        prefetchAroundCurrent()
        cancelFarBehind()
        model.autoAdvanceProgress = 0
        scheduleAutoAdvance()
        return false
    }

    /// Go to the previous slide, crossing story boundaries when needed.
    func goToPrevious() async {
        // Move within current story: go to previous slide.
        if model.currentSlideIndex > 0 {
            model.currentSlideIndex -= 1
        // At first slide of current group: jump to previous group's last slide.
        } else if model.currentStoryGroupIndex > 0 {
            model.currentStoryGroupIndex -= 1
            let prevGroup = model.currentStoryGroup
            model.currentSlideIndex = max(0, prevGroup.count - 1)
        // Already at first slide of first group: nowhere to go.
        } else {
            return
        }
        // Keep state and prefetch in sync with new position.
        await markCurrentSeen()
        prefetchAroundCurrent()
        cancelFarBehind()
        model.autoAdvanceProgress = 0
        scheduleAutoAdvance()
    }
}

// MARK: - Auto-advance

private extension StoryViewerViewModel {
    func scheduleAutoAdvance() {
        autoAdvanceTask?.cancel()
        guard !model.entries.isEmpty else { return }

        autoAdvanceTask = Task { [weak self] in
            guard let self else { return }
            let tickInterval: TimeInterval = 0.05
            let totalTicks = Int((self.slideDuration / tickInterval).rounded())

            for tick in 1...totalTicks {
                guard !Task.isCancelled else { return }
                try? await Task.sleep(nanoseconds: UInt64(tickInterval * 1_000_000_000))
                guard !Task.isCancelled else { return }
                self.model.autoAdvanceProgress = Double(tick) / Double(totalTicks)
            }

            guard !Task.isCancelled else { return }
            await self.performAutoAdvance()
        }
    }

    func performAutoAdvance() async {
        let shouldDismiss = await goToNextOrDismiss()
        if shouldDismiss {
            autoAdvanceTask = nil
            model.shouldDismiss = true
        }
        // When goToNextOrDismiss() returns false, it already calls scheduleAutoAdvance() internally.
    }
}

// MARK: - Prefetching

private extension StoryViewerViewModel {
    /// Prefetches images for up to 4 entries ahead of the current position.
    func prefetchAroundCurrent() {
        guard !model.entries.isEmpty else { return }

        let flat = model.flatIndex
        let end = min(model.entries.count, flat + 4)
        guard flat < end else { return }

        let urls = model.entries[flat..<end].map { $0.item.mediaURL }
        imagePrefetcher.prefetch(urls: urls)
    }

    /// Cancels prefetch requests for entries more than 3 positions behind the current index.
    func cancelFarBehind() {
        let flat = model.flatIndex
        let cutoff = flat - 3
        guard cutoff > 0 else { return }

        let urls = model.entries[0..<cutoff].map { $0.item.mediaURL }
        imagePrefetcher.cancel(urls: urls)
    }
}

// MARK: - Container Reconciliation

private extension StoryViewerViewModel {
    /// Subscribes to the container's feed entry changes and refreshes the local model accordingly.
    func bindContainer() {
        feedViewModel.$visibleFeedEntries
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshFromContainer(resetIndexIfNeeded: false)
            }
            .store(in: &cancellables)
    }

    /// Reloads entries from the container and reconciles the current indices, preserving the
    /// user's position when possible unless `resetIndexIfNeeded` is `true`.
    func refreshFromContainer(resetIndexIfNeeded: Bool) {
        let entries = feedViewModel.entries(startingAtFeedEntryID: model.startingFeedEntryID)
        guard !entries.isEmpty else {
            resetEntries(to: [])
            return
        }

        if resetIndexIfNeeded || model.entries.isEmpty {
            resetEntries(to: entries)
            return
        }

        updateEntries(entries, preservingCurrentID: model.currentEntry?.id)
    }

    func resetEntries(to entries: [StoriesFeedViewModel.StoryFeedEntry]) {
        model.entries = entries
        model.currentStoryGroupIndex = 0
        model.currentSlideIndex = 0
    }

    func updateEntries(_ entries: [StoriesFeedViewModel.StoryFeedEntry], preservingCurrentID currentID: String?) {
        model.entries = entries
        if let currentID, restoreIndex(for: currentID) { return }
        clampCurrentIndex()
    }

    /// Searches the updated groups for the previously current entry and restores the indices to it.
    /// Returns `true` if the entry was found, `false` if it no longer exists.
    func restoreIndex(for currentID: String) -> Bool {
        for (gi, group) in model.storyGroups.enumerated() {
            if let si = group.firstIndex(where: { $0.id == currentID }) {
                model.currentStoryGroupIndex = gi
                model.currentSlideIndex = si
                return true
            }
        }
        return false
    }

    /// Clamps the current indices to valid bounds after the entry list changes.
    func clampCurrentIndex() {
        let groups = model.storyGroups
        model.currentStoryGroupIndex = min(model.currentStoryGroupIndex, max(0, groups.count - 1))
        model.currentSlideIndex = min(model.currentSlideIndex, max(0, model.currentStoryGroup.count - 1))
    }
}
