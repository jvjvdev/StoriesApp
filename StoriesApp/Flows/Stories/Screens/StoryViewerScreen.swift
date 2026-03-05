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

            if let entry = viewModel.model.currentEntry {
                RemoteImageView(url: entry.item.content.mediaURL)
                    .aspectRatio(contentMode: .fit)
                    .ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()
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
        }
        .onAppear {
            viewModel.onAppear()
        }
        .accessibilityIdentifier("stories.viewer")
    }
}
