//
//  MockApiManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 12.08.2025.
//

import Foundation

class MockApiManager: APIManagerProtocol {
    func uploadProfileImage(_ data: Data, fileName: String, mimeType: String) async throws -> UploadProfileImageResult {
        _ = data
        _ = mimeType
        return UploadProfileImageResult(
            status: true,
            message: "Successfully uploaded image",
            data: UploadProfileImageData(
                picture: "/uploads/user-profile/\(fileName)",
                pictureThumb: "/uploads/user-profile/thumb/\(fileName)"
            )
        )
    }
    
    var shouldThrowError = false
    
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse> {
        return DataContainer(
            data: LoginResponse(
                token: "mock-token",
                refreshToken: "mock-refresh-token",
                twoFactorEnabled: false,
                twoFactorRequired: false
            ),
            status: true
        )
    }
    
    func logout() async throws -> NoContent {
        return NoContent()
    }

    func registerDeviceToken(_ deviceToken: String) async throws -> NoContent {
        return NoContent()
    }

    func removeDeviceToken(_ deviceToken: String) async throws -> NoContent {
        return NoContent()
    }

    func checkRegistrationEmail(_ email: String) async throws -> DataContainer<SuccessResponse> {
        return DataContainer(data: SuccessResponse(message: "Email is available"), status: true)
    }

    func register(_ request: RegistrationRequest) async throws -> RegistrationResponse {
        return RegistrationResponse(
            response: RegistrationResponseBody(
                status: RegistrationStatus(message: "OK", code: 200),
                records: RegistrationRecords(status: true, success: "Registration Successful!")
            )
        )
    }

    func resetPassword(email: String) async throws -> OptionalDataContainer<NoContent> {
        return OptionalDataContainer(data: nil, code: 200, message: "Reset email sent")
    }

    func verifyTwoFactorCode(_ request: TwoFactorVerifyRequest) async throws -> DataContainer<SuccessResponse> {
        _ = request
        return DataContainer(data: SuccessResponse(message: "2FA code verified"), status: true)
    }

    func enableTwoFactor(_ request: TwoFactorCodeRequest) async throws -> DataContainer<SuccessResponse> {
        _ = request
        return DataContainer(data: SuccessResponse(message: "2FA enabled"), status: true)
    }

    func disableTwoFactor(_ request: TwoFactorCodeRequest) async throws -> DataContainer<SuccessResponse> {
        return DataContainer(data: SuccessResponse(message: "2FA disabled"), status: true)
    }

    func updatePersonalInformation(_ request: UpdatePersonalInformationRequest) async throws -> DataContainer<SuccessResponse> {
        _ = request
        return DataContainer(data: SuccessResponse(message: "Successfully updated personal information."), status: true)
    }

    func updateAddress(_ request: UpdateAddressRequest) async throws -> DataContainer<SuccessResponse> {
        _ = request
        return DataContainer(data: SuccessResponse(message: "Successfully updated address."), status: true)
    }

    func changePassword(_ request: ChangePasswordRequest) async throws -> DataContainer<SuccessResponse> {
        _ = request
        return DataContainer(data: SuccessResponse(message: "Password changed"), status: true)
    }

    func generateTwoFactorSecret() async throws -> DataContainer<TwoFactorSecretResponse> {
        return DataContainer(
            data: TwoFactorSecretResponse(secret: "MOCKSECRET", qrCode: nil, otpauthUrl: nil),
            status: true
        )
    }

    func toggleTwoFactorTransactions(_ request: TwoFactorTransactionRequest) async throws -> DataContainer<SuccessResponse> {
        return DataContainer(data: SuccessResponse(message: "2FA transactions updated"), status: true)
    }

    func fetchUserData(token: String) async throws -> UserResponse {
        return UserResponse(
            id: 0,
            email: "",
            firstName: "",
            lastName: "",
            fullName: "",
            phone: nil,
            isAddressVerified: false,
            isIdentityVerified: false,
            isSubVerified: false,
            profile: UserProfile(
                id: 566,
                is2faEnabled: false,
                isTxn2faEnabled: false,
                emailVerification: false,
                defaultCurrency: "1",
                country: Country(
                    id: 226,
                    name: "United States",
                    shortName: "US",
                    iso3: "USA",
                    numberCode: 840,
                    phoneCode: 1
                ),
                state: nil,
                city: nil,
                address1: nil,
                address2: nil,
                zipCode: nil
            ),
            verification: UserVerification(
                isAddressVerified: false,
                isIdentityVerified: false,
                isSubVerified: false,
                step: 0
            ),
            picture: "/uploads/user-profile/Screenshot2026-02-03at111659.webp",
            pictureThumb: "/uploads/user-profile/thumb/Screenshot2026-02-03at111659.webp"
        )
    }
    
