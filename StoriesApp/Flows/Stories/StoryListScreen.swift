import SwiftUI

struct StoryListScreen: View {
    @StateObject private var viewModel: StoryListViewModel
    @State private var viewerSelection: ViewerSelection?

    init(viewModel: StoryListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let errorMessage = viewModel.model.errorMessage {
                VStack(alignment: .leading, spacing: 8) {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                    Button("Retry") {
                        Task { await viewModel.retry() }
                    }
                }
                .padding(.horizontal)
            } else if viewModel.model.isLoading {
                ProgressView("Loading stories...")
                    .padding(.horizontal)
            } else if viewModel.model.isEmpty {
                Text("No stories available.")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            } else {
                storiesRail
            }

            Spacer()
        }
        .padding(.top, 16)
        .task {
            await viewModel.loadIfNeeded()
        }
        .fullScreenCover(item: $viewerSelection) { selection in
            StoryViewerScreen(
                viewModel: StoryViewerViewModel(
                    feedViewModel: viewModel.feedViewModel,
                    imagePrefetcher: viewModel.imagePrefetcher,
                    startingFeedEntryID: selection.id
                ),
                onDismiss: {
                    viewerSelection = nil
                }
            )
        }
    }

    private var storiesRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 14) {
                ForEach(viewModel.model.bubbleEntries) { entry in
                    StoryBubbleView(
                        entry: entry,
                        onTap: {
                            viewerSelection = ViewerSelection(id: entry.id)
                        },
                        onAppear: {
                            viewModel.didAppearEntry(entry.id)
                        }
                    )
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityIdentifier("stories.list.rail")
    }
}

private struct ViewerSelection: Identifiable {
    let id: String
}
