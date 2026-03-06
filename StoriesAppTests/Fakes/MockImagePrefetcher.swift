import Foundation
@testable import StoriesApp

final class MockImagePrefetcher: ImagePrefetching {
    func prefetch(urls: [URL]) {}
    func cancel(urls: [URL]) {}
}
