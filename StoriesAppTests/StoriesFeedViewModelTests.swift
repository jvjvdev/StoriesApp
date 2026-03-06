import XCTest
@testable import StoriesApp

@MainActor
final class StoriesFeedViewModelTests: XCTestCase {
    private var repository: MockStoryRepository!
    private var stateStore: MockStoryStateRepository!
    private var sut: StoriesFeedViewModel!

    override func setUp() {
        super.setUp()
        repository = MockStoryRepository()
        stateStore = MockStoryStateRepository()
        sut = StoriesFeedViewModel(repository: repository, stateStore: stateStore)
    }

    // MARK: - bootstrap

    func test_bootstrap_populatesVisibleEntries() async throws {
        repository.stubbedResult = .success([
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 2),
            StoryTestFixtures.makeStoryContent(id: "b", slideCount: 1)
        ])

        try await sut.bootstrap()

        // 2 slides for "a" + 1 slide for "b"
        XCTAssertEqual(sut.visibleFeedEntries.count, 3)
        XCTAssertEqual(sut.visibleFeedEntries.map(\.storyID), ["a", "a", "b"])
    }

    func test_bootstrap_appliesPersistedSeenAndLikedState() async throws {
        repository.stubbedResult = .success([
            StoryTestFixtures.makeStoryContent(id: "a")
        ])
        stateStore.stubbedStates = [
            "a": StoryTestFixtures.makeStoryUserState(storyID: "a", isSeen: true, isLiked: true)
        ]

        try await sut.bootstrap()

        let entry = try XCTUnwrap(sut.visibleFeedEntries.first)
        XCTAssertTrue(entry.item.isSeen)
        XCTAssertTrue(entry.item.isLiked)
    }

    func test_bootstrap_repositoryThrows_propagatesError() async {
        struct TestError: Error {}
        repository.stubbedResult = .failure(TestError())

        do {
            try await sut.bootstrap()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is TestError)
        }
    }

    // MARK: - markSeen

    func test_markSeen_updatesEntryAndPersists() async throws {
        repository.stubbedResult = .success([StoryTestFixtures.makeStoryContent(id: "a")])
        try await sut.bootstrap()

        await sut.markSeen(storyID: "a")

        let entry = try XCTUnwrap(sut.visibleFeedEntries.first)
        XCTAssertTrue(entry.item.isSeen)
        XCTAssertEqual(stateStore.saveCallCount, 1)
    }

    func test_markSeen_alreadySeen_doesNotPersistAgain() async throws {
        repository.stubbedResult = .success([StoryTestFixtures.makeStoryContent(id: "a")])
        stateStore.stubbedStates = [
            "a": StoryTestFixtures.makeStoryUserState(storyID: "a", isSeen: true)
        ]
        try await sut.bootstrap()

        await sut.markSeen(storyID: "a")

        XCTAssertEqual(stateStore.saveCallCount, 0, "Should not persist when already seen")
    }

    // MARK: - toggleLike

    func test_toggleLike_togglesStateAndPersists() async throws {
        repository.stubbedResult = .success([StoryTestFixtures.makeStoryContent(id: "a")])
        try await sut.bootstrap()

        await sut.toggleLike(storyID: "a")

        let entry = try XCTUnwrap(sut.visibleFeedEntries.first)
        XCTAssertTrue(entry.item.isLiked)
        XCTAssertEqual(stateStore.saveCallCount, 1)
    }

    func test_toggleLike_calledTwice_revertsState() async throws {
        repository.stubbedResult = .success([StoryTestFixtures.makeStoryContent(id: "a")])
        try await sut.bootstrap()

        await sut.toggleLike(storyID: "a")
        await sut.toggleLike(storyID: "a")

        let entry = try XCTUnwrap(sut.visibleFeedEntries.first)
        XCTAssertFalse(entry.item.isLiked)
    }

    // MARK: - Pagination

    func test_pagination_wrapsAroundBaseStories() async throws {
        let stories = [
            StoryTestFixtures.makeStoryContent(id: "a"),
            StoryTestFixtures.makeStoryContent(id: "b")
        ]
        repository.stubbedResult = .success(stories)
        // pageSize of 2 with 2 base stories → page 0 = [a, b], page 1 = [a, b] again
        sut = StoriesFeedViewModel(repository: repository, stateStore: stateStore, pageSize: 2)
        try await sut.bootstrap()

        let firstPageIDs = sut.visibleFeedEntries.map(\.storyID)

        // Trigger second page by simulating near-end appearance
        let lastEntryID = try XCTUnwrap(sut.visibleFeedEntries.last?.id)
        sut.loadNextPageIfNeeded(currentEntryID: lastEntryID)

        let allStoryIDs = sut.visibleFeedEntries.map(\.storyID)
        XCTAssertEqual(firstPageIDs, ["a", "b"])
        // Second page repeats the same story IDs
        XCTAssertEqual(allStoryIDs, ["a", "b", "a", "b"])
    }
}