    func getUser() async throws -> DataContainer<UserResponse> {
        return DataContainer(
            data: UserResponse(
                id: 0,
                email: "",
                firstName: "",
                lastName: "",
                fullName: "",
                phone: nil,
                isAddressVerified: false,
                isIdentityVerified: false,
                isSubVerified: false,
                profile: UserProfile(
                    id: 566,
                    is2faEnabled: false,
                    isTxn2faEnabled: false,
                    emailVerification: false,
                    defaultCurrency: "1",
                    country: Country(
                        id: 226,
                        name: "United States",
                        shortName: "US",
                        iso3: "USA",
                        numberCode: 840,
                        phoneCode: 1
                    ),
                    state: nil,
                    city: nil,
                    address1: nil,
                    address2: nil,
                    zipCode: nil
                ),
                verification: UserVerification(
                    isAddressVerified: false,
                    isIdentityVerified: false,
                    isSubVerified: false,
                    step: 0
                ),
                picture: "/uploads/user-profile/Screenshot2026-02-03at111659.webp",
                pictureThumb: "/uploads/user-profile/thumb/Screenshot2026-02-03at111659.webp"
            ),
            status: true
        )
    }

    func getAllKycDocuments() async throws -> DataContainer<[KycDocumentResponse]> {
        return DataContainer(data: [], status: true)
    }

    func storeKycDocument(_ request: KycDocumentStoreRequest, file: KycUploadFile) async throws -> DataContainer<SuccessResponse> {
        _ = request
        _ = file
        return DataContainer(data: SuccessResponse(message: "Your file successfully uploaded"), status: true)
    }

    func getSumSubAccessToken() async throws -> DataContainer<SumSubAccessTokenResponse> {
        DataContainer(data: SumSubAccessTokenResponse(token: "mock-sumsub-token-for-testing"), status: true)
    }

    func getSumSubLimitedVolume() async throws -> SumSubLimitedVolumeResponse {
        SumSubLimitedVolumeResponse(minVolume: 10_000_000)
    }

    func getSumSubRejectedStatus() async throws -> SumSubRejectedStatusResponse {
        SumSubRejectedStatusResponse(
            status: nil,
            reviewStatus: nil,
            reviewAnswer: nil,
            moderationComment: nil,
            rejectLabels: nil,
            currentStatus: nil
        )
    }

    func getLatestNotifications() async throws -> DataContainer<[NotificationModel]> {
        return DataContainer(
            data: [
                NotificationModel(
                    id: 1,
                    type: "green",
                    title: "New login to your account",
                    message: "IP: 176.37.158.256\nDevice: Desktop\nLocation: USA, Boston\n\nIf it wasn't you, urgently change your password or contact support.",
                    isModal: false,
                    linkTitle: "Go to account",
                    linkUrl: "/account",
                    createdAt: "2025-12-22",
                    isRead: false
                )
            ],
            status: true
        )
    }
    
    func getLatestModalNotification() async throws -> DataContainer<[NotificationModel]> {
        return DataContainer(
            data: [
                NotificationModel(
                    id: 2,
                    type: "green",
                    title: "Test",
                    message: "Test message",
                    isModal: true,
                    linkTitle: nil,
                    linkUrl: nil,
                    createdAt: "2026-01-04 20:57:38",
                    isRead: false
                )
            ],
            status: true
        )
    }
    
    func markNotificationAsRead(id: Int) async throws -> DataContainer<SuccessResponse> {
        return DataContainer(
            data: SuccessResponse(message: "Mark as read"),
            status: true
        )
    }
    
    // MARK: - Transactions
    
