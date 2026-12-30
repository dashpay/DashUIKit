//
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

import XCTest
@testable import DashUIKit

/// A fiat symbol sits where the locale's currency format puts it, with its spacing: every amount row draws the
/// figure `AmountFigure.figure` composes.
final class CurrencySymbolPlacementTests: XCTestCase {

    private func figure(_ text: String, _ code: String, _ locale: String) -> String {
        AmountFigure.figure(text, symbol: CurrencyOption.fiat(code).amountSymbol, locale: Locale(identifier: locale))
    }

    /// The text a currency `NumberFormatter` for the locale writes, which the host's own fiat amounts use.
    private func formatted(_ value: Decimal, _ code: String, _ locale: String) -> String? {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: locale)
        formatter.currencyCode = code
        return formatter.string(from: value as NSDecimalNumber)
    }

    func testTheSymbolGoesBeforeTheFigureWhereTheLocaleWritesItBefore() {
        XCTAssertEqual(figure("1.08", "USD", "en_US"), "$1.08")
        XCTAssertEqual(figure("1.08", "EUR", "en_US"), "€1.08")
    }

    func testTheSymbolGoesAfterTheFigureWithTheLocalesSpaceWhereTheLocaleWritesItAfter() {
        XCTAssertEqual(figure("1,08", "BYN", "be_BY"), "1,08\u{00A0}Br")
        XCTAssertEqual(figure("1,08", "EUR", "de_DE"), "1,08\u{00A0}€")
    }

    /// A code-like symbol keeps the space the format puts between it and the figure.
    func testALetterSymbolKeepsTheFormatsSpace() {
        XCTAssertEqual(figure("1.08", "BYN", "en_US"), "BYN\u{00A0}1.08")
        XCTAssertEqual(figure("1.08", "CHF", "de_CH"), "CHF\u{00A0}1.08")
    }

    /// A right-to-left format keeps its direction mark before the figure and its symbol after, with its space.
    func testARightToLeftFormatKeepsItsMarks() {
        let affixes = DashCurrencySymbol.affixes(for: "SAR", locale: Locale(identifier: "ar_SA"))
        XCTAssertEqual(affixes.prefix, "\u{200F}")
        XCTAssertTrue(affixes.suffix.hasPrefix("\u{00A0}"), affixes.suffix)
        XCTAssertFalse(affixes.suffix.dropFirst().isEmpty)
    }

    /// Many digits and grouping in the figure leave a letter symbol's affixes whole.
    func testAFigureWithManyDigitsAndGroupingKeepsTheAffixesWhole() {
        XCTAssertEqual(figure("1234567,89", "BYN", "be_BY"), "1234567,89\u{00A0}Br")
        XCTAssertEqual(figure("1234567.89", "CHF", "de_CH"), "CHF\u{00A0}1234567.89")
    }

    /// A symbol with a digit of its own is kept whole: the split is around the probe number, not the first digit.
    /// No ISO currency has such a symbol in any locale, so a made-up code stands in: the formatter uses it as the symbol.
    func testASymbolWithADigitIsKeptWhole() {
        for locale in ["en_US", "de_DE"] {
            let affixes = DashCurrencySymbol.affixes(for: "X1Y", locale: Locale(identifier: locale))
            XCTAssertTrue((affixes.prefix + affixes.suffix).contains("X1Y"), locale)
            let text = locale == "en_US" ? "1,234.50" : "1.234,50"
            XCTAssertEqual(figure(text, "X1Y", locale), formatted(1234.5, "X1Y", locale), locale)
        }
    }

    /// The same text the locale's currency formatter writes for the same figure.
    func testTheFigureMatchesTheLocalesCurrencyFormat() {
        let rows: [(text: String, value: Decimal, code: String, locale: String)] = [
            ("1.08", 1.08, "USD", "en_US"), ("1,08", 1.08, "BYN", "be_BY"), ("1,08", 1.08, "EUR", "de_DE"),
            ("1.08", 1.08, "BYN", "en_US"), ("1,08", 1.08, "EUR", "fr_FR"),
        ]
        for row in rows {
            XCTAssertEqual(figure(row.text, row.code, row.locale), formatted(row.value, row.code, row.locale),
                           "\(row.code) \(row.locale)")
        }
    }

    /// The cached affixes are per currency code and locale: one pair never answers for another.
    func testTheCachedAffixesStayPerLocaleAndCurrency() {
        let byBelarus = DashCurrencySymbol.affixes(for: "BYN", locale: Locale(identifier: "be_BY"))
        let byUS = DashCurrencySymbol.affixes(for: "BYN", locale: Locale(identifier: "en_US"))
        let usdUS = DashCurrencySymbol.affixes(for: "USD", locale: Locale(identifier: "en_US"))
        XCTAssertNotEqual(byBelarus.suffix, byUS.suffix)
        XCTAssertNotEqual(byUS.prefix, usdUS.prefix)
        let again = DashCurrencySymbol.affixes(for: "BYN", locale: Locale(identifier: "be_BY"))
        XCTAssertEqual(again.prefix, byBelarus.prefix)
        XCTAssertEqual(again.suffix, byBelarus.suffix)
    }

    /// A coin's code, or a host's own symbol, is drawn before the figure; Dash has no symbol.
    func testACoinsCodeGoesBeforeAndDashHasNone() {
        let locale = Locale(identifier: "de_DE")
        XCTAssertEqual(CurrencyOption.coin("BTC").amountSymbol, .leading("BTC"))
        XCTAssertNil(CurrencyOption.dash.amountSymbol)
        XCTAssertEqual(CurrencyOption.fiat("EUR").amountSymbol, .currency(code: "EUR"))
        XCTAssertEqual(AmountFigure.figure("0.1", symbol: .leading("BTC"), locale: locale), "BTC0.1")
        XCTAssertEqual(AmountFigure.figure("1.5", symbol: nil, locale: locale), "1.5")
    }
}
