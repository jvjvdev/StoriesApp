import Combine
import Foundation

@MainActor
final class StoryListViewModel: ObservableObject {
    @Published private(set) var model: Model

    let container: StoriesContainer
    let imagePrefetcher: ImagePrefetching
    private var cancellables: Set<AnyCancellable> = []

    init(
        container: StoriesContainer,
        imagePrefetcher: ImagePrefetching = URLSessionImagePrefetcher.shared,
        model: Model = .init()
    ) {
        self.container = container
        self.imagePrefetcher = imagePrefetcher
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
        prefetchLookahead(fromEntryID: entryID)
        cancelFarBehind(fromEntryID: entryID)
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
        prefetchInitial()
    }

    private func prefetchInitial() {
        let urls = model.entries
            .prefix(8)
            .flatMap { [$0.item.content.avatarURL, $0.item.content.mediaURL] }
        imagePrefetcher.prefetch(urls: urls)
    }

    private func prefetchLookahead(fromEntryID entryID: String) {
        guard let index = model.entries.firstIndex(where: { $0.id == entryID }) else { return }
        let start = index + 1
        let end = min(model.entries.count, start + 6)
        guard start < end else { return }
        let urls = model.entries[start..<end]
            .flatMap { [$0.item.content.avatarURL, $0.item.content.mediaURL] }
        imagePrefetcher.prefetch(urls: urls)
    }

    private func cancelFarBehind(fromEntryID entryID: String) {
        guard let index = model.entries.firstIndex(where: { $0.id == entryID }) else { return }
        let cutoff = index - 12
        guard cutoff > 0 else { return }

        let urls = model.entries[0..<cutoff]
            .flatMap { [$0.item.content.avatarURL, $0.item.content.mediaURL] }
        imagePrefetcher.cancel(urls: urls)
    }
}