    func getTransactions(page: Int, perPage: Int, dateFrom: String?, dateTo: String?, currency: String?, status: String?, type: String?, paymentMethod: String?) async throws -> DataContainer<LaravelPaginationContainer<Transaction>> {
        let mockTransactions = [
            Transaction(
                id: 1,
                endUserId: nil,
                paymentMethod: PaymentMethod(type: 20, label: "Exchange"),
                merchantId: nil,
                uuid: "TX-001",
                transactionType: TransactionType(type: 6, label: "Exchange To", description: ""),
                amount: "357928528.3580",
                chargePercentage: "0.0",
                chargeFixed: "0.0",
                total: "357928528.3580",
                totalFee: "0.0",
                status: "Success",
                createdAt: "2025-02-28 12:00:00",
                updatedAt: "2025-02-28 12:00:00",
                currency: Currency(name: "Dogecoin", code: "DOGE", symbol: "$DOG", decimal: 8, logo: "doge_ic"),
                confirmations: 0,
                referenceId: nil,
                note: nil,
                userEnd: nil,
                metadata: nil
            )
        ]
        let pagination = LaravelPaginationContainer(
            data: mockTransactions,
            currentPage: page,
            perPage: perPage,
            total: 89,
            from: (page - 1) * perPage + 1,
            to: min(page * perPage, 89),
            lastPage: 9,
            firstPageUrl: nil,
            lastPageUrl: nil,
            nextPageUrl: page < 9 ? "next" : nil,
            prevPageUrl: page > 1 ? "prev" : nil,
            path: nil,
            links: nil
        )
        return DataContainer(
            data: pagination,
            status: true
        )
    }
    
    func getTransactionDetails(id: Int) async throws -> DataContainer<TransactionDetails> {
        // Use the correct endpoint path
        let details = TransactionDetails(
            id: id,
            endUserId: 123,
            currencyId: 1,
            paymentMethod: PaymentMethod(type: 1, label: "Exchange To"),
            merchantId: 1001,
            referenceId: nil,
            uuid: "014C6BD42AB4B",
            transactionType: TransactionType(type: 1, label: "Exchange To", description: ""),
            amount: "27.28647377",
            totalFee: "0.00",
            feeOtherCurrency: nil,
            fees: nil,
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "27.28647377",
            note: nil,
            status: "Success",
            createdAt: "2025-02-27 20:30:00",
            updatedAt: "2025-02-27 20:30:00",
            detail: DetailWrapper(detail: nil),
            userEnd: UserEnd(
                id: 123,
                firstName: "Alexandr",
                lastName: "Jonson",
                fullName: "Alexandr Jonson",
                email: "alexandr@example.com"
            ),
            currency: Currency(name: "Dogecoin", code: "DOGE", symbol: "$DOG", decimal: 8, logo: "doge_ic")
        )
        return DataContainer(data: details, status: true)
    }

    // MARK: - Withdrawals (Fiat)

    func getFiatWithdrawalPaymentMethods() async throws -> DataContainer<[WithdrawalPaymentMethodResponse]> {
        return DataContainer(
            data: [
                WithdrawalPaymentMethodResponse(id: 5, label: "Wire transfer", img: "/assets/images/payment-method-bank.svg"),
                WithdrawalPaymentMethodResponse(id: 6, label: "PayPal", img: "/assets/images/payment-method-paypal.svg"),
                WithdrawalPaymentMethodResponse(id: 7, label: "Zelle", img: "/assets/images/payment-method-zelle.svg")
            ],
            status: true
        )
    }
    
    func getWithdrawalLimitsDay() async throws -> DataContainer<WithdrawalLimitsDayResponse> {
        return DataContainer(
            data: WithdrawalLimitsDayResponse(residue: "9223372036854775807"),
            status: true
        )
    }
    
    func getWithdrawalLimits() async throws -> DataContainer<WithdrawalLimitsResponse> {
        return DataContainer(
            data: WithdrawalLimitsResponse(tier0: "50000", tier1: "100000", tier2: "unlimited"),
            status: true
        )
    }
    
    func getCountries() async throws -> DataContainer<[CountryResponse]> {
        return DataContainer(
            data: [
                CountryResponse(id: 1, shortName: "AF", name: "Afghanistan", iso3: "AFG", numberCode: 4, phoneCode: 93),
                CountryResponse(id: 2, shortName: "US", name: "United States", iso3: "USA", numberCode: 840, phoneCode: 1)
            ],
            status: true
        )
    }

