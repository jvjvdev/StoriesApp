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

    func goToNextOrDismiss() -> Bool {
        guard model.currentIndex + 1 < model.entries.count else {
            return true
        }
        model.currentIndex += 1
        markCurrentSeen()
        prefetchAroundCurrent()
        cancelFarBehind()
        return false
    }

    func goToPrevious() {
        guard model.currentIndex > 0 else { return }
        model.currentIndex -= 1
        markCurrentSeen()
        prefetchAroundCurrent()
        cancelFarBehind()
    }

    func setCurrentIndex(_ index: Int) {
        let clamped = min(max(0, index), max(0, model.entries.count - 1))
        guard model.entries.indices.contains(clamped) else { return }
        model.currentIndex = clamped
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
        // Don't refresh here: when visibleFeedEntries changes, bindContainer's subscription will call refreshFromContainer.
        // When going back to an already-seen story, the container doesn't change, so no refresh—we already updated currentIndex.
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
            model.currentIndex = 0
            return
        }

        if resetIndexIfNeeded || model.entries.isEmpty {
            model.entries = entries
            model.currentIndex = 0
            return
        }

        let currentID = model.currentEntry?.id
        model.entries = entries

        if let currentID,
           let index = model.entries.firstIndex(where: { $0.id == currentID }) {
            model.currentIndex = index
        } else {
            model.currentIndex = min(model.currentIndex, max(0, model.entries.count - 1))
        }
    }

    private func prefetchAroundCurrent() {
        guard !model.entries.isEmpty else { return }

        let start = model.currentIndex
        let end = min(model.entries.count, start + 4)
        guard start < end else { return }

        let urls = model.entries[start..<end].map { $0.item.content.mediaURL }
        imagePrefetcher.prefetch(urls: urls)
    }

    private func cancelFarBehind() {
        let cutoff = model.currentIndex - 3
        guard cutoff > 0 else { return }

        let urls = model.entries[0..<cutoff].map { $0.item.content.mediaURL }
        imagePrefetcher.cancel(urls: urls)
    }
}
