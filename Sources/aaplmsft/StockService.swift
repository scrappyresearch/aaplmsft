import Foundation

enum StockError: LocalizedError {
    case badURL
    case noData(String)
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .badURL: return "Invalid URL"
        case .noData(let msg): return msg
        case .network(let err): return err.localizedDescription
        }
    }
}

actor StockService {
    static let shared = StockService()
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.httpAdditionalHeaders = ["User-Agent": "Mozilla/5.0"]
        session = URLSession(configuration: config)
    }

    func fetch(_ symbol: String) async throws -> Stock {
        guard let url = URL(string: "https://query1.finance.yahoo.com/v8/finance/chart/\(symbol)?interval=1d&range=1d") else {
            throw StockError.badURL
        }

        let (data, _): (Data, URLResponse)
        do {
            (data, _) = try await session.data(from: url)
        } catch {
            throw StockError.network(error)
        }

        let response = try JSONDecoder().decode(YFResponse.self, from: data)

        if let err = response.chart.error {
            throw StockError.noData(err.description)
        }

        guard let result = response.chart.result?.first else {
            throw StockError.noData("No data returned for \(symbol)")
        }

        let meta = result.meta
        return Stock(
            symbol: meta.symbol,
            name: meta.longName ?? meta.shortName ?? meta.symbol,
            price: meta.regularMarketPrice,
            previousClose: meta.chartPreviousClose,
            currency: meta.currency
        )
    }

    func fetchAll(_ symbols: [String]) async -> [Result<Stock, Error>] {
        await withTaskGroup(of: (Int, Result<Stock, Error>).self) { group in
            for (index, symbol) in symbols.enumerated() {
                group.addTask {
                    do {
                        return (index, .success(try await self.fetch(symbol)))
                    } catch {
                        return (index, .failure(error))
                    }
                }
            }
            var results = Array(repeating: Result<Stock, Error>.failure(StockError.noData("")), count: symbols.count)
            for await (index, result) in group {
                results[index] = result
            }
            return results
        }
    }
}