    func getWithdrawalSettings() async throws -> DataContainer<[WithdrawalSettingResponse]> {
        return DataContainer(
            data: [
                WithdrawalSettingResponse(
                    id: 3,
                    userId: 15,
                    paymentMethodData: WithdrawalSettingPaymentMethodData(
                        paymentMethodId: 6,
                        label: "PayPal",
                        img: "/assets/images/payment-method/paypal.png",
                        data: WithdrawalSettingMetadata(
                            email: nil,
                            phone: nil,
                            zelleId: nil,
                            accountName: nil,
                            accountNumber: nil,
                            bankName: nil,
                            bankBranchName: nil,
                            bankBranchCity: nil,
                            bankBranchAddress: nil,
                            swiftCode: nil,
                            country: nil
                        )
                    )
                ),
                WithdrawalSettingResponse(
                    id: 4,
                    userId: 15,
                    paymentMethodData: WithdrawalSettingPaymentMethodData(
                        paymentMethodId: 7,
                        label: "Zelle",
                        img: "/assets/images/payment-method/zelle.png",
                        data: WithdrawalSettingMetadata(
                            email: nil,
                            phone: nil,
                            zelleId: nil,
                            accountName: nil,
                            accountNumber: nil,
                            bankName: nil,
                            bankBranchName: nil,
                            bankBranchCity: nil,
                            bankBranchAddress: nil,
                            swiftCode: nil,
                            country: nil
                        )
                    )
                )
            ],
            status: true
        )
    }

    func createWithdrawalSetting(_ request: CreateWithdrawalSettingRequest) async throws -> DataContainer<WithdrawalSettingResponse> {
        return DataContainer(
            data: WithdrawalSettingResponse(
                id: 53,
                userId: 15,
                paymentMethodData: WithdrawalSettingPaymentMethodData(
                    paymentMethodId: request.paymentMethodId,
                    label: request.paymentMethodId == 7 ? "Zelle" : "PayPal",
                    img: "/assets/images/payment-method/zelle.png",
                    data: request.metadata
                )
            ),
            status: true
        )
    }

    func updateWithdrawalSetting(_ request: UpdateWithdrawalSettingRequest) async throws -> DataContainer<WithdrawalSettingResponse> {
        return DataContainer(
            data: WithdrawalSettingResponse(
                id: request.withdrawalsSettingId,
                userId: 15,
                paymentMethodData: WithdrawalSettingPaymentMethodData(
                    paymentMethodId: 7,
                    label: "Zelle",
                    img: "/assets/images/payment-method/zelle.png",
                    data: request.metadata
                )
            ),
            status: true
        )
    }

    func deleteWithdrawalSetting(_ request: DeleteWithdrawalSettingRequest) async throws -> DataContainer<SuccessResponse> {
        return DataContainer(
            data: SuccessResponse(message: "Successfully deleted withdrawal setting"),
            status: true
        )
    }

    func getAllowedWithdrawalCurrencies(_ request: AllowWithdrawalCurrenciesRequest) async throws -> DataContainer<[CurrencyDetail]> {
        return DataContainer(
            data: [
                CurrencyDetail(id: 1, name: "US Dollar", code: "USD", symbol: "$", decimal: 2, logo: "icons8-us-dollar-64.png", type: "fiat", isBase: true, network: "", chain: nil, hasDestinationTag: nil),
                CurrencyDetail(id: 2, name: "Euro", code: "EUR", symbol: "€", decimal: 2, logo: "icons8-euro-64.png", type: "fiat", isBase: true, network: "", chain: nil, hasDestinationTag: nil)
            ],
            status: true
        )
    }

    func checkFiatWithdrawalLimit(_ request: CheckFiatWithdrawalLimitRequest) async throws -> DataContainer<FiatWithdrawalLimitResponse> {
        return DataContainer(
            data: FiatWithdrawalLimitResponse(
                chargePercentageFee: "2.00000000",
                fixPercentageFee: "45.20000000",
                totalFee: "47.20000000",
                minLimit: "10.00000000",
                maxLimit: "1000.00000000",
                feeOtherCurrency: [WithdrawalFeeCurrency(id: 26, code: "UEXC", amount: "3000.00000000")]
            ),
            status: true
        )
    }

