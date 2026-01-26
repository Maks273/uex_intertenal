//
//  APIManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 06.08.2025.
//

import Foundation

struct NoContent: Decodable { }


final class APIManager: APIManagerProtocol {
    private var baseUrl: String {
        return Constants.environment == .DEBUG ? "https://api.stage-copr-qtech.site/api/" : "https://api.uex.us/api/"
    }
    private let timeInterval = 15.0
    private let jsonDecoder = JSONDecoder()
    private let jsonEncoder = JSONEncoder()
    private var session: URLSession
    private let maxRetries = 3
    
    init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = TimeInterval(timeInterval)
        configuration.timeoutIntervalForResource = TimeInterval(timeInterval)
        session = URLSession(configuration: configuration)
        jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
        jsonEncoder.keyEncodingStrategy = .convertToSnakeCase
    }
    
    // MARK: - Auth
    
//    func registerUser(_ request: RegisterUserRequest) async throws -> DataContainer<UserResponse> {
//        let endpoint = baseUrl + "user/register/"
//        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<UserResponse>.self)
//    }
    
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse> {
        let endpoint = baseUrl + "authentication/login"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: model, resultType: DataContainer<LoginResponse>.self)
    }
    
    func refreshAccessToken() async throws -> DataContainer<AccessTokenResponse>? {
        guard let refreshToken = KeychainManager.shared.getRefreshToken() else { return nil }
        let endpoint = baseUrl + "user/token/refresh/"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: ["request": refreshToken], resultType: DataContainer<AccessTokenResponse>?.self)
    }
    
    func logout() async throws -> NoContent {
        let endpoint = baseUrl + "authentication/logout"
        return try await createRequest(url: endpoint, httpMethod: .POST, resultType: NoContent.self, skipRetry: true)
    }
    
    // MARK: - Notifications
    
    func getLatestNotifications() async throws -> DataContainer<[NotificationModel]> {
        let endpoint = baseUrl + "notifications/latest"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[NotificationModel]>.self)
    }
    
    func getLatestModalNotification() async throws -> DataContainer<[NotificationModel]> {
        let endpoint = baseUrl + "notifications/latest/only-modal"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[NotificationModel]>.self)
    }
    
    func markNotificationAsRead(id: Int) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + "notifications/mark-as-read/\(id)"
        return try await createRequest(url: endpoint, httpMethod: .POST, resultType: DataContainer<SuccessResponse>.self)
    }
    
    // MARK: - Transactions
    
    func getTransactions(page: Int, perPage: Int, dateFrom: String?, dateTo: String?, currency: String?, status: String?, type: String?, paymentMethod: String?) async throws -> DataContainer<LaravelPaginationContainer<Transaction>> {
        var endpoint = baseUrl + "transactions?page=\(page)&per_page=\(perPage)"
        if let dateFrom = dateFrom {
            endpoint += "&filter[date_from]=\(dateFrom)"
        }
        if let dateTo = dateTo {
            endpoint += "&filter[date_to]=\(dateTo)"
        }
        if let currency = currency {
            endpoint += "&filter[currency]=\(currency)"
        }
        if let status = status {
            endpoint += "&filter[status]=\(status)"
        }
        if let type = type {
            endpoint += "&filter[type]=\(type)"
        }
        if let paymentMethod = paymentMethod {
            endpoint += "&filter[payment_method]=\(paymentMethod)"
        }
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<LaravelPaginationContainer<Transaction>>.self)
    }
    
    func getTransactionDetails(id: Int) async throws -> DataContainer<TransactionDetails> {
        let endpoint = baseUrl + "transactions/by-id/\(id)"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<TransactionDetails>.self)
    }
    
    func getTransactionsMetadata() async throws -> DataContainer<TransactionMetadata> {
        let endpoint = baseUrl + "transactions/metadata"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<TransactionMetadata>.self)
    }
    
    func downloadTransactionPDF(id: Int) async throws -> Data {
        // Use the correct endpoint format: /v2/transactions/{id}/pdf
        // Note: PDF endpoint uses stage-copr-qtech.site (not api.stage-copr-qtech.site)
        let baseWebUrl = Constants.environment == .DEBUG 
            ? "https://stage-copr-qtech.site" 
            : "https://uex.us"
        
        let baseApiUrl = Constants.environment == .DEBUG 
            ? "https://api.stage-copr-qtech.site" 
            : "https://api.uex.us"
        
        // Try v2 endpoint first (as shown in web URL - uses web URL, not API URL)
        let endpoints = [
            "\(baseWebUrl)/v2/transactions/\(id)/pdf",
            "\(baseApiUrl)/v2/transactions/\(id)/pdf",
            baseUrl + "transactions/by-id/\(id)/pdf",
            baseUrl + "transactions/\(id)/pdf"
        ]
        
        var lastError: Error?
        
        for endpoint in endpoints {
            do {
                print("APIManager: Trying PDF endpoint: \(endpoint)")
                let validatedURL = try validate(endpoint)
                var request = createRequest(url: validatedURL, httpMethod: .GET)
                // Add Accept header to request PDF, not HTML
                request.setValue("application/pdf", forHTTPHeaderField: "Accept")
                let (data, response) = try await session.data(for: request)
                
                // Check Content-Type to ensure we got PDF, not HTML
                if let httpResponse = response as? HTTPURLResponse {
                    let contentType = httpResponse.value(forHTTPHeaderField: "Content-Type") ?? ""
                    print("APIManager: Content-Type: \(contentType)")
                    
                    // Check if response is actually PDF
                    let dataPrefix = String(data: data.prefix(4), encoding: .ascii) ?? ""
                    if dataPrefix.hasPrefix("%PDF") {
                        print("APIManager: Successfully downloaded PDF from \(endpoint) (valid PDF header)")
                        return data
                    } else if dataPrefix.hasPrefix("<!DO") || contentType.contains("text/html") {
                        print("APIManager: Endpoint \(endpoint) returned HTML instead of PDF, trying next endpoint")
                        lastError = APIError.badResponse(statusCode: httpResponse.statusCode, data: data)
                        continue
                    } else if contentType.contains("application/json") || dataPrefix.hasPrefix("{") || dataPrefix.hasPrefix("[") {
                        print("APIManager: Endpoint \(endpoint) returned JSON instead of PDF, trying next endpoint")
                        lastError = APIError.badResponse(statusCode: httpResponse.statusCode, data: data)
                        continue
                    }
                }
                
                if response.isStatusCodeValid() {
                    print("APIManager: Successfully downloaded PDF from \(endpoint)")
                    return data
                } else {
                    let statusCode = response.getStatusCode()
                    print("APIManager: PDF endpoint \(endpoint) returned status code \(statusCode)")
                    lastError = APIError.badResponse(statusCode: statusCode, data: data)
                    // Continue to next endpoint if 404
                    if statusCode == 404 {
                        continue
                    } else {
                        throw lastError!
                    }
                }
            } catch {
                print("APIManager: Error with PDF endpoint \(endpoint): \(error)")
                lastError = error
                // Continue to next endpoint
                continue
            }
        }
        
        // If all endpoints failed, throw the last error
        throw lastError ?? APIError.badResponse(statusCode: 404, data: nil)
    }

    // MARK: - Withdrawals (Fiat)

    func getFiatWithdrawalPaymentMethods() async throws -> DataContainer<[WithdrawalPaymentMethodResponse]> {
        let endpoint = baseUrl + "withdrawal/fiat/payment-methods"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[WithdrawalPaymentMethodResponse]>.self)
    }
    
    func getWithdrawalLimitsDay() async throws -> DataContainer<WithdrawalLimitsDayResponse> {
        let endpoint = baseUrl + "withdrawal/limits/day"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<WithdrawalLimitsDayResponse>.self)
    }
    
    func getWithdrawalLimits() async throws -> DataContainer<WithdrawalLimitsResponse> {
        let endpoint = baseUrl + "withdrawal/limits"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<WithdrawalLimitsResponse>.self)
    }
    
    func getCountries() async throws -> DataContainer<[CountryResponse]> {
        let endpoint = baseUrl + "countries/all"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[CountryResponse]>.self)
    }

    func getWithdrawalSettings() async throws -> DataContainer<[WithdrawalSettingResponse]> {
        let endpoint = baseUrl + "withdrawal/setting/get-all"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[WithdrawalSettingResponse]>.self)
    }

    func createWithdrawalSetting(_ request: CreateWithdrawalSettingRequest) async throws -> DataContainer<WithdrawalSettingResponse> {
        let endpoint = baseUrl + "withdrawal/setting/create"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<WithdrawalSettingResponse>.self)
    }

    func updateWithdrawalSetting(_ request: UpdateWithdrawalSettingRequest) async throws -> DataContainer<WithdrawalSettingResponse> {
        let endpoint = baseUrl + "withdrawal/setting/update"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<WithdrawalSettingResponse>.self)
    }

    func deleteWithdrawalSetting(_ request: DeleteWithdrawalSettingRequest) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + "withdrawal/setting/delete"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<SuccessResponse>.self)
    }

    func getAllowedWithdrawalCurrencies(_ request: AllowWithdrawalCurrenciesRequest) async throws -> DataContainer<[CurrencyDetail]> {
        let endpoints = [
            "withdrawal/fiat/allow-currencies",
            "withdrawal/fiat/allowed-currencies",
            "withdrawal/fiat/allow-currency",
            "withdrawal/fiat/allow-currencies-payment-method"
        ]
        
        for path in endpoints {
            do {
                let endpoint = baseUrl + path
                return try await createRequest(
                    url: endpoint,
                    httpMethod: .POST,
                    requestBody: request,
                    resultType: DataContainer<[CurrencyDetail]>.self,
                    logErrors: false
                )
            } catch let error as APIError {
                if error.statusCode == 404 {
                    continue
                }
                throw error
            }
        }
        
        throw APIError.badResponse(statusCode: 404)
    }

    func checkFiatWithdrawalLimit(_ request: CheckFiatWithdrawalLimitRequest) async throws -> DataContainer<FiatWithdrawalLimitResponse> {
        let endpoint = baseUrl + "withdrawal/fiat/check-limit"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<FiatWithdrawalLimitResponse>.self)
    }

    func createFiatWithdrawal(_ request: CreateFiatWithdrawalRequest) async throws -> DataContainer<FiatWithdrawalCreateResponse> {
        let endpoint = baseUrl + "withdrawal/fiat/create"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<FiatWithdrawalCreateResponse>.self)
    }
    
    // MARK: - Balances & Wallets
    
    func getBalances() async throws -> DataContainer<[BalanceResponse]> {
        let endpoint = baseUrl + "balances"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[BalanceResponse]>.self)
    }
    
    func getCurrencies() async throws -> DataContainer<[CurrencyDetail]> {
        let endpoint = baseUrl + "currencies"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[CurrencyDetail]>.self)
    }
    
    func getOrCreateWallet(currencyId: Int) async throws -> DataContainer<WalletResponse> {
        let endpoint = baseUrl + "wallets/get"
        let requestBody = ["currency_id": currencyId]
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: requestBody, resultType: DataContainer<WalletResponse>.self)
    }
    
    func getBalanceHistory(interval: String) async throws -> DataContainer<[BalanceHistoryPointResponse]> {
        let endpoint = baseUrl + "balances/history?interval=\(interval)"
        return try await createRequest(
            url: endpoint,
            httpMethod: .GET,
            resultType: DataContainer<[BalanceHistoryPointResponse]>.self
        )
    }
    
    func getUexHolds() async throws -> UexHoldsResponse {
        let endpoint = baseUrl + "holds/type"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: UexHoldsResponse.self)
    }

    // MARK: - Exchange
    
    func getExchangeCurrencies() async throws -> DataContainer<[ExchangeCurrency]> {
        let endpoint = baseUrl + "exchanges/currencies"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[ExchangeCurrency]>.self)
    }
    
    func getExchangeRate(request: ExchangeRateRequest) async throws -> DataContainer<ExchangeRateResponse> {
        let endpoint = baseUrl + "exchanges/v2/rate"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<ExchangeRateResponse>.self)
    }
    
    func createExchange(request: CreateExchangeRequest) async throws -> DataContainer<CreateExchangeResponse> {
        let endpoint = baseUrl + "exchanges/create"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<CreateExchangeResponse>.self)
    }

    // MARK: - Feedback
    
    func checkFeedback(type: Int) async throws -> DataContainer<FeedbackCheckResponse> {
        let endpoint = baseUrl + "feedback/check/\(type)"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<FeedbackCheckResponse>.self)
    }
    
    func addFeedback(request: FeedbackRequest) async throws -> DataContainer<FeedbackResponse> {
        let endpoint = baseUrl + "feedback/add"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<FeedbackResponse>.self)
    }
    
    // MARK: - Private methods
    
    private func validate(_ url: String) throws -> URL {
        guard let url = URL(string: url) else {
            print("API Error: Invalid URL for \(url)")
            throw APIError.invalidURL
        }
        return url
    }
    
    private func createRequest<RequestBody: Encodable, Result: Decodable>(
        url: String,
        httpMethod: HTTPMethod,
        requestBody: RequestBody = ["": ""],
        resultType: Result.Type,
        skipRetry: Bool = false,
        logErrors: Bool = true
    ) async throws -> Result {
        var currentRetry = 0
        while currentRetry < maxRetries {
            do {
                if logErrors {
                    printRequestDetails(httpMethod: httpMethod, url: url)
                }
                let validatedURL = try validate(url)
                let request = createRequest(url: validatedURL, httpMethod: httpMethod)
                let (data, response): (Data, URLResponse)
                if requestBody as? [String: String] != ["": ""] {
                    var postData: Data
                    do {
                        postData = try jsonEncoder.encode(requestBody)
                        postData.printJson()
                    } catch {
                        print("API Error: Encoding error for POST \(url)")
                        throw APIError.cannotEncode
                    }
                    (data, response) = try await session.upload(for: request, from: postData)
                } else {
                    (data, response) = try await session.data(for: request)
                }
                guard response.isStatusCodeValid() else {
                    if logErrors {
                        print("API Error: Bad response. Code \(response.getStatusCode()) for \(httpMethod.rawValue) \(url)")
                        
                        // Log error details for debugging
                        if !data.isEmpty {
                            print("Error response data:")
                            data.printJson()
                        }
                    }
                    
                    if response.getStatusCode() == 401 && !skipRetry {
                        print("Retrying due to 401 Unauthorized...")
                        if let response = try await refreshAccessToken()?.data, currentRetry < maxRetries - 1 {
                            KeychainManager.shared.setAccessToken(response.access)
                            try await Task.sleep(nanoseconds: 2)
                            currentRetry += 1
                            continue
                        } else {
                            await forceLogout()
                        }
                    }
                    throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
                }
                if logErrors {
                    print("API: Success! Code \(response.getStatusCode()) for \(httpMethod.rawValue) \(url)")
                    data.printJson()
                }
                if response.getStatusCode() == 204 {
                    return NoContent() as! Result
                }
                let result = try jsonDecoder.decode(Result.self, from: data)
                return result
            } catch {
                print("API Error: \(error.localizedDescription)")
                throw error
            }
        }
        throw APIError.badResponse(statusCode: 401)
    }
    
    private func printRequestDetails(httpMethod: HTTPMethod, url: String) {
        print("-------------------------------------------------------------------------------------")
        print("API: \(httpMethod.rawValue) \(url)")
        print("-------------------------------------------------------------------------------------")
    }
    
    private func createRequest(url: URL, httpMethod: HTTPMethod, includeToken: Bool = true) -> URLRequest {
        var urlRequest = URLRequest(url: url)
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.addValue("application/json", forHTTPHeaderField: "Accept")
        urlRequest.httpMethod = httpMethod.rawValue
        if let token = KeychainManager.shared.getAccessToken(), !url.absoluteString.contains("refresh_token"), includeToken {
            debugPrint("Attaching access token!")
            debugPrint(token)
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return urlRequest
    }
    
    private func forceLogout() async {
        await deleteDeviceToken()
        KeychainManager.shared.logout()
        // Post notification to trigger navigation to launch screen
        await MainActor.run {
            NotificationCenter.default.post(name: .forceLogout, object: nil)
        }
    }
    
    private func deleteDeviceToken() async {
//        if let userId = SessionManager.shared.currentUser?.id, let deviceToken = UserDefaultsManager.deviceToken {
//            do {
//                _ = try await deleteDeviceToken(DeviceTokenRequest(user: userId, token: deviceToken))
//            } catch { }
//        }
    }
}
