//
//  AppSettings.swift
//  Split
//

import SwiftUI
import Combine

final class AppSettings: ObservableObject {
    @Published var currencyCode: String
    @Published var persistData: Bool

    private var cancellables = Set<AnyCancellable>()

    static let supportedCurrencies = ["USD", "ILS", "EUR", "GBP", "CAD", "AUD"]

    init() {
        self.currencyCode = UserDefaults.standard.string(forKey: "currencyCode") ?? "USD"
        self.persistData = UserDefaults.standard.object(forKey: "persistData") as? Bool ?? true

        $currencyCode.dropFirst().sink { UserDefaults.standard.set($0, forKey: "currencyCode") }.store(in: &cancellables)
        $persistData.dropFirst().sink { UserDefaults.standard.set($0, forKey: "persistData") }.store(in: &cancellables)
    }
}
