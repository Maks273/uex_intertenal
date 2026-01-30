//
//  AccountInformationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct AccountInformationView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    UexNavigationView(title: "Account Information") {
                        router.pop()
                    }

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 8) {
                            AccountInfoRow(title: "Edit Avatar", value: nil) {}

                            AccountInfoRow(title: "Name", value: viewModel.information.fullName) {
                                router.push(.accountChangeName(viewModel))
                            }

                            AccountInfoRow(title: "Phone", value: viewModel.information.phone) {
                                router.push(.accountChangePhone(viewModel))
                            }

                            AccountInfoRow(title: "Time zone", value: viewModel.information.timeZone) {
                                router.push(.accountChangeTimeZone(viewModel))
                            }

                            AccountInfoRow(title: "Country", value: viewModel.information.country) {
                                router.push(.accountChangeCountry(viewModel))
                            }

                            AccountInfoRow(title: "State", value: viewModel.information.state) {
                                router.push(.accountChangeState(viewModel))
                            }

                            AccountInfoRow(title: "City", value: viewModel.information.city) {
                                router.push(.accountChangeCity(viewModel))
                            }

                            AccountInfoRow(title: "Adress 1", value: viewModel.information.address1) {
                                router.push(.accountChangeAddress1(viewModel))
                            }

                            AccountInfoRow(title: "Adress 2", value: viewModel.information.address2) {
                                router.push(.accountChangeAddress2(viewModel))
                            }
                        }
                    }
                    .padding(.top, 16)
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    AccountInformationView(viewModel: .mockNewUser())
        .environmentObject(Router())
}
