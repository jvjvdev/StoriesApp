import Foundation

protocol StoryStateStore {
    func loadStates() -> [String: StoryUserState]
    func save(_ states: [String: StoryUserState])
}

final class UserDefaultsStoryStateStore: StoryStateStore {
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

    func loadStates() -> [String: StoryUserState] {
        guard let data = defaults.data(forKey: storageKey) else {
            return [:]
        }

        do {
            return try decoder.decode([String: StoryUserState].self, from: data)
        } catch {
            return [:]
        }
    }

    func save(_ states: [String: StoryUserState]) {
        guard let data = try? encoder.encode(states) else {
            return
        }
        defaults.set(data, forKey: storageKey)
    }
}
