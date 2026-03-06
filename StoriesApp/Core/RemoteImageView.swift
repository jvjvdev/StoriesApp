import SwiftUI

struct RemoteImageView: View {
    let url: URL
    let contentMode: ContentMode

    init(url: URL, contentMode: ContentMode = .fill) {
        self.url = url
        self.contentMode = contentMode
    }

    var body: some View {
        if let cached = ImageCache.shared[url] {
            Image(uiImage: cached)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        } else {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .onAppear { cacheImage(for: url) }
                case .failure:
                    placeholder
                case .empty:
                    placeholder
                @unknown default:
                    placeholder
                }
            }
        }
    }

    private var placeholder: some View {
        Color.black
    }

    private func cacheImage(for url: URL) {
        let request = URLRequest(url: url)
        if let data = URLSession.shared.configuration.urlCache?.cachedResponse(for: request)?.data,
           let uiImage = UIImage(data: data) {
            ImageCache.shared[url] = uiImage
        }
    }
}

final class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSURL, UIImage>()

    subscript(url: URL) -> UIImage? {
        get { cache.object(forKey: url as NSURL) }
        set {
            if let image = newValue {
                cache.setObject(image, forKey: url as NSURL)
            } else {
                cache.removeObject(forKey: url as NSURL)
            }
        }
    }
}