    func createFiatWithdrawal(_ request: CreateFiatWithdrawalRequest) async throws -> DataContainer<FiatWithdrawalCreateResponse> {
        return DataContainer(
            data: FiatWithdrawalCreateResponse(amount: request.amount),
            status: true
        )
    }

    func getCryptoAvailableBalance(currencyId: Int) async throws -> CryptoAvailableBalanceResponse {
        CryptoAvailableBalanceResponse(status: true, data: CryptoAvailableBalanceData(amount: 1.5))
    }

    func checkCryptoWithdrawalLimit(_ request: CheckCryptoWithdrawalLimitRequest) async throws -> CheckCryptoWithdrawalLimitResponse {
        CheckCryptoWithdrawalLimitResponse(
            status: true,
            data: CheckCryptoWithdrawalLimitData(
                amount: request.amount,
                grossAmount: request.amount,
                totalFee: "0",
                feeOtherCurrency: [CryptoWithdrawalFeeCurrency(id: 26, code: "UEXC", amount: "8")]
            )
        )
    }

    func createCryptoWithdrawal(_ request: CreateCryptoWithdrawalRequest) async throws -> CreateCryptoWithdrawalResponse {
        CreateCryptoWithdrawalResponse(status: true, data: CreateCryptoWithdrawalData(amount: request.amount))
    }

    func sendWithdrawalEmailCode() async throws -> DataContainer<SendEmailCodeResponse> {
        return DataContainer(
            data: SendEmailCodeResponse(isSent: true, isCodeRequired: true, message: "Email code sent successfully"),
            status: true
        )
    }

    func getDepositInit() async throws -> DepositInitResponse {
        DepositInitResponse(
            status: true,
            data: DepositInitData(
                defaultWallet: 1,
                activeCurrencyList: [
                    DepositCurrencyItem(id: 1, code: "USD", type: "fiat"),
                    DepositCurrencyItem(id: 2, code: "GBP", type: "fiat"),
                    DepositCurrencyItem(id: 3, code: "EUR", type: "fiat"),
                    DepositCurrencyItem(id: 105, code: "CAD", type: "fiat"),
                    DepositCurrencyItem(id: 106, code: "AUD", type: "fiat")
                ]
            )
        )
    }

    func getDepositPaymentMethods(currencyId: Int) async throws -> DepositPaymentMethodsResponse {
        _ = currencyId
        let methods: [String: DepositPaymentMethodItem] = [
            "2": DepositPaymentMethodItem(id: 2, name: "Visa / Mastercard", alias: "visa/mastercard"),
            "3": DepositPaymentMethodItem(id: 3, name: "Paypal", alias: "paypal"),
            "12": DepositPaymentMethodItem(id: 12, name: "Zelle", alias: "zelle"),
            "19": DepositPaymentMethodItem(id: 19, name: "Wire Transfer", alias: "wiretransfer"),
            "33": DepositPaymentMethodItem(id: 33, name: "Google Pay", alias: "googlepay"),
            "34": DepositPaymentMethodItem(id: 34, name: "Apple Pay", alias: "applepay")
        ]
        return DepositPaymentMethodsResponse(
            status: true,
            data: DepositPaymentMethodsData(paymentMethods: methods, preference: "2")
        )
    }

    func getDepositWireTransferTypes() async throws -> DepositWireTransferTypesResponse {
        DepositWireTransferTypesResponse(
            status: true,
            data: DepositWireTransferTypesData(wireTransferTypes: ["usa_domestic", "international"])
        )
    }

    func getDepositFeesLimit(request: DepositFeesLimitRequest) async throws -> DepositFeesLimitResponse {
        DepositFeesLimitResponse(
            status: true,
            data: DepositFeesLimitData(
                feesFixed: "0",
                feesPercentage: "10",
                totalFees: 1,
                amount: request.amount,
                totalAmount: (Double(request.amount) ?? 10) + 1,
                formattedFeesFixed: "0",
                formattedFeesPercentage: "10%",
                formattedTotalFees: "1",
                formattedAmount: request.amount,
                formattedTotalAmount: "11",
                currencyId: request.currencyId,
                currencyType: "fiat",
                currencyCode: "USD",
                currencySymbol: "$",
                paymentMethodName: "Wire Transfer",
                min: "1",
                max: nil
            )
        )
    }

