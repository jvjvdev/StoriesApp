import Foundation

extension StoryViewerViewModel {
    struct Model {
        var entries: [StoriesContainer.StoryFeedEntry] = []
        var currentStoryGroupIndex: Int = 0
        var currentSlideIndex: Int = 0
        var startingFeedEntryID: String = ""

        /// Entries grouped by consecutive storyID.
        var storyGroups: [[StoriesContainer.StoryFeedEntry]] {
            guard !entries.isEmpty else { return [] }
            var groups: [[StoriesContainer.StoryFeedEntry]] = []
            var current: [StoriesContainer.StoryFeedEntry] = [entries[0]]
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

        var currentStoryGroup: [StoriesContainer.StoryFeedEntry] {
            let groups = storyGroups
            guard groups.indices.contains(currentStoryGroupIndex) else { return [] }
            return groups[currentStoryGroupIndex]
        }

        var currentEntry: StoriesContainer.StoryFeedEntry? {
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
