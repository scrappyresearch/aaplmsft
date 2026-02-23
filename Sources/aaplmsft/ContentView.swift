import SwiftUI

@MainActor
final class StockViewModel: ObservableObject {
    @Published var stocks: [Stock] = []
    @Published var errors: [String] = []
    @Published var isLoading = false
    @Published var lastUpdated: Date?

    private let symbols = ["AAPL", "MSFT"]
    private var refreshTask: Task<Void, Never>?

    func load() {
        refreshTask?.cancel()
        refreshTask = Task {
            isLoading = true
            defer { isLoading = false }

            let results = await StockService.shared.fetchAll(symbols)

            var fetched: [Stock] = []
            var errs: [String] = []
            for result in results {
                switch result {
                case .success(let stock): fetched.append(stock)
                case .failure(let error): errs.append(error.localizedDescription)
                }
            }

            guard !Task.isCancelled else { return }
            stocks = fetched
            errors = errs
            lastUpdated = Date()
        }
    }

    func startAutoRefresh() {
        Task {
            while !Task.isCancelled {
                load()
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }
}

struct ContentView: View {
    @StateObject private var vm = StockViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Stock Tracker")
                    .font(.headline)
                Spacer()
                if vm.isLoading {
                    ProgressView().scaleEffect(0.7)
                }
                Button {
                    vm.load()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.plain)
                .disabled(vm.isLoading)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)

            Divider()

            // Stock rows
            if vm.stocks.isEmpty && !vm.isLoading {
                Spacer()
                if vm.errors.isEmpty {
                    Text("No data")
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 4) {
                        ForEach(vm.errors, id: \.self) { err in
                            Text(err).foregroundStyle(.red).font(.caption)
                        }
                    }
                    .padding()
                }
                Spacer()
            } else {
                ForEach(vm.stocks) { stock in
                    StockRow(stock: stock)
                    if stock.id != vm.stocks.last?.id {
                        Divider().padding(.leading)
                    }
                }
            }

            Divider()

            // Footer
            HStack {
                if let updated = vm.lastUpdated {
                    Text("Updated \(updated, style: .time)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
        }
        .frame(width: 320)
        .onAppear {
            vm.load()
            vm.startAutoRefresh()
        }
    }
}

struct StockRow: View {
    let stock: Stock

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(stock.symbol)
                    .font(.system(.body, design: .monospaced).bold())
                Text(stock.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(stock.price, format: .currency(code: stock.currency))
                    .font(.system(.body, design: .monospaced))
                HStack(spacing: 4) {
                    Image(systemName: stock.isPositive ? "arrow.up" : "arrow.down")
                        .imageScale(.small)
                    Text(stock.changePercent / 100, format: .percent.precision(.fractionLength(2)))
                }
                .font(.caption.bold())
                .foregroundStyle(stock.isPositive ? .green : .red)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
}
