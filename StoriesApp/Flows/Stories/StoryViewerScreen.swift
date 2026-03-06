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

            topOverlay
            tapNavigationOverlay
        }
        .onAppear {
            Task { await viewModel.onAppear() }
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .onChange(of: viewModel.model.shouldDismiss) {
            if viewModel.model.shouldDismiss {
                viewModel.clearShouldDismiss()
                onDismiss()
            }
        }
        .accessibilityIdentifier("stories.viewer")
    }

    private var topOverlay: some View {
        VStack(spacing: 0) {
            progressBar
            headerBar
            Spacer()
        }
    }

    private var progressBar: some View {
        StoryProgressView(
            totalCount: viewModel.model.currentStoryGroup.count,
            currentIndex: viewModel.model.currentSlideIndex,
            progressInCurrentSegment: viewModel.model.autoAdvanceProgress
        )
        .padding(.horizontal, 12)
        .padding(.top, 14)
    }

    private var headerBar: some View {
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
                Task { await viewModel.toggleLikeCurrentStory() }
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
    }

    private var tapNavigationOverlay: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 88)
                .allowsHitTesting(false)
            HStack(spacing: 0) {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        Task { await viewModel.goToPrevious() }
                    }

                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        Task {
                            let shouldDismiss = await viewModel.goToNextOrDismiss()
                            if shouldDismiss { onDismiss() }
                        }
                    }
            }
            Spacer(minLength: 0)
        }
    }

    /// Sliding window of at most 3 views (previous, current, next) so the next image
    /// is already in the hierarchy and can load before the user taps.
    private var storyPager: some View {
        GeometryReader { geo in
            let indices = viewModel.model.pagerWindowIndices
            let offset = viewModel.model.pagerWindowOffset

            HStack(spacing: 0) {
                ForEach(indices, id: \.self) { index in
                    RemoteImageView(url: viewModel.model.entries[index].item.mediaURL)
                        .aspectRatio(contentMode: .fit)
                        .ignoresSafeArea()
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .frame(width: geo.size.width * CGFloat(indices.count), height: geo.size.height)
            .offset(x: -CGFloat(offset) * geo.size.width)
        }
        .clipped()
    }
}
