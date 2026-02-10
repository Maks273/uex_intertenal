//
//  AccountEditViews.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AccountEditContainer<Content: View>: View {
    let title: String
    let subtitle: String
    let onBack: () -> Void
    let onCancel: () -> Void
    let onSave: () -> Void
    let content: Content

    init(
        title: String,
        subtitle: String,
        onBack: @escaping () -> Void,
        onCancel: @escaping () -> Void,
        onSave: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.onBack = onBack
        self.onCancel = onCancel
        self.onSave = onSave
        self.content = content()
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                PaddedScrollView(verticalPadding: 0, horizontalPadding: 0) {
                    VStack(alignment: .leading, spacing: 20) {
                        Button(action: onBack) {
                            Image(.backSmallIc)
                                .renderingMode(.template)
                                .foregroundStyle(.primaryGrayIcons)
                                .padding(.vertical, 16.5)
                                .padding(.horizontal, 19.5)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text(title.uppercased())
                                .customFont(font: .robotoBold, size: .titleXL)
                                .foregroundStyle(.primaryText)
                                .kerning(1.1)

                            Text(subtitle)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                        }

                        content

                        HStack(spacing: 12) {
                            SecondaryActionButton(title: "Cancel", showsBorder: false) {
                                onCancel()
                            }
                            .frame(height: 44)

                            PrimaryActionButton(title: "Save Changes") {
                                onSave()
                            }
                            .frame(height: 44)
                        }
                        .padding(.top, 40)

                        Spacer(minLength: 24)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
            .navigationBarHidden(true)
        }
    }
}

struct ChangeCountryView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var country: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _country = State(initialValue: viewModel.information.country)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Country",
            subtitle: "Used to comply with regional regulations",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updateCountry(country)
                router.pop()
            }
        ) {
            SelectionFieldView(
                title: "",
                value: country,
                placeholder: "Country",
                variant: .large,
                fieldHeight: 56
            ) {
                // Hook up selection list later
            }
        }
    }
}

struct ChangeStateView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var state: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _state = State(initialValue: viewModel.information.state)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change State",
            subtitle: "Helps determine available services",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updateState(state)
                router.pop()
            }
        ) {
            SelectionFieldView(
                title: "",
                value: state,
                placeholder: "State",
                variant: .large,
                fieldHeight: 56
            ) {
                // Hook up selection list later
            }
        }
    }
}

struct ChangeCityView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var city: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _city = State(initialValue: viewModel.information.city)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change City",
            subtitle: "Helps us personalize your experience",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updateCity(city)
                router.pop()
            }
        ) {
            SelectionFieldView(
                title: "",
                value: city,
                placeholder: "City",
                variant: .large,
                fieldHeight: 56
            ) {
                // Hook up selection list later
            }
        }
    }
}

struct ChangeNameView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var firstName: String
    @State private var lastName: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _firstName = State(initialValue: viewModel.information.firstName)
        _lastName = State(initialValue: viewModel.information.lastName)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Name",
            subtitle: "Update your personal information",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updateName(firstName: firstName, lastName: lastName)
                router.pop()
            }
        ) {
            VStack(spacing: 16) {
                FormFieldView(
                    text: $firstName,
                    title: "",
                    placeholder: "First Name",
                    textInputAutocapitalization: .words,
                    inputTransform: { $0.ensuringLeadingCapitalLetter() },
                    fontSize: .headline,
                    fieldHeight: 56,
                    floatingLabelFontSize: .footnote,
                    placeholderFontSize: .headline
                )

                FormFieldView(
                    text: $lastName,
                    title: "",
                    placeholder: "Last Name",
                    textInputAutocapitalization: .words,
                    inputTransform: { $0.ensuringLeadingCapitalLetter() },
                    fontSize: .headline,
                    fieldHeight: 56,
                    floatingLabelFontSize: .footnote,
                    placeholderFontSize: .headline
                )
            }
        }
    }
}

struct ChangePhoneView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var phone: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _phone = State(initialValue: viewModel.information.phone)
    }

    var body: some View {
        AccountEditContainer(
            title: "Change Phone",
            subtitle: "Change the phone number linked to your account",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updatePhone(phone)
                router.pop()
            }
        ) {
            FormFieldView(
                text: $phone,
                title: "",
                placeholder: "Phone",
                keyboardType: .phonePad,
                fontSize: .headline,
                fieldHeight: 56,
                floatingLabelFontSize: .footnote,
                placeholderFontSize: .headline
            )
        }
    }
}

struct ChangeTimeZoneView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel
    @State private var timeZone: String

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _timeZone = State(initialValue: viewModel.information.timeZone)
    }

    var body: some View {
        AccountEditContainer(
            title: "Time zone",
            subtitle: "Select your local time zone",
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                viewModel.updateTimeZone(timeZone)
                router.pop()
            }
        ) {
            SelectionFieldView(
                title: "",
                value: timeZone,
                placeholder: "Time Zone",
                variant: .large,
                fieldHeight: 56
            ) {
                // Hook up selection list later
            }
        }
    }
}

private struct ChangeAddressView: View {
    @EnvironmentObject private var router: Router
    let title: String
    let subtitle: String
    let placeholder: String
    let onSave: (String) -> Void
    @State private var address: String

    init(
        initialValue: String,
        title: String,
        subtitle: String,
        placeholder: String,
        onSave: @escaping (String) -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.placeholder = placeholder
        self.onSave = onSave
        _address = State(initialValue: initialValue)
    }

    var body: some View {
        AccountEditContainer(
            title: title,
            subtitle: subtitle,
            onBack: { router.pop() },
            onCancel: { router.pop() },
            onSave: {
                onSave(address)
                router.pop()
            }
        ) {
            FormFieldView(
                text: $address,
                title: "",
                placeholder: placeholder,
                fontSize: .headline,
                fieldHeight: 56,
                floatingLabelFontSize: .footnote,
                placeholderFontSize: .headline
            )
        }
    }
}


#Preview("Change Country") {
    ChangeCountryView(viewModel: .mockNewUser())
        .environmentObject(Router())
}

#Preview("Change State") {
    ChangeStateView(viewModel: .mockNewUser())
        .environmentObject(Router())
}

#Preview("Change City") {
    ChangeCityView(viewModel: .mockNewUser())
        .environmentObject(Router())
}

#Preview("Change Name") {
    ChangeNameView(viewModel: .mockNewUser())
        .environmentObject(Router())
}

#Preview("Change Phone") {
    ChangePhoneView(viewModel: .mockNewUser())
        .environmentObject(Router())
}

#Preview("Change Time Zone") {
    ChangeTimeZoneView(viewModel: .mockNewUser())
        .environmentObject(Router())
}

