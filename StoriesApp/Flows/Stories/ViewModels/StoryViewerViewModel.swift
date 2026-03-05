import Combine
import Foundation

@MainActor
final class StoryViewerViewModel: ObservableObject {
    @Published private(set) var model: Model

    private let container: StoriesContainer
    private var cancellables: Set<AnyCancellable> = []

    init(container: StoriesContainer, startingFeedEntryID: String, model: Model = .init()) {
        self.container = container
        self.model = model
        self.model.startingFeedEntryID = startingFeedEntryID
        bindContainer()
        refreshFromContainer(resetIndexIfNeeded: true)
    }

    func onAppear() {
        markCurrentSeen()
    }

    func goToNextOrDismiss() -> Bool {
        guard model.currentIndex + 1 < model.entries.count else {
            return true
        }
        model.currentIndex += 1
        markCurrentSeen()
        return false
    }

    func goToPrevious() {
        guard model.currentIndex > 0 else { return }
        model.currentIndex -= 1
        markCurrentSeen()
    }

    func toggleLikeCurrentStory() {
        guard let storyID = model.currentEntry?.storyID else { return }
        container.toggleLike(storyID: storyID)
        refreshFromContainer(resetIndexIfNeeded: false)
    }

    private func markCurrentSeen() {
        guard let storyID = model.currentEntry?.storyID else { return }
        container.markSeen(storyID: storyID)
        refreshFromContainer(resetIndexIfNeeded: false)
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
}
