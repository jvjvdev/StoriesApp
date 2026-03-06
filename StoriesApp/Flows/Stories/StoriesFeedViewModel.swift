import Combine
import Foundation

/// Coordinates the stories feed from initial bootstrap through viewer interaction.
/// It loads the source `StoryContent` models from the repository, hydrates persisted
/// per-story user state from the store, and exposes a paginated sequence of
/// `StoryFeedEntry` values tailored for presentation. It also keeps visible entries
/// in sync when stories are seen or liked and persists those state changes so the
/// feed and viewer reflect consistent progress across launches.
@MainActor
final class StoriesFeedViewModel: ObservableObject {
    @Published private(set) var visibleFeedEntries: [StoryFeedEntry] = []

    private let repository: StoryRepository
    private let stateStore: StoryStateRepository
    private let pageSize: Int
    private let loadThreshold: Int

    private(set) var baseStories: [StoryContent] = []
    private var userStates: [String: StoryUserState] = [:]
    private var loadedPageCount = 0
    private var isAppendingPage = false

    init(
        repository: StoryRepository,
        stateStore: StoryStateRepository,
        pageSize: Int? = nil,
        loadThreshold: Int = 3
    ) {
        self.repository = repository
        self.stateStore = stateStore
        self.pageSize = pageSize ?? 0
        self.loadThreshold = max(1, loadThreshold)
    }

    func bootstrap() async throws {
        baseStories = try await repository.loadStoryContent()
        userStates = await stateStore.loadStates()
        visibleFeedEntries = []
        loadedPageCount = 0
        appendNextPageIfPossible()
    }

    func loadNextPageIfNeeded(currentEntryID: String?) {
        guard !visibleFeedEntries.isEmpty else { return }
        guard let currentEntryID else { return }
        guard let index = visibleFeedEntries.firstIndex(where: { $0.id == currentEntryID }) else { return }

        if index >= visibleFeedEntries.count - loadThreshold {
            appendNextPageIfPossible()
        }
    }

    func entry(forFeedEntryID id: String) -> StoryFeedEntry? {
        visibleFeedEntries.first(where: { $0.id == id })
    }

    func entries(startingAtFeedEntryID id: String) -> [StoryFeedEntry] {
        guard let startIndex = visibleFeedEntries.firstIndex(where: { $0.id == id }) else {
            return visibleFeedEntries
        }
        return Array(visibleFeedEntries[startIndex...])
    }

    func markSeen(storyID: String) {
        var state = userStates[storyID] ?? StoryUserState(storyID: storyID, isSeen: false, isLiked: false, lastSeenAt: nil)
        guard state.isSeen == false else { return }
        state.isSeen = true
        state.lastSeenAt = Date()
        userStates[storyID] = state
        updateVisibleEntries(for: storyID)
        persistUserStates()
    }

    func toggleLike(storyID: String) {
        var state = userStates[storyID] ?? StoryUserState(storyID: storyID, isSeen: false, isLiked: false, lastSeenAt: nil)
        state.isLiked.toggle()
        userStates[storyID] = state
        updateVisibleEntries(for: storyID)
        persistUserStates()
    }

    private func appendNextPageIfPossible() {
        guard !isAppendingPage else { return }
        guard !baseStories.isEmpty else { return }

        isAppendingPage = true
        let pageIndex = loadedPageCount
        let slice = nextPageSlice()

        var entries: [StoryFeedEntry] = []
        for (storyOffset, story) in slice.enumerated() {
            let state = userStates[story.id] ?? StoryUserState(storyID: story.id, isSeen: false, isLiked: false, lastSeenAt: nil)
            for (slideIndex, mediaURL) in story.mediaURLs.enumerated() {
                let item = StoryItem(content: story, mediaURL: mediaURL, isSeen: state.isSeen, isLiked: state.isLiked)
                let feedEntryID = "page-\(pageIndex)-story-\(story.id)-offset-\(storyOffset)-slide-\(slideIndex)"
                entries.append(StoryFeedEntry(id: feedEntryID, storyID: story.id, pageIndex: pageIndex, item: item))
            }
        }

        visibleFeedEntries.append(contentsOf: entries)
        loadedPageCount += 1
        isAppendingPage = false
    }

    private func nextPageSlice() -> [StoryContent] {
        let effectivePageSize = pageSize > 0 ? min(pageSize, baseStories.count) : baseStories.count
        let start = (loadedPageCount * effectivePageSize) % baseStories.count

        if start + effectivePageSize <= baseStories.count {
            return Array(baseStories[start..<(start + effectivePageSize)])
        }

        let firstChunk = Array(baseStories[start...])
        let secondCount = effectivePageSize - firstChunk.count
        let secondChunk = Array(baseStories[0..<secondCount])
        return firstChunk + secondChunk
    }

    private func updateVisibleEntries(for storyID: String) {
        guard let state = userStates[storyID] else { return }

        visibleFeedEntries = visibleFeedEntries.map { entry in
            guard entry.storyID == storyID else { return entry }
            let updatedItem = StoryItem(
                content: entry.item.content,
                mediaURL: entry.item.mediaURL,
                isSeen: state.isSeen,
                isLiked: state.isLiked
            )
            return StoryFeedEntry(
                id: entry.id,
                storyID: entry.storyID,
                pageIndex: entry.pageIndex,
                item: updatedItem
            )
        }
    }

    private func persistUserStates() {
        let snapshot = userStates
        let store = stateStore
        Task {
            await store.save(snapshot)
        }
    }
}
