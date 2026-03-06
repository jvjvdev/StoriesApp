import Combine
import Foundation

@MainActor
final class StoryViewerViewModel: ObservableObject {
    @Published private(set) var model: Model

    private let container: StoriesContainer
    private let imagePrefetcher: ImagePrefetching
    private var cancellables: Set<AnyCancellable> = []

    init(
        container: StoriesContainer,
        imagePrefetcher: ImagePrefetching = URLSessionImagePrefetcher.shared,
        startingFeedEntryID: String,
        model: Model = .init()
    ) {
        self.container = container
        self.imagePrefetcher = imagePrefetcher
        self.model = model
        self.model.startingFeedEntryID = startingFeedEntryID
        bindContainer()
        refreshFromContainer(resetIndexIfNeeded: true)
    }

    func onAppear() {
        markCurrentSeen()
        prefetchAroundCurrent()
    }

    /// Advance to the next slide within the current story, or to the next story.
    /// Returns `true` when the viewer should dismiss (past the last slide of the last story).
    func goToNextOrDismiss() -> Bool {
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
        markCurrentSeen()
        prefetchAroundCurrent()
        cancelFarBehind()
        return false
    }

    /// Go to the previous slide, crossing story boundaries when needed.
    func goToPrevious() {
        if model.currentSlideIndex > 0 {
            model.currentSlideIndex -= 1
        } else if model.currentStoryGroupIndex > 0 {
            model.currentStoryGroupIndex -= 1
            let prevGroup = model.currentStoryGroup
            model.currentSlideIndex = max(0, prevGroup.count - 1)
        } else {
            return
        }
        markCurrentSeen()
        prefetchAroundCurrent()
        cancelFarBehind()
    }

    func toggleLikeCurrentStory() {
        guard let storyID = model.currentEntry?.storyID else { return }
        container.toggleLike(storyID: storyID)
        refreshFromContainer(resetIndexIfNeeded: false)
    }

    private func markCurrentSeen() {
        guard let storyID = model.currentEntry?.storyID else { return }
        container.markSeen(storyID: storyID)
    }

    private func bindContainer() {
        container.$visibleFeedEntries
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshFromContainer(resetIndexIfNeeded: false)
            }
            .store(in: &cancellables)
    }

    private func refreshFromContainer(resetIndexIfNeeded: Bool) {
        let entries = container.entries(startingAtFeedEntryID: model.startingFeedEntryID)
        guard !entries.isEmpty else {
            model.entries = []
            model.currentStoryGroupIndex = 0
            model.currentSlideIndex = 0
            return
        }

        if resetIndexIfNeeded || model.entries.isEmpty {
            model.entries = entries
            model.currentStoryGroupIndex = 0
            model.currentSlideIndex = 0
            return
        }

        let currentID = model.currentEntry?.id
        model.entries = entries

        if let currentID {
            let groups = model.storyGroups
            for (gi, group) in groups.enumerated() {
                if let si = group.firstIndex(where: { $0.id == currentID }) {
                    model.currentStoryGroupIndex = gi
                    model.currentSlideIndex = si
                    return
                }
            }
        }

        let groups = model.storyGroups
        model.currentStoryGroupIndex = min(model.currentStoryGroupIndex, max(0, groups.count - 1))
        let group = model.currentStoryGroup
        model.currentSlideIndex = min(model.currentSlideIndex, max(0, group.count - 1))
    }

    private func prefetchAroundCurrent() {
        guard !model.entries.isEmpty else { return }

        let flat = model.flatIndex
        let end = min(model.entries.count, flat + 4)
        guard flat < end else { return }

        let urls = model.entries[flat..<end].map { $0.item.mediaURL }
        imagePrefetcher.prefetch(urls: urls)
    }

    private func cancelFarBehind() {
        let flat = model.flatIndex
        let cutoff = flat - 3
        guard cutoff > 0 else { return }

        let urls = model.entries[0..<cutoff].map { $0.item.mediaURL }
        imagePrefetcher.cancel(urls: urls)
    }
}