    func getDepositConfirmUrl(request: DepositConfirmUrlRequest) async throws -> DepositConfirmUrlResponse {
        let base = EnvironmentConfig.webBaseURL
        let url = "\(base)/deposit/webview/confirm?currency_id=\(request.currencyId)&amount=\(request.amount)&payment_method=\(request.paymentMethod)"
        return DepositConfirmUrlResponse(
            status: true,
            data: DepositConfirmUrlData(confirmUrl: url)
        )
    }

    func getTransactionsMetadata() async throws -> DataContainer<TransactionMetadata> {
        let metadata = TransactionMetadata(
            statuses: [
                "PENDING": "Pending",
                "SUCCESS": "Success",
                "FAILED": "Failed"
            ],
            paymentMethods: [
                "2": "Stripe",
                "3": "PayPal",
                "4": "Crypto"
            ],
            type: [
                "1": "Deposit",
                "2": "Withdrawal",
                "3": "Transferred"
            ],
            transactionTypeImages: [
                "1": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\"><path fill=\"currentColor\" d=\"M12 2L2 7v10c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V7l-10-5z\"/></svg>",
                "2": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\"><path fill=\"currentColor\" d=\"M16 17.01V10h-2v7.01h-3L15 21l4-3.99h-3zM9 3L5 6.99h3V14h2V6.99h3L9 3z\"/></svg>",
                "3": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\"><path fill=\"currentColor\" d=\"M21 16v-2l-8-5V3.5c0-.83-.67-1.5-1.5-1.5S10 2.67 10 3.5V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5l8 2.5z\"/></svg>"
            ],
            paymentMethodIcons: nil
        )
        return DataContainer(data: metadata, status: true)
    }
    
    func downloadTransactionPDF(id: Int) async throws -> Data {
        return Data()
    }
    
    func getBalances() async throws -> DataContainer<[BalanceResponse]> {
        return DataContainer(
            data: [
                BalanceResponse(
                    id: 31927,
                    currencyId: 1,
                    balance: "12000.00000000",
                    balanceUsd: "12000.00000000",
                    sort: 1,
                    address: nil,
                    hash: nil
                ),
                BalanceResponse(
                    id: 31928,
                    currencyId: 10,
                    balance: "0.57500000",
                    balanceUsd: "11540.00000000",
                    sort: 2,
                    address: nil,
                    hash: nil
                )
            ],
            status: true
        )
    }

    func getBalanceHistory(interval: String) async throws -> DataContainer<[BalanceHistoryPointResponse]> {
        let points = Self.makeMockHistoryPoints(interval: interval)
        return DataContainer(data: points, status: true)
    }

    func getUexHolds() async throws -> UexHoldsResponse {
        return UexHoldsResponse(
            status: true,
            data: UexHoldsData(
                holds: [
                    UexHoldItem(
                        type: 1,
                        typeName: "CARD_DEPOSIT",
                        holdDays: 3,
                        totalAmountUsd: 84,
                        currencies: [
                            UexHoldCurrency(
                                currencyId: 1,
                                currencyCode: "USD",
                                amount: 84,
                                usdAmount: 84
                            )
                        ]
                    ),
                    UexHoldItem(
                        type: 3,
                        typeName: "UEXC",
                        holdDays: 14,
                        totalAmountUsd: 0,
                        currencies: [
                            UexHoldCurrency(
                                currencyFrom: "$UEX",
                                currencyTo: "USD",
                                amount: 1,
                                usdAmount: 2.5
                            ),
                            UexHoldCurrency(
                                currencyFrom: "$UEX",
                                currencyTo: "USD",
                                amount: 1,
                                usdAmount: 2.5
                            ),
                            UexHoldCurrency(
                                currencyFrom: "$UEX",
                                currencyTo: "USD",
                                amount: 1,
                                usdAmount: 2.5
                            )
                        ]
                    )
                ],
                totalAmount: 84,
                totalAmountUsd: 84,
                count: 7
            )
        )
    }

