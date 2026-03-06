import XCTest
@testable import StoriesApp

@MainActor
final class StoryViewerViewModelTests: XCTestCase {

    // MARK: - Helpers

    /// Bootstraps a StoriesFeedViewModel with the given stories and returns it plus the
    /// feed entry IDs in order so individual tests can reference specific positions.
    private func makeFeedViewModel(
        stories: [StoriesFeedViewModel.StoryContent]
    ) async throws -> (feed: StoriesFeedViewModel, entryIDs: [String]) {
        let repo = MockStoryRepository()
        repo.stubbedResult = .success(stories)
        let feed = StoriesFeedViewModel(repository: repo, stateStore: MockStoryStateRepository())
        try await feed.bootstrap()
        let ids = feed.visibleFeedEntries.map(\.id)
        return (feed, ids)
    }

    private func makeViewer(
        feed: StoriesFeedViewModel,
        startingAt entryID: String
    ) -> StoryViewerViewModel {
        StoryViewerViewModel(
            feedViewModel: feed,
            imagePrefetcher: MockImagePrefetcher(),
            startingFeedEntryID: entryID
        )
    }

    // MARK: - init

    func test_init_positionsAtStartingFeedEntry() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 2),
            StoryTestFixtures.makeStoryContent(id: "b", slideCount: 1)
        ])
        // ids = [a-slide-0, a-slide-1, b-slide-0]
        // Start at the second entry of story A
        let sut = makeViewer(feed: feed, startingAt: ids[1])

        XCTAssertEqual(sut.model.currentEntry?.id, ids[1])
    }

    // MARK: - goToNextOrDismiss

    func test_goToNextOrDismiss_advancesSlideWithinStory() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 2),
            StoryTestFixtures.makeStoryContent(id: "b", slideCount: 1)
        ])
        // Start at a-slide-0; viewer sees all 3 entries
        let sut = makeViewer(feed: feed, startingAt: ids[0])

        let shouldDismiss = await sut.goToNextOrDismiss()

        XCTAssertFalse(shouldDismiss)
        // Still on story A, now at its second slide
        XCTAssertEqual(sut.model.currentEntry?.storyID, "a")
        XCTAssertEqual(sut.model.currentSlideIndex, 1)
    }

    func test_goToNextOrDismiss_atLastSlide_advancesToNextStory() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 2),
            StoryTestFixtures.makeStoryContent(id: "b", slideCount: 1)
        ])
        let sut = makeViewer(feed: feed, startingAt: ids[0])

        // Advance past a-slide-0 → a-slide-1
        _ = await sut.goToNextOrDismiss()
        // Advance past a-slide-1 → b-slide-0 (next story)
        let shouldDismiss = await sut.goToNextOrDismiss()

        XCTAssertFalse(shouldDismiss)
        XCTAssertEqual(sut.model.currentEntry?.storyID, "b")
        XCTAssertEqual(sut.model.currentSlideIndex, 0)
    }

    func test_goToNextOrDismiss_atLastStoryLastSlide_returnsTrue() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 1)
        ])
        // Only one entry; start there
        let sut = makeViewer(feed: feed, startingAt: ids[0])

        let shouldDismiss = await sut.goToNextOrDismiss()

        XCTAssertTrue(shouldDismiss)
    }

    // MARK: - goToPrevious

    func test_goToPrevious_decreasesSlideIndex() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 3)
        ])
        let sut = makeViewer(feed: feed, startingAt: ids[0])
        _ = await sut.goToNextOrDismiss() // advance to slide 1

        await sut.goToPrevious()

        XCTAssertEqual(sut.model.currentSlideIndex, 0)
    }

    func test_goToPrevious_atFirstSlideOfStory_jumpsToLastSlideOfPreviousStory() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 2),
            StoryTestFixtures.makeStoryContent(id: "b", slideCount: 1)
        ])
        let sut = makeViewer(feed: feed, startingAt: ids[0])
        // Advance twice to land on b-slide-0 (first slide of second story)
        _ = await sut.goToNextOrDismiss()
        _ = await sut.goToNextOrDismiss()

        await sut.goToPrevious()

        // Should jump back to last slide of story A
        XCTAssertEqual(sut.model.currentEntry?.storyID, "a")
        XCTAssertEqual(sut.model.currentSlideIndex, 1)
    }

    func test_goToPrevious_atVeryFirst_isNoOp() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a", slideCount: 2)
        ])
        let sut = makeViewer(feed: feed, startingAt: ids[0])

        await sut.goToPrevious()

        XCTAssertEqual(sut.model.currentStoryGroupIndex, 0)
        XCTAssertEqual(sut.model.currentSlideIndex, 0)
    }

    // MARK: - toggleLikeCurrentStory

    func test_toggleLikeCurrentStory_flipsLikedState() async throws {
        let (feed, ids) = try await makeFeedViewModel(stories: [
            StoryTestFixtures.makeStoryContent(id: "a")
        ])
        let sut = makeViewer(feed: feed, startingAt: ids[0])

        XCTAssertFalse(sut.model.currentEntry?.item.isLiked == true)

        await sut.toggleLikeCurrentStory()

        XCTAssertTrue(sut.model.currentEntry?.item.isLiked == true)
    }
}
