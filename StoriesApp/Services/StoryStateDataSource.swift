import Foundation

protocol StoryStateDataSource {
    func loadStates() async -> [String: StoriesFeedViewModel.StoryUserState]
    func save(_ states: [String: StoriesFeedViewModel.StoryUserState]) async
}

final class UserDefaultsStoryStateDataSource: StoryStateDataSource {
    private let defaults: UserDefaults
    private let storageKey: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults, storageKey: String = "stories.userState.v1") {
        self.defaults = defaults
        self.storageKey = storageKey
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadStates() async -> [String: StoriesFeedViewModel.StoryUserState] {
        await Task.detached(priority: .utility) { [defaults, storageKey, decoder] in
            guard let data = defaults.data(forKey: storageKey) else {
                return [:] as [String: StoriesFeedViewModel.StoryUserState]
            }
            do {
                return try decoder.decode([String: StoriesFeedViewModel.StoryUserState].self, from: data)
            } catch {
                return [:]
            }
        }.value
    }

    func save(_ states: [String: StoriesFeedViewModel.StoryUserState]) async {
        await Task.detached(priority: .utility) { [defaults, storageKey, encoder] in
            guard let data = try? encoder.encode(states) else { return }
            defaults.set(data, forKey: storageKey)
        }.value
    }
}