    func getUexHolds(currencyId: Int) async throws -> UexHoldsResponse {
        let allResponse = try await getUexHolds()
        let filtered = (allResponse.data.holds ?? []).filter { item in
            item.currencyId?.value == currencyId
                || item.currencies?.contains { $0.currencyId?.value == currencyId } == true
        }
        return UexHoldsResponse(
            status: true,
            data: UexHoldsData(holds: filtered)
        )
    }
    
    func getCurrencies() async throws -> DataContainer<[CurrencyDetail]> {
        return DataContainer(
            data: [
                CurrencyDetail(
                    id: 1,
                    name: "US Dollar",
                    code: "USD",
                    symbol: "$",
                    decimal: 8,
                    logo: "icons8-us-dollar-64.png",
                    type: "fiat",
                    isBase: true,
                    network: "",
                    chain: Chain(
                        groupId: 120,
                        id: 120,
                        title: "FIAT",
                        shortName: "FIAT",
                        fullName: "fiat",
                        metadata: [],
                        icon: "icons8-us-dollar-64.png"
                    ),
                    hasDestinationTag: nil
                ),
                CurrencyDetail(
                    id: 24,
                    name: "Tether USD",
                    code: "USDT",
                    symbol: "USDT",
                    decimal: 8,
                    logo: "1736185732.png",
                    type: "crypto_token",
                    isBase: true,
                    network: "TRX",
                    chain: Chain(
                        groupId: 29,
                        id: 29,
                        title: "Tron",
                        shortName: "TRX",
                        fullName: "tron",
                        metadata: [],
                        icon: "1736179797.png"
                    ),
                    hasDestinationTag: nil
                ),
                CurrencyDetail(
                    id: 10,
                    name: "Bitcoin",
                    code: "BTC",
                    symbol: "฿",
                    decimal: 8,
                    logo: "1729117947.png",
                    type: "crypto_asset",
                    isBase: true,
                    network: "BTC",
                    chain: Chain(
                        groupId: 26,
                        id: 26,
                        title: "Bitcoin",
                        shortName: "BTC",
                        fullName: "bitcoin",
                        metadata: [],
                        icon: "1729117947.png"
                    ),
                    hasDestinationTag: nil
                )
            ],
            status: true
        )
    }

    private static func makeMockHistoryPoints(interval: String) -> [BalanceHistoryPointResponse] {
        let count: Int
        let daysStep: Int

        switch interval {
        case "7d":
            count = 7
            daysStep = 1
        case "30d":
            count = 30
            daysStep = 1
        case "365d":
            count = 12
            daysStep = 30
        default:
            count = 24
            daysStep = 30
        }

        let baseValue = Decimal(22_500)
        let calendar = Calendar.current
        var points: [BalanceHistoryPointResponse] = []

        for index in 0..<count {
            let dayOffset = -((count - 1 - index) * daysStep)
            let baseDate = calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()
            let date = calendar.date(byAdding: .day, value: dayOffset, to: baseDate) ?? Date()
            let fluctuation = Decimal(index % 5) * 120
            let value = baseValue + fluctuation + Decimal(index * 15)
            points.append(BalanceHistoryPointResponse(date: date, value: value))
        }

        return points
    }
    
    func getOrCreateWallet(currencyId: Int) async throws -> DataContainer<WalletResponse> {
        return DataContainer(
            data: WalletResponse(currencyId: currencyId, address: "0xabc123...", userId: nil),
            status: true
        )
    }

    func getCurrencyChangeByInterval(currencyId: Int, interval: String) async throws -> CurrencyChangeByIntervalResponse {
        let points = (0..<7).map { day in
            CurrencyChangePoint(price: String(format: "%.2f", 1.0 + Double(day) * 0.01), time: "2026-02-\(14 + day)")
        }
        let data = CurrencyChangeByIntervalData(
            currency: currencyId,
            interval: interval,
            nowPrice: "1.05",
            priceByInterval: "1.00",
            changePercent: "5.00",
            points: points
        )
        return CurrencyChangeByIntervalResponse(data: data)
    }

    func getCoinmarketcapInfo(currencyId: Int) async throws -> CoinmarketcapInfoResponse {
        return CoinmarketcapInfoResponse(
            data: CoinmarketcapInfoData(
                marketCap: "$183.66B",
                circulatingSupply: "183.74B USDT",
                totalSupply: "187.95B USDT",
                contractSecurity: "No significant risks found",
                honeypotRisk: "No significant risks found"
            )
        )
    }
    
