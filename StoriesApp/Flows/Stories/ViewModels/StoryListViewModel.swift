import Combine
import Foundation

@MainActor
final class StoryListViewModel: ObservableObject {
    @Published private(set) var model: Model

    let container: StoriesContainer
    private var cancellables: Set<AnyCancellable> = []

    init(container: StoriesContainer, model: Model = .init()) {
        self.container = container
        self.model = model
        bindContainer()
    }

    func loadIfNeeded() {
        guard model.hasLoadedOnce == false else { return }
        model.isLoading = true
        model.errorMessage = nil

        do {
            try container.bootstrap()
            model.hasLoadedOnce = true
            refreshEntries()
        } catch {
            model.isLoading = false
            model.errorMessage = error.localizedDescription
            model.entries = []
            model.isEmpty = true
        }
    }

    func didAppearEntry(_ entryID: String) {
        container.loadNextPageIfNeeded(currentEntryID: entryID)
        refreshEntries()
    }

    func retry() {
        model.hasLoadedOnce = false
        loadIfNeeded()
    }

    private func bindContainer() {
        container.$visibleFeedEntries
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshEntries()
            }
            .store(in: &cancellables)
    }

    private func refreshEntries() {
        model.entries = container.visibleFeedEntries
        model.isLoading = false
        model.isEmpty = model.entries.isEmpty
    }
}
