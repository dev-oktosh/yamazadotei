import Foundation

final class MountainStore {
    static let shared = MountainStore()

    private(set) var mountains: [Mountain] = []

    private init() { load() }

    private func load() {
        guard
            let url = Bundle.main.url(forResource: "mountains", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let list = try? JSONDecoder().decode(MountainList.self, from: data)
        else { return }
        mountains = list.mountains
    }
}
