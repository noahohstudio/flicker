import Foundation
import FlickerDevelop

/// The three stocks as tuned on this phone. Starts from the engine's stocks; every slider move is kept.
@MainActor
final class Tuning: ObservableObject {
    @Published private(set) var stocks: [String: Stock] = [:]
    @Published var currentID: String { didSet { UserDefaults.standard.set(currentID, forKey: "currentStock") } }
    private let key = "tunedStocks.v1"

    nonisolated static let ids = Stock.all.map(\.id)

    init() {
        currentID = UserDefaults.standard.string(forKey: "currentStock") ?? "day"
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([String: Stock].self, from: data) {
            // The name always comes from the engine, so a stock tuned before a rename (Day, now Blush; Digi, now Color) shows
            // the new name and doesn't count as tuned for the name alone.
            stocks = saved.mapValues { var s = $0; s.name = Self.original(s.id).name; return s }
        }
    }

    nonisolated static func original(_ id: String) -> Stock { Stock.all.first { $0.id == id } ?? .day }

    func stock(_ id: String) -> Stock { stocks[id] ?? Self.original(id) }

    func set(_ stock: Stock) {
        stocks[stock.id] = stock
        save()
    }

    func reset(_ id: String) {
        stocks[id] = nil
        save()
    }

    func isTuned(_ id: String) -> Bool { stocks[id].map { Self.json($0) != Self.json(Self.original(id)) } ?? false }

    /// The stock as JSON, to paste back to Claude so the tuning goes into the engine.
    nonisolated static func json(_ stock: Stock, pretty: Bool = false) -> String {
        let e = JSONEncoder()
        e.outputFormatting = pretty ? [.prettyPrinted, .sortedKeys] : [.sortedKeys]
        return (try? e.encode(stock)).map { String(decoding: $0, as: UTF8.self) } ?? ""
    }

    private func save() {
        if let data = try? JSONEncoder().encode(stocks) { UserDefaults.standard.set(data, forKey: key) }
    }
}
