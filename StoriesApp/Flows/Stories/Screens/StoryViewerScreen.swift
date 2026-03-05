import SwiftUI

struct StoryViewerScreen: View {
    @StateObject private var viewModel: StoryViewerViewModel
    let onDismiss: () -> Void

    init(viewModel: StoryViewerViewModel, onDismiss: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onDismiss = onDismiss
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if viewModel.model.entries.isEmpty {
                Color.black.ignoresSafeArea()
            } else {
                storyPager
            }

            VStack(spacing: 0) {
                StoryProgressView(
                    totalCount: viewModel.model.entries.count,
                    currentIndex: viewModel.model.currentIndex
                )
                .padding(.horizontal, 12)
                .padding(.top, 14)

                HStack {
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .padding(10)
                            .background(.black.opacity(0.4), in: Circle())
                    }
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("stories.viewer.close")

                    Spacer()

                    Button {
                        viewModel.toggleLikeCurrentStory()
                    } label: {
                        Image(systemName: viewModel.model.currentEntry?.item.isLiked == true ? "heart.fill" : "heart")
                            .font(.title3)
                            .padding(10)
                            .background(.black.opacity(0.4), in: Circle())
                    }
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("stories.viewer.like")
                    .accessibilityLabel(viewModel.model.currentEntry?.item.isLiked == true ? "Liked" : "Like")
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)

                Spacer()
            }

            // Tap overlay for previous/next: only below the header so close/like buttons remain tappable
            VStack(spacing: 0) {
                Color.clear.frame(height: 88)
                    .allowsHitTesting(false)
                HStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.goToPrevious()
                        }

                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            let shouldDismiss = viewModel.goToNextOrDismiss()
                            if shouldDismiss {
                                onDismiss()
                            }
                        }
                }
                Spacer(minLength: 0)
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
        .accessibilityIdentifier("stories.viewer")
    }

    /// Sliding window of at most 3 views (previous, current, next) so the next story's image
    /// is already in the hierarchy and can load before the user taps.
    private var storyPager: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let entries = viewModel.model.entries
            let current = viewModel.model.currentIndex
            let start = max(0, current - 1)
            let end = min(entries.count - 1, current + 1)

            HStack(spacing: 0) {
                ForEach(Array(start...end), id: \.self) { index in
                    RemoteImageView(url: entries[index].item.content.mediaURL)
                        .aspectRatio(contentMode: .fit)
                        .ignoresSafeArea()
                        .frame(width: width, height: height)
                }
            }
            .frame(width: width * CGFloat(end - start + 1), height: height)
            .offset(x: -CGFloat(current - start) * width)
        }
        .clipped()
    }
}
