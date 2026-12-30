//
//  Created by Roman Chornyi
//  Copyright © 2026 Dash Core Group. All rights reserved.
//
//  Licensed under the MIT License (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//  https://opensource.org/licenses/MIT
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

import Foundation
import Synchronization

// MARK: - DashCurrencySymbol (internal)

enum DashCurrencySymbol {
    /// Locale-based currency symbol (deterministic; no app state).
    static func symbol(for currencyCode: String) -> String {
        let locale = Locale.current as NSLocale
        if let s = locale.displayName(forKey: .currencySymbol, value: currencyCode), !s.isEmpty {
            return s
        }
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = currencyCode
        return f.currencySymbol
    }

    /// What `locale`'s currency format writes before and after an amount in `currencyCode`: the symbol and its
    /// spacing on the side the format puts it ("$" before for USD in en_US, " Br" after for BYN in be_BY, with the
    /// format's no-break space). The same text a currency `NumberFormatter` for `locale` writes around the number.
    static func affixes(for currencyCode: String, locale: Locale) -> (prefix: String, suffix: String) {
        // Amount rows read this on every keystroke (figure and accessibility text), and the answer depends only on
        // the code and the locale, so it is computed once per pair. The key holds the locale's identifier, not the
        // `Locale`: an autoupdating locale compares equal to itself after the user changes the region in Settings,
        // while its identifier changes with it.
        let key = AffixesKey(currencyCode: currencyCode, localeIdentifier: locale.identifier)
        if let cached = affixesCache.withLock({ $0[key] }) {
            return cached
        }
        let computed = computeAffixes(for: currencyCode, locale: locale)
        affixesCache.withLock { $0[key] = computed }
        return computed
    }

    private struct AffixesKey: Hashable {
        let currencyCode: String
        let localeIdentifier: String
    }

    private static let affixesCache = Mutex<[AffixesKey: (prefix: String, suffix: String)]>([:])

    private static func computeAffixes(for currencyCode: String, locale: Locale) -> (prefix: String, suffix: String) {
        let currency = NumberFormatter()
        currency.numberStyle = .currency
        currency.locale = locale
        currency.currencyCode = currencyCode
        currency.minimumFractionDigits = 0
        currency.maximumFractionDigits = 0
        currency.usesGroupingSeparator = false
        let plain = NumberFormatter()
        plain.numberStyle = .none
        plain.locale = locale
        plain.usesGroupingSeparator = false
        // The probe number in the locale's own digits is the only part of the formatted text that is not an affix.
        // Nine distinct digits: no currency symbol contains them, so the split cannot fall inside the symbol.
        let probe: NSNumber = 987_654_321
        guard let formatted = currency.string(from: probe), let digits = plain.string(from: probe),
              let number = formatted.range(of: digits) else {
            return (currency.positivePrefix ?? "", currency.positiveSuffix ?? "")
        }
        return (String(formatted[..<number.lowerBound]), String(formatted[number.upperBound...]))
    }
}

// MARK: - AmountSymbol (internal)

/// The symbol an amount row draws with its figure.
enum AmountSymbol: Hashable {
    /// Text drawn before the figure, 4 pt apart: a coin's code, or a symbol a host passes to `SwapAmountView`.
    case leading(String)
    /// A fiat currency, drawn where the environment locale's currency format puts its symbol
    /// (`DashCurrencySymbol.affixes`).
    case currency(code: String)
}

// MARK: - CurrencyOption

public enum CurrencyOption: Hashable {
    case fiat(String)
    case dash
    case coin(String)

    public var isFiat: Bool {
        if case .fiat = self { return true }
        return false
    }

    public var isCoinInput: Bool {
        if case .coin = self { return true }
        return false
    }

    public var displayName: String {
        switch self {
        case .fiat(let code): return code
        case .dash: return "DASH"
        case .coin(let code): return code
        }
    }

    public var symbol: String? {
        switch self {
        case .fiat(let code):
            return DashCurrencySymbol.symbol(for: code)
        case .dash: return nil
        case .coin(let code): return code
        }
    }

    /// How an amount row draws this option's symbol: a fiat one where the locale's currency format puts it, a coin's
    /// code before the figure, none for Dash (its logo).
    var amountSymbol: AmountSymbol? {
        switch self {
        case .fiat(let code): return .currency(code: code)
        case .dash: return nil
        case .coin(let code): return .leading(code)
        }
    }
}
