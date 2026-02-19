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

    private var fullName: String {
        let first = viewModel.user.firstName ?? ""
        let last = viewModel.user.lastName ?? ""
        let combined = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
        return combined.isEmpty ? viewModel.user.fullName ?? "" : combined
    }

    private var phone: String {
        viewModel.user.phone ?? "—"
    }

    private var timeZone: String {
        // UserResponse currently we don`t have timeZone, for now we can use current
        TimeZone.current.identifier
    }

    private var country: String {
        viewModel.user.profile?.country?.name ?? "—"
    }

    private var state: String {
        viewModel.user.profile?.state ?? "—"
    }

    private var city: String {
        viewModel.user.profile?.city ?? "—"
    }

    private var address1: String {
        viewModel.user.profile?.address1 ?? "—"
    }

    private var address2: String {
        viewModel.user.profile?.address2 ?? "—"
    }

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
                    .padding(.horizontal, 23)

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 8) {
                            AccountInfoRow(title: "Edit Avatar", value: nil) {
                                router.push(.accountEditAvatar(viewModel))
                            }

                            AccountInfoRow(title: "Name", value: fullName) {
                                router.push(.accountChangeName(viewModel))
                            }

                            AccountInfoRow(title: "Phone", value: phone) {
                                router.push(.accountChangePhone(viewModel))
                            }
                            /*
                            AccountInfoRow(title: "Time zone", value: timeZone) {
                                router.push(.accountChangeTimeZone(viewModel))
                            }
                             */

                            AccountInfoRow(title: "Country", value: country) {
                                router.push(.accountChangeCountry(viewModel))
                            }

                            AccountInfoRow(title: "State", value: state) {
                                router.push(.accountChangeState(viewModel))
                            }

                            AccountInfoRow(title: "City", value: city) {
                                router.push(.accountChangeCity(viewModel))
                            }

                            AccountInfoRow(title: "Address 1", value: address1) {
                                router.push(.accountChangeAddress1(viewModel))
                            }

                            AccountInfoRow(title: "Address 2", value: address2) {
                                router.push(.accountChangeAddress2(viewModel))
                            }
                        }
                    }
                    .padding(.top, 16)
                }
                .toastable()
                .frame(height: geometry.size.height, alignment: .top)
            }
        }
        .navigationBarHidden(true)
    }
}