    // MARK: - Exchange
    
    func getExchangeCurrencies() async throws -> DataContainer<[ExchangeCurrency]> {
        return DataContainer(
            data: [
                ExchangeCurrency(id: 1, code: "USD", name: "US Dollar", symbol: "$", logo: "usd.png", decimal: 8, balance: "1000.00", balanceUsd: "1000.00"),
                ExchangeCurrency(id: 10, code: "BTC", name: "Bitcoin", symbol: "฿", logo: "btc.png", decimal: 8, balance: "0.5", balanceUsd: "20000.00"),
                ExchangeCurrency(id: 16, code: "ETH", name: "Ethereum", symbol: "ETH", logo: "eth.png", decimal: 8, balance: "2.5", balanceUsd: "5000.00"),
                ExchangeCurrency(id: 17, code: "ADA", name: "Cardano", symbol: "ADA", logo: "ada.png", decimal: 6, balance: "1000.0", balanceUsd: "500.00")
            ],
            status: true
        )
    }
    
    func getExchangeRate(request: ExchangeRateRequest) async throws -> DataContainer<ExchangeRateResponse> {
        // Mock rate calculation
        let rate = "1.359827"
        let amount = Double(request.amount) ?? 0.0
        let convert = amount * (Double(rate) ?? 1.0)
        let commission = amount * 0.01
        
        return DataContainer(
            data: ExchangeRateResponse(
                rate: rate,
                rateWithoutCommission: rate,
                convert: String(format: "%.8f", convert),
                convertWithoutCommission: String(format: "%.8f", convert),
                commission: String(format: "%.8f", commission),
                rateUsd: "1",
                dogLimit: 10000,
                fees: []
            ),
            status: true
        )
    }
    
    func createExchange(
        request: CreateExchangeRequest
    ) async throws -> DataContainer<CreateExchangeResponse> {

        let fromCurrencyDetail = ExchangeCurrencyDetail(
            id: request.from,
            code: "USD",
            name: "US Dollar",
            symbol: "$",
            logo: "icons8-us-dollar-64.png",
            decimal: 8,
            network: "",
            type: "fiat",
            isBase: true,
            status: true,
            parent: nil,
            chain: ExchangeChain(
                id: 120,
                groupId: 120,
                title: "FIAT",
                shortName: "FIAT",
                fullName: "fiat",
                icon: "icons8-us-dollar-64.png",
                metadata: []
            ),
            hasDestinationTag: false
        )

        let toCurrencyDetail = ExchangeCurrencyDetail(
            id: request.to,
            code: "GBP",
            name: "Pound Sterling",
            symbol: "£",
            logo: "icons8-british-pound-64.png",
            decimal: 8,
            network: "",
            type: "fiat",
            isBase: true,
            status: true,
            parent: nil,
            chain: ExchangeChain(
                id: 120,
                groupId: 120,
                title: "FIAT",
                shortName: "FIAT",
                fullName: "fiat",
                icon: "icons8-british-pound-64.png",
                metadata: []
            ),
            hasDestinationTag: false
        )

        let response = CreateExchangeResponse(
            convert: "74.28210000",
            currencyFrom: fromCurrencyDetail,
            currencyTo: toCurrencyDetail,
            newBalance: "174.28210000",
            id: 101,
            transactionId: 101,
            pdfUrl: "https://stage-copr-qtech.site/v2/transactions/101/pdf"
        )

        return DataContainer(
            data: response,
            status: true
        )
    }

    // MARK: - Feedback
    
    func checkFeedback(type: Int) async throws -> DataContainer<FeedbackCheckResponse> {
        return DataContainer(
            data: FeedbackCheckResponse(result: false),
            status: true
        )
    }
    
    func addFeedback(request: FeedbackRequest) async throws -> DataContainer<FeedbackResponse> {
        return DataContainer(
            data: FeedbackResponse(
                id: 1,
                rating: request.rating,
                type: request.type,
                userId: 1,
                description: request.description,
                createdAt: "2026-01-15T12:00:00.000000Z",
                updatedAt: "2026-01-15T12:00:00.000000Z"
            ),
            status: true
        )
    }

}

