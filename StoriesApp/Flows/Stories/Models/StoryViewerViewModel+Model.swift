import Foundation

extension StoryViewerViewModel {
    struct Model {
        var entries: [StoriesFeedViewModel.StoryFeedEntry] = []
        var currentStoryGroupIndex: Int = 0
        var currentSlideIndex: Int = 0
        var startingFeedEntryID: String = ""
        var shouldDismiss: Bool = false
        var autoAdvanceProgress: Double = 0

        /// Entries grouped by consecutive storyID.
        var storyGroups: [[StoriesFeedViewModel.StoryFeedEntry]] {
            guard !entries.isEmpty else { return [] }
            var groups: [[StoriesFeedViewModel.StoryFeedEntry]] = []
            var current: [StoriesFeedViewModel.StoryFeedEntry] = [entries[0]]
            for entry in entries.dropFirst() {
                if entry.storyID == current[0].storyID {
                    current.append(entry)
                } else {
                    groups.append(current)
                    current = [entry]
                }
            }
            groups.append(current)
            return groups
        }

        var currentStoryGroup: [StoriesFeedViewModel.StoryFeedEntry] {
            let groups = storyGroups
            guard groups.indices.contains(currentStoryGroupIndex) else { return [] }
            return groups[currentStoryGroupIndex]
        }

        var currentEntry: StoriesFeedViewModel.StoryFeedEntry? {
            let group = currentStoryGroup
            guard group.indices.contains(currentSlideIndex) else { return nil }
            return group[currentSlideIndex]
        }

        /// Flat index into `entries` for the current slide (used by the pager).
        var flatIndex: Int {
            let groups = storyGroups
            var index = 0
            for g in 0..<min(currentStoryGroupIndex, groups.count) {
                index += groups[g].count
            }
            return index + currentSlideIndex
        }
    }
}
