//
//  CountryPickerSheet.swift
//  UEXiOS
//

import SwiftUI

struct CountryPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let countries: [CountryResponse]
    @Binding var selectedCountry: CountryResponse?
    @State private var searchText = ""

    private static func flag(regionCode: String) -> String {
        let base: UInt32 = 127397
        return regionCode.uppercased().prefix(2).unicodeScalars
            .compactMap { UnicodeScalar(base + $0.value).map { String($0) } }
            .joined()
    }

    private var filteredCountries: [CountryResponse] {
        guard !searchText.isEmpty else { return countries }
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return countries.filter {
            ($0.name ?? "").lowercased().contains(q) ||
            ($0.shortName ?? "").lowercased().contains(q) ||
            "\($0.phoneCode ?? 0)".contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredCountries) { country in
                    Button {
                        selectedCountry = country
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            if let code = country.shortName, code.count == 2 {
                                Text(Self.flag(regionCode: code))
                                    .font(.system(size: 28))
                            } else {
                                Text("")
                                    .frame(width: 28, height: 28)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(country.name ?? country.shortName ?? "?")
                                    .customFont(font: .robotoRegular, size: .headline)
                                    .foregroundStyle(.primaryText)
                                if let code = country.phoneCode {
                                    Text("+\(code)")
                                        .customFont(font: .robotoRegular, size: .footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            if selectedCountry?.id == country.id || selectedCountry?.shortName == country.shortName {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.primaryGreen)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                }
            }
            .listStyle(.plain)
            .searchable(text: $searchText, prompt: "Search country")
            .navigationTitle("Country code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.primaryText)
                }
            }
        }
    }
}
