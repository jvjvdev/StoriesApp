import Foundation

protocol StoryContentDataSource {
    func loadStories() throws -> [StoryDTO]
}

struct LocalJSONStoryContentDataSource: StoryContentDataSource {
    let bundle: Bundle
    let fileName: String

    init(bundle: Bundle = .main, fileName: String = "stories") {
        self.bundle = bundle
        self.fileName = fileName
    }

    func loadStories() throws -> [StoryDTO] {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw StoryDataError.fileNotFound(fileName: fileName)
        }

        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([StoryDTO].self, from: data)
    }
}

enum StoryDataError: Error, LocalizedError, Equatable {
    case fileNotFound(fileName: String)
    case emptyDataset

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let fileName):
            return "Could not find \(fileName).json."
        case .emptyDataset:
            return "No stories were found."
        }
    }
}
