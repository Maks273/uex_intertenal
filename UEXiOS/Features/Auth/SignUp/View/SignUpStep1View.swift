//
//  SignUpStep1View.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct SignUpStep1View: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SignUpViewModel
    @FocusState private var isPhoneFocused: Bool
    @State private var showCountryPicker = false

    private var countriesForPicker: [CountryResponse] {
        viewModel.availableCountries.isEmpty ? PhoneFieldView.defaultCountriesForPicker : viewModel.availableCountries
    }

    init(viewModel: SignUpViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            UexNavigationView(title: "") {
                router.pop()
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(ignoresSafeArea: false, verticalPadding: 0) {
                VStack(alignment: .leading, spacing: 30) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("CREATE ACCOUNT")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        HStack(alignment: .center, spacing: 3) {
                            Text("Already have an account?")
                            
                            Button {
                                router.popToRoot()
                                router.push(.login(LoginViewModel(api: viewModel.api), false))
                            } label: {
                                Text("Sign in")
                                    .underline()
                            }
                            .buttonStyle(.secondary(fontSize: .body))
                            
                            Text("here")
                        }
                        .customFont()
                        .foregroundStyle(.primaryText)
                    }
                    .padding(.bottom, 5)
                    
                    VStack(alignment: .leading, spacing: 25) {
                        CustomTextField(
                            text: $viewModel.firstName,
                            placeholder: "First Name",
                            isMandatory: true,
                            textInputAutocapitalization: .words,
                            showError: $viewModel.showFirstNameError,
                            inputTransform: { $0.ensuringLeadingCapitalLetter() }
                        )
                        
                        CustomTextField(
                            text: $viewModel.lastName,
                            placeholder: "Last Name",
                            isMandatory: true,
                            textInputAutocapitalization: .words,
                            showError: $viewModel.showLastNameError,
                            inputTransform: { $0.ensuringLeadingCapitalLetter() }
                        )
                        
                        CustomTextField(
                            text: $viewModel.email,
                            placeholder: "Email",
                            isMandatory: true,
                            showError: $viewModel.showEmailError,
                            isEmailField: true,
                            showFormatError: $viewModel.showEmailFormatError
                        )
                        
                        PhoneFieldView(
                            phoneNumber: $viewModel.phoneNumber,
                            showError: $viewModel.showPhoneError,
                            isFocused: $isPhoneFocused,
                            selectedCountry: $viewModel.selectedPhoneCountry,
                            onSelectCountry: { showCountryPicker = true },
                            onE164Change: { viewModel.phoneE164 = $0 }
                        )
                        
                        CustomTextField(text: $viewModel.referralCode, placeholder: "Referral Code", isMandatory: false)
                    }
                    .padding(.bottom, 20)
                    
                    AsyncButton {
                        if viewModel.validateStep1() {
                            router.push(.signUpStep2(viewModel))
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if viewModel.loadingState == .loading {
                                PrimaryButtonSpinner()
                            }
                            
                            Text("Next")
                        }
                        .buttonStyle(.primary)
                    }
                }
            }
        }
        .gradientBackground()
        .focusCancellable()
        .toastable()
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerSheet(
                countries: countriesForPicker,
                selectedCountry: $viewModel.selectedPhoneCountry
            )
        }
    }

}

#Preview {
    SignUpStep1View(viewModel: SignUpViewModel(api: MockApiManager()))
}
