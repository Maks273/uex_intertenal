//
//  KycAddressFormView.swift
//  UEXiOS
//
//

import SwiftUI

struct KycAddressFormView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel

    @State private var state: String = ""
    @State private var city: String = ""
    @State private var address1: String = ""
    @State private var address2: String = ""
    @State private var zipCode: String = ""
    @State private var isSubmitting: Bool = false

    private var countryDisplayText: String {
        guard let country = viewModel.user.profile?.country else { return "Your country" }
        if let short = country.shortName, !short.isEmpty {
            return (country.name ?? "") + " (" + short + ")"
        }
        return country.name ?? "Your country"
    }

    var body: some View {
        ZStack(alignment: .top) {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 16) {
                UexNavigationView(title: "") {
                    router.pop()
                }
                .padding(.horizontal, 23)

                PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("KYC VERIFICATION")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.2)

                        Text("Verification is required to confirm your identity, ensure account security, and gain access to all features of the service.")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)

                        VStack(alignment: .leading, spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Your country:")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.primaryText)
                                Button {
                                    router.push(.accountChangeCountry(viewModel))
                                } label: {
                                    HStack {
                                        Text(countryDisplayText)
                                            .customFont(font: .robotoRegular, size: .headline)
                                            .foregroundStyle(viewModel.user.profile?.country == nil ? .secondaryText : .primaryText)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(.primaryText.opacity(0.7))
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.white.opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                .buttonStyle(.plain)
                            }

                            labeledField("Your state or region:", placeholder: "State or Region", text: $state)
                            labeledField("Your city:", placeholder: "City", text: $city)
                            labeledField("Address 1:", placeholder: "Address 1", text: $address1)
                            labeledField("Address 2:", placeholder: "Address 2", text: $address2)
                            labeledField("Your Zip Code:", placeholder: "Zip Code", text: $zipCode)

                            PrimaryActionButton(title: "Submit", verticalPaddingsForText: 2) {
                                submitAddress()
                            }
                            .disabled(isSubmitting)
                            .padding(.top, 8)
                            Spacer()
                        }
                    }
                    .padding(.top, 8)
                }
            }
            .padding(.top)
        }
        .navigationBarHidden(true)
        .toastable()
        .onAppear {
            loadInitialValues()
        }
    }

    private func loadInitialValues() {
        let p = viewModel.user.profile
        state = p?.state ?? ""
        city = p?.city ?? ""
        address1 = p?.address1 ?? ""
        address2 = p?.address2 ?? ""
        zipCode = p?.zipCode ?? ""
    }

    private func labeledField(_ label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .customFont(font: .robotoBold, size: .footnote)
                .foregroundStyle(.primaryText)
                .padding(.leading, 15)
            FormFieldView(
                text: text,
                title: "",
                placeholder: placeholder,
                fontSize: .headline,
                fieldHeight: 60,
                floatingLabelFontSize: .footnote,
                placeholderFontSize: .headline
            )
        }
    }

    private func submitAddress() {
        guard let resolvedCountryId = viewModel.user.profile?.country?.id else {
            ToastManager.shared.show(type: .error, message: "Country is required.")
            return
        }
        isSubmitting = true
        Task {
            let ok = await viewModel.savePersonalInformation(
                countryId: resolvedCountryId,
                state: state.trimmingCharacters(in: .whitespacesAndNewlines),
                city: city.trimmingCharacters(in: .whitespacesAndNewlines),
                address1: address1.trimmingCharacters(in: .whitespacesAndNewlines),
                address2: address2.trimmingCharacters(in: .whitespacesAndNewlines),
                zipCode: zipCode.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            await MainActor.run {
                isSubmitting = false
                if ok {
                    router.pop()
                }
            }
        }
    }
}

#Preview {
    let user = UserResponse(
        id: 1,
        email: "u@u.com",
        firstName: "John",
        lastName: "Doe",
        fullName: nil,
        phone: nil,
        isAddressVerified: false,
        isIdentityVerified: false,
        isSubVerified: false,
        profile: UserProfile(country: Country(id: 2, name: "United States", shortName: "US", iso3: nil, numberCode: nil, phoneCode: nil)),
        verification: nil,
        picture: nil,
        pictureThumb: nil,
        type: nil,
        applicantId: nil,
        totalVolumes: nil,
        nameMismatchAttempts: nil
    )
    return KycAddressFormView(viewModel: AccountFlowViewModel(user: user, api: MockApiManager()))
        .environmentObject(Router())
}
