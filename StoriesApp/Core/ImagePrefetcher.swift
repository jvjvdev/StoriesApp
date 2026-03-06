import Foundation

protocol ImagePrefetching: AnyObject {
    func prefetch(urls: [URL])
    func cancel(urls: [URL])
}

final class URLSessionImagePrefetcher: ImagePrefetching {
    static let shared = URLSessionImagePrefetcher()

    private let session: URLSession
    private let lock = NSLock()
    private var inFlightTasks: [URL: URLSessionDataTask] = [:]
    private var warmedURLs: Set<URL> = []

    init() {
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        // Use shared cache so viewer's AsyncImage (URLSession.shared) sees prefetched images.
        configuration.urlCache = URLCache.shared
        configuration.timeoutIntervalForRequest = 20
        session = URLSession(configuration: configuration)
    }

    func prefetch(urls: [URL]) {
        for url in Set(urls) {
            startTaskIfNeeded(for: url)
        }
    }

    func cancel(urls: [URL]) {
        for url in Set(urls) {
            cancelTask(for: url)
        }
    }

    private func startTaskIfNeeded(for url: URL) {
        lock.lock()
        if warmedURLs.contains(url) || inFlightTasks[url] != nil {
            lock.unlock()
            return
        }
        lock.unlock()

        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad

        let task = session.dataTask(with: request) { [weak self] _, response, error in
            guard let self else { return }

            self.lock.lock()
            defer { self.lock.unlock() }

            self.inFlightTasks[url] = nil

            if error == nil, let httpResponse = response as? HTTPURLResponse, 200..<400 ~= httpResponse.statusCode {
                self.warmedURLs.insert(url)
            }
        }

        task.priority = URLSessionTask.lowPriority

        lock.lock()
        inFlightTasks[url] = task
        lock.unlock()

        task.resume()
    }

    private func cancelTask(for url: URL) {
        lock.lock()
        let task = inFlightTasks.removeValue(forKey: url)
        lock.unlock()
        task?.cancel()
    }
}
