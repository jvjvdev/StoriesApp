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
                    totalCount: viewModel.model.currentStoryGroup.count,
                    currentIndex: viewModel.model.currentSlideIndex,
                    progressInCurrentSegment: viewModel.model.autoAdvanceProgress
                )
                .padding(.horizontal, 12)
                .padding(.top, 14)

                HStack {
                    if let content = viewModel.model.currentEntry?.item.content {
                        HStack(spacing: 8) {
                            RemoteImageView(url: content.avatarURL)
                                .frame(width: 34, height: 34)
                                .clipShape(Circle())
                                .overlay(Circle().strokeBorder(.white.opacity(0.4), lineWidth: 1))

                            Text(content.userName)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                                .lineLimit(1)
                        }
                        .accessibilityIdentifier("stories.viewer.author")
                    }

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
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)

                Spacer()
            }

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
        .onDisappear {
            viewModel.onDisappear()
        }
        .onChange(of: viewModel.model.shouldDismiss) { shouldDismiss in
            if shouldDismiss {
                viewModel.clearShouldDismiss()
                onDismiss()
            }
        }
        .accessibilityIdentifier("stories.viewer")
    }

    /// Sliding window of at most 3 views (previous, current, next) so the next image
    /// is already in the hierarchy and can load before the user taps.
    private var storyPager: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let entries = viewModel.model.entries
            let current = viewModel.model.flatIndex
            let start = max(0, current - 1)
            let end = min(entries.count - 1, current + 1)

            HStack(spacing: 0) {
                ForEach(Array(start...end), id: \.self) { index in
                    RemoteImageView(url: entries[index].item.mediaURL)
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
