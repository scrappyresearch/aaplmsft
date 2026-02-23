import Foundation

struct Stock: Identifiable {
    let id = UUID()
    let symbol: String
    let name: String
    let price: Double
    let previousClose: Double
    let currency: String

    var change: Double { price - previousClose }
    var changePercent: Double { (change / previousClose) * 100 }
    var isPositive: Bool { change >= 0 }
}

// MARK: - Yahoo Finance response shapes

struct YFResponse: Decodable {
    let chart: YFChart
}

struct YFChart: Decodable {
    let result: [YFResult]?
    let error: YFError?
}

struct YFResult: Decodable {
    let meta: YFMeta
}

struct YFMeta: Decodable {
    let symbol: String
    let longName: String?
    let shortName: String?
    let currency: String
    let regularMarketPrice: Double
    let chartPreviousClose: Double
}

struct YFError: Decodable {
    let description: String
}
