//
//  APIManager.swift
//  UEXiOS
//
//  Created by Maks Paidych on 06.08.2025.
//

import Foundation

struct NoContent: Decodable { }


final class APIManager: APIManagerProtocol {
    private var baseUrl: String { EnvironmentConfig.apiBaseURLWithPath }
    private var baseUrlWeb: String { EnvironmentConfig.webBaseURLWithPath }
    private let timeInterval = 15.0
    private let jsonDecoder = JSONDecoder()
    private let jsonEncoder = JSONEncoder()
    private let camelCaseEncoder: JSONEncoder = {
        let enc = JSONEncoder()
        enc.keyEncodingStrategy = .useDefaultKeys
        return enc
    }()
    private var session: URLSession
    private let maxRetries = 3
    private let refreshCoordinator = RefreshCoordinator()
    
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
        return try await createRequest(
            url: endpoint,
            httpMethod: .POST,
            requestBody: model,
            resultType: DataContainer<LoginResponse>.self,
            skipRetry: true,
            includeToken: false
        )
    }
    
    private func refreshAccessTokenBundle() async throws -> RefreshTokenResponse? {
        guard let refreshToken = KeychainManager.shared.getRefreshToken(), !refreshToken.isEmpty else { return nil }
        let endpoint = baseUrl + "authentication/refresh"
        let request = RefreshTokenRequest(refreshToken: refreshToken)
        let container = try await createRequest(
            url: endpoint,
            httpMethod: .POST,
            requestBody: request,
            resultType: DataContainer<RefreshTokenResponse>.self,
            skipRetry: true,
            includeToken: false
        )
        return container.data
    }
    
    func logout() async throws -> NoContent {
        let endpoint = baseUrl + "authentication/logout"
        return try await createRequest(url: endpoint, httpMethod: .POST, resultType: NoContent.self, skipRetry: true)
    }

    func registerDeviceToken(_ deviceToken: String) async throws -> NoContent {
        let endpoint = baseUrl + "device-tokens/register"
        let request = DeviceTokenRegisterRequest(device_token: deviceToken, platform: "ios")
        return try await createRequest(
            url: endpoint,
            httpMethod: .POST,
            requestBody: request,
            resultType: NoContent.self
        )
    }

    func removeDeviceToken(_ deviceToken: String) async throws -> NoContent {
        let endpoint = baseUrl + "device-tokens/remove"
        let request = DeviceTokenRemoveRequest(device_token: deviceToken)
        return try await createRequest(
            url: endpoint,
            httpMethod: .POST,
            requestBody: request,
            resultType: NoContent.self,
            skipRetry: true
        )
    }

    func checkRegistrationEmail(_ email: String) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrlWeb + "v2/registration"
        let request = RegistrationEmailCheckRequest(email: email)
        return try await createRequest(
            url: endpoint,
            httpMethod: .POST,
            requestBody: request,
            resultType: DataContainer<SuccessResponse>.self,
            includeToken: false
        )
    }

    func register(_ request: RegistrationRequest) async throws -> RegistrationResponse {
        let endpoint = baseUrlWeb + "v2/registration"
        return try await createRequest(
            url: endpoint,
            httpMethod: .POST,
            requestBody: request,
            resultType: RegistrationResponse.self,
            includeToken: false,
            bodyEncoder: camelCaseEncoder
        )
    }

    func resetPassword(email: String) async throws -> OptionalDataContainer<NoContent> {
        let endpoint = baseUrl + "authentication/forgot-password"
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let validatedURL = try validate(endpoint)
        var urlRequest = createRequest(url: validatedURL, httpMethod: .POST, includeToken: false)
        let body = ["email": email]
        urlRequest.httpBody = try jsonEncoder.encode(body)
        if let bodyData = urlRequest.httpBody, !bodyData.isEmpty {
            bodyData.printJson()
        }
        let (data, response) = try await session.data(for: urlRequest)
        guard response.isStatusCodeValid() else {
            print("API Error: Bad response. Code \(response.getStatusCode()) for POST \(endpoint)")
            if !data.isEmpty {
                print("Error response data:")
                data.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
        }
        print("API: Success! Code \(response.getStatusCode()) for POST \(endpoint)")
        if !data.isEmpty {
            data.printJson()
        }
        do {
            return try jsonDecoder.decode(OptionalDataContainer<NoContent>.self, from: data)
        } catch {
            if let statusResponse = try? jsonDecoder.decode(StatusMessageResponse.self, from: data) {
                return OptionalDataContainer(
                    data: nil,
                    code: response.getStatusCode(),
                    message: statusResponse.message
                )
            }
            throw error
        }
    }

    func verifyTwoFactorCode(_ request: TwoFactorVerifyRequest) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + "2fa/verify"
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let validatedURL = try validate(endpoint)
        var urlRequest: URLRequest
        if !request.token.isEmpty {
            urlRequest = createRequest(url: validatedURL, httpMethod: .POST, includeToken: false)
            urlRequest.setValue("Bearer \(request.token)", forHTTPHeaderField: "Authorization")
        } else {
            urlRequest = createRequest(url: validatedURL, httpMethod: .POST, includeToken: true)
        }
        let body = ["one_time_password": request.oneTimePassword]
        urlRequest.httpBody = try jsonEncoder.encode(body)
        if let bodyData = urlRequest.httpBody, !bodyData.isEmpty {
            bodyData.printJson()
        }
        let (data, response) = try await session.data(for: urlRequest)
        guard response.isStatusCodeValid() else {
            print("API Error: Bad response. Code \(response.getStatusCode()) for POST \(endpoint)")
            if !data.isEmpty {
                print("Error response data:")
                data.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
        }
        print("API: Success! Code \(response.getStatusCode()) for POST \(endpoint)")
        if !data.isEmpty {
            data.printJson()
        }
        do {
            return try jsonDecoder.decode(DataContainer<SuccessResponse>.self, from: data)
        } catch {
            if let statusResponse = try? jsonDecoder.decode(StatusMessageResponse.self, from: data) {
                return DataContainer(
                    data: SuccessResponse(message: statusResponse.message),
                    status: statusResponse.status
                )
            }
            throw error
        }
    }

    func disableTwoFactor(_ request: TwoFactorCodeRequest) async throws -> DataContainer<SuccessResponse> {
        try await postTwoFactorToggle(path: "2fa/disabled", request: request)
    }

    func enableTwoFactor(_ request: TwoFactorCodeRequest) async throws -> DataContainer<SuccessResponse> {
        try await postTwoFactorToggle(path: "2fa/enabled", request: request)
    }
    
    private func postTwoFactorToggle(
        path: String,
        request: TwoFactorCodeRequest
    ) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + path
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let validatedURL = try validate(endpoint)

        var urlRequest = createRequest(url: validatedURL, httpMethod: .POST)
        urlRequest.httpBody = try jsonEncoder.encode(request)
        if let body = urlRequest.httpBody, !body.isEmpty {
            body.printJson()
        }

        let (data, response) = try await session.data(for: urlRequest)
        guard response.isStatusCodeValid() else {
            if !data.isEmpty {
                data.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
        }

        if !data.isEmpty {
            print("API: Success! Code \(response.getStatusCode()) for POST \(endpoint)")
            data.printJson()
        }

        if let decoded = try? jsonDecoder.decode(DataContainer<SuccessResponse>.self, from: data) {
            return decoded
        }
        if let statusResponse = try? jsonDecoder.decode(StatusMessageResponse.self, from: data) {
            return DataContainer(data: SuccessResponse(message: statusResponse.message), status: statusResponse.status)
        }
        if let successResponse = try? jsonDecoder.decode(SuccessMessageResponse.self, from: data) {
            return DataContainer(data: SuccessResponse(message: successResponse.message), status: successResponse.success)
        }
        throw APIError.cannotDecode
    }

    func generateTwoFactorSecret() async throws -> DataContainer<TwoFactorSecretResponse> {
        let endpoint = baseUrl + "2fa/generate-secret"
        return try await createRequest(url: endpoint, httpMethod: .POST, resultType: DataContainer<TwoFactorSecretResponse>.self)
    }

    func toggleTwoFactorTransactions(_ request: TwoFactorTransactionRequest) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrlWeb + "2fa/transaction"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<SuccessResponse>.self)
    }

    func fetchUserData(token: String) async throws -> UserResponse {
        let endpoint = baseUrl + "users"
        printRequestDetails(httpMethod: .GET, url: endpoint)
        let validatedURL = try validate(endpoint)
        var request = createRequest(url: validatedURL, httpMethod: .GET, includeToken: false)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await session.data(for: request)
        guard response.isStatusCodeValid() else {
            if !data.isEmpty {
                data.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
        }
        if !data.isEmpty {
            print("API: Success! Code \(response.getStatusCode()) for GET \(endpoint)")
            data.printJson()
        }
        let decoded = try jsonDecoder.decode(DataContainer<UserResponse>.self, from: data)
        return decoded.data
    }
    
    func getUser() async throws -> DataContainer<UserResponse> {
        let endpoint = baseUrl + "users"
        return try await createRequest(
            url: endpoint,
            httpMethod: .GET,
            resultType: DataContainer<UserResponse>.self
        )
    }
    
    func uploadProfileImage(_ data: Data, fileName: String, mimeType: String) async throws -> UploadProfileImageResult {
        let endpoint = baseUrl + "profile/upload-profile-image"
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let url = try validate(endpoint)

        var request = createRequest(url: url, httpMethod: .POST)

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try createMultipartBody(
            data: data,
            boundary: boundary,
            fileName: fileName,
            fieldName: "avatar",
            mimeType: mimeType
        )

        let (responseData, response) = try await session.data(for: request)
        guard response.isStatusCodeValid() else {
            if !responseData.isEmpty {
                responseData.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: responseData)
        }

        if !responseData.isEmpty {
            print("API: Success! Code \(response.getStatusCode()) for POST \(endpoint)")
            responseData.printJson()
        }

        struct UploadPayload: Decodable {
            let message: String
            let picture: String?
            let pictureThumb: String?

            enum CodingKeys: String, CodingKey {
                case message
                case picture
                case pictureThumb = "picture_thumb"
            }
        }

        // Prefer decoding the most explicit shape first.
        if let result = try? jsonDecoder.decode(UploadProfileImageResult.self, from: responseData) {
            return result
        }

        // Sometimes the API wraps payload under `data`.
        if let container = try? jsonDecoder.decode(DataContainer<UploadPayload>.self, from: responseData) {
            return UploadProfileImageResult(
                status: container.status,
                message: container.data.message,
                data: UploadProfileImageData(picture: container.data.picture, pictureThumb: container.data.pictureThumb)
            )
        }

        // Backward compatibility with other success wrappers.
        if let container = try? jsonDecoder.decode(DataContainer<SuccessResponse>.self, from: responseData) {
            return UploadProfileImageResult(status: container.status, message: container.data.message, data: nil)
        }

        // Fallback for `{ status: true, message: "..." }`
        if let statusResponse = try? jsonDecoder.decode(StatusMessageResponse.self, from: responseData) {
            return UploadProfileImageResult(status: statusResponse.status, message: statusResponse.message, data: nil)
        }

        throw APIError.cannotDecode
    }


    private func utf8Data(_ string: String) throws -> Data {
        guard let data = string.data(using: .utf8) else { throw APIError.cannotEncode }
        return data
    }

    private func createMultipartBody(
        data: Data,
        boundary: String,
        fileName: String,
        fieldName: String,
        mimeType: String
    ) throws -> Data {
        var body = Data()
        let lineBreak = "\r\n"
        body.append(try utf8Data("--\(boundary)\(lineBreak)"))
        body.append(try utf8Data("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(fileName)\"\(lineBreak)"))
        body.append(try utf8Data("Content-Type: \(mimeType)\(lineBreak + lineBreak)"))
        body.append(data)
        body.append(try utf8Data(lineBreak))
        body.append(try utf8Data("--\(boundary)--\(lineBreak)"))
        return body
    }

    private func createMultipartBody(
        fields: [String: String],
        file: KycUploadFile,
        boundary: String,
        fileFieldName: String
    ) throws -> Data {
        var body = Data()
        let lineBreak = "\r\n"
        for (key, value) in fields {
            body.append(try utf8Data("--\(boundary)\(lineBreak)"))
            body.append(try utf8Data("Content-Disposition: form-data; name=\"\(key)\"\(lineBreak + lineBreak)"))
            body.append(try utf8Data("\(value)\(lineBreak)"))
        }
        body.append(try utf8Data("--\(boundary)\(lineBreak)"))
        body.append(try utf8Data("Content-Disposition: form-data; name=\"\(fileFieldName)\"; filename=\"\(file.fileName)\"\(lineBreak)"))
        body.append(try utf8Data("Content-Type: \(file.mimeType)\(lineBreak + lineBreak)"))
        body.append(file.data)
        body.append(try utf8Data(lineBreak))
        body.append(try utf8Data("--\(boundary)--\(lineBreak)"))
        return body
    }

    // MARK: - Account

    func updatePersonalInformation(_ request: UpdatePersonalInformationRequest) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + "profile/update-personal-information"
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let validatedURL = try validate(endpoint)

        var urlRequest = createRequest(url: validatedURL, httpMethod: .POST)
        urlRequest.httpBody = try jsonEncoder.encode(request)

        if let body = urlRequest.httpBody, !body.isEmpty {
            body.printJson()
        }

        let (data, response) = try await session.data(for: urlRequest)
        guard response.isStatusCodeValid() else {
            if !data.isEmpty {
                data.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
        }

        if !data.isEmpty {
            print("API: Success! Code \(response.getStatusCode()) for POST \(endpoint)")
            data.printJson()
        }

        do {
            return try jsonDecoder.decode(DataContainer<SuccessResponse>.self, from: data)
        } catch {
            // Fallback for `{ status: true, message: "..." }`
            if let statusResponse = try? jsonDecoder.decode(StatusMessageResponse.self, from: data) {
                return DataContainer(
                    data: SuccessResponse(message: statusResponse.message),
                    status: statusResponse.status
                )
            }
            throw error
        }
    }

    func updateAddress(_ request: UpdateAddressRequest) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + "profile/update-address"
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let validatedURL = try validate(endpoint)

        var urlRequest = createRequest(url: validatedURL, httpMethod: .POST)
        urlRequest.httpBody = try jsonEncoder.encode(request)

        if let body = urlRequest.httpBody, !body.isEmpty {
            body.printJson()
        }

        let (data, response) = try await session.data(for: urlRequest)
        guard response.isStatusCodeValid() else {
            if !data.isEmpty {
                data.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
        }

        if !data.isEmpty {
            print("API: Success! Code \(response.getStatusCode()) for POST \(endpoint)")
            data.printJson()
        }

        // This endpoint may return either DataContainer or `{ status, message }`.
        do {
            return try jsonDecoder.decode(DataContainer<SuccessResponse>.self, from: data)
        } catch {
            if let statusResponse = try? jsonDecoder.decode(StatusMessageResponse.self, from: data) {
                return DataContainer(
                    data: SuccessResponse(message: statusResponse.message),
                    status: statusResponse.status
                )
            }
            throw error
        }
    }

    func changePassword(_ request: ChangePasswordRequest) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + "profile/change-password"
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let validatedURL = try validate(endpoint)
        var urlRequest = createRequest(url: validatedURL, httpMethod: .POST)
        urlRequest.httpBody = try jsonEncoder.encode(request)
        if let body = urlRequest.httpBody, !body.isEmpty {
            body.printJson()
        }

        let (data, response) = try await session.data(for: urlRequest)
        guard response.isStatusCodeValid() else {
            if !data.isEmpty {
                data.printJson()
            }
            throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
        }

        if !data.isEmpty {
            data.printJson()
        }

        do {
            return try jsonDecoder.decode(DataContainer<SuccessResponse>.self, from: data)
        } catch {
            if let statusResponse = try? jsonDecoder.decode(StatusMessageResponse.self, from: data) {
                return DataContainer(
                    data: SuccessResponse(message: statusResponse.message),
                    status: statusResponse.status
                )
            }
            throw error
        }
    }

    // MARK: - KYC

    func getAllKycDocuments() async throws -> DataContainer<[KycDocumentResponse]> {
        let endpoint = baseUrl + "doc/get-all-docs"
        printRequestDetails(httpMethod: .GET, url: endpoint)
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DataContainer<[KycDocumentResponse]>.self)
    }

    func storeKycDocument(_ request: KycDocumentStoreRequest, file: KycUploadFile) async throws -> DataContainer<SuccessResponse> {
        let endpoint = baseUrl + "doc/store"
        printRequestDetails(httpMethod: .POST, url: endpoint)
        let url = try validate(endpoint)

        struct KycErrorEnvelope: Decodable {
            let status: Bool?
            let message: String?
            let code: Int?
        }

        func performUpload(fields: [String: String]) async throws -> (Data, URLResponse) {
            var urlRequest = createRequest(url: url, httpMethod: .POST)
            let boundary = "Boundary-\(UUID().uuidString)"
            urlRequest.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
            urlRequest.httpBody = try createMultipartBody(fields: fields, file: file, boundary: boundary, fileFieldName: "file")
            return try await session.data(for: urlRequest)
        }

        let vt = request.verificationType.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        func buildFields(verificationType: String, includeEmptyIdentityKeys: Bool) -> [String: String] {
            var fields: [String: String] = ["verification_type": verificationType]
            if includeEmptyIdentityKeys {
                fields["identity_type"] = request.identityType ?? ""
                fields["identity_number"] = request.identityNumber ?? ""
            } else {
                if let identityType = request.identityType, !identityType.isEmpty { fields["identity_type"] = identityType }
                if let identityNumber = request.identityNumber, !identityNumber.isEmpty { fields["identity_number"] = identityNumber }
            }
            return fields
        }

        func decodeSuccess(from data: Data) -> DataContainer<SuccessResponse>? {
            if let container = try? jsonDecoder.decode(DataContainer<SuccessResponse>.self, from: data) {
                return container
            }
            if let statusMessage = try? jsonDecoder.decode(StatusMessageResponse.self, from: data) {
                return DataContainer(data: SuccessResponse(message: statusMessage.message), status: statusMessage.status)
            }
            if let successMessage = try? jsonDecoder.decode(SuccessMessageResponse.self, from: data) {
                return DataContainer(data: SuccessResponse(message: successMessage.message), status: successMessage.success)
            }
            return nil
        }

        func tryOnce(fields: [String: String]) async throws -> DataContainer<SuccessResponse> {
#if DEBUG
            let dbgVt = fields["verification_type"] ?? ""
            let dbgIdentityType = fields["identity_type"] ?? ""
            let dbgIdentityNumber = fields["identity_number"] ?? ""
            debugPrint("KYC API doc/store -> verification_type=\(dbgVt) identity_type=\(dbgIdentityType) identity_number=\(dbgIdentityNumber) file=\(file.fileName) mime=\(file.mimeType) size=\(file.data.count)B")
#endif

            let (data, response) = try await performUpload(fields: fields)
            guard response.isStatusCodeValid() else {
                if !data.isEmpty { data.printJson() }
                throw APIError.badResponse(statusCode: response.getStatusCode(), data: data)
            }
            if !data.isEmpty {
                print("API: Success! Code \(response.getStatusCode()) for POST \(endpoint)")
                data.printJson()
            }
            return decodeSuccess(from: data)
                ?? DataContainer(data: SuccessResponse(message: "Your file successfully uploaded"), status: true)
        }

        // For identity: keep it strict (single attempt).
        // For address: backend is unstable and may expect a slightly different "verification_type" string
        // or may crash on empty vs missing fields. We try several safe shapes.
        if vt != "address" {
            return try await tryOnce(fields: buildFields(verificationType: request.verificationType, includeEmptyIdentityKeys: false))
        }

        // We tested additional variants and backend responds with:
        // `verification_type: The selected verification type is invalid.`
        // So the only accepted value is `"address"`.
        let addressTypeCandidates: [String] = [request.verificationType]

        func shouldRetry(_ error: Error) -> Bool {
            guard let apiError = error as? APIError,
                  case let .badResponse(statusCode, errorData) = apiError,
                  let data = errorData else {
                return false
            }
            // Retry only on server/validation style failures.
            guard statusCode >= 400 else { return false }
            if let envelope = try? jsonDecoder.decode(KycErrorEnvelope.self, from: data) {
                let msg = (envelope.message ?? "").lowercased()
                if msg.contains("validation") { return true }
                if msg.contains("identity_type") || msg.contains("identity_number") { return true }
                if msg.contains("internal server error") { return true }
                // We've seen backend return random "code" values for this crash.
                if envelope.code != nil { return true }
            } else {
                // If we can't decode the envelope but it's 5xx, allow retry.
                if statusCode >= 500 { return true }
            }
            return false
        }

        var lastError: Error?
        for verificationType in addressTypeCandidates {
            let primary = buildFields(verificationType: verificationType, includeEmptyIdentityKeys: false)
            do {
                return try await tryOnce(fields: primary)
            } catch {
                lastError = error
                if !shouldRetry(error) { throw error }
            }

            let fallback = buildFields(verificationType: verificationType, includeEmptyIdentityKeys: true)
            do {
                return try await tryOnce(fields: fallback)
            } catch {
                lastError = error
                if !shouldRetry(error) { throw error }
            }
        }

        throw lastError ?? APIError.badResponse(statusCode: 500, data: nil)
    }

    func getSumSubAccessToken() async throws -> DataContainer<SumSubAccessTokenResponse> {
        let endpoint = baseUrl + "sumsub/access-token"
        return try await createRequest(url: endpoint, httpMethod: .POST, resultType: DataContainer<SumSubAccessTokenResponse>.self)
    }

    func getSumSubLimitedVolume() async throws -> SumSubLimitedVolumeResponse {
        let endpoint = baseUrl + "sumsub/get-limited-volume"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: SumSubLimitedVolumeResponse.self)
    }

    func getSumSubRejectedStatus() async throws -> SumSubRejectedStatusResponse {
        let endpoint = baseUrl + "sumsub/rejected-status"
        return try await createRequest(url: endpoint, httpMethod: .POST, resultType: SumSubRejectedStatusResponse.self)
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
        // Try v2 endpoint first (web host), then API host
        let endpoints = [
            "\(EnvironmentConfig.webBaseURL)/v2/transactions/\(id)/pdf",
            "\(EnvironmentConfig.apiBaseURL)/v2/transactions/\(id)/pdf",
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
        let endpoint = baseUrl + "withdrawal/fiat/allow-currencies-payment-method"
        return try await createRequest(
            url: endpoint,
            httpMethod: .POST,
            requestBody: request,
            resultType: DataContainer<[CurrencyDetail]>.self
        )
    }

    func checkFiatWithdrawalLimit(_ request: CheckFiatWithdrawalLimitRequest) async throws -> DataContainer<FiatWithdrawalLimitResponse> {
        let endpoint = baseUrl + "withdrawal/fiat/check-limit"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<FiatWithdrawalLimitResponse>.self)
    }

    func createFiatWithdrawal(_ request: CreateFiatWithdrawalRequest) async throws -> DataContainer<FiatWithdrawalCreateResponse> {
        let endpoint = baseUrl + "withdrawal/fiat/create"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<FiatWithdrawalCreateResponse>.self)
    }

    func sendWithdrawalEmailCode(withdrawalsSettingId: Int, address: String) async throws -> DataContainer<SendEmailCodeResponse> {
        let endpoint = baseUrl + "email-code/send"
        let request = SendEmailCodeRequest(type: "fiat", withdrawalsSettingId: withdrawalsSettingId, address: address)
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DataContainer<SendEmailCodeResponse>.self)
    }

    func getCryptoAvailableBalance(currencyId: Int) async throws -> CryptoAvailableBalanceResponse {
        let endpoint = baseUrl + "withdrawal/crypto/available-balance?currency_id=\(currencyId)"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: CryptoAvailableBalanceResponse.self)
    }

    func checkCryptoWithdrawalLimit(_ request: CheckCryptoWithdrawalLimitRequest) async throws -> CheckCryptoWithdrawalLimitResponse {
        let endpoint = baseUrl + "withdrawal/crypto/check-limit"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: CheckCryptoWithdrawalLimitResponse.self)
    }

    func createCryptoWithdrawal(_ request: CreateCryptoWithdrawalRequest) async throws -> CreateCryptoWithdrawalResponse {
        let endpoint = baseUrl + "withdrawal/crypto/create"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: CreateCryptoWithdrawalResponse.self)
    }

    // MARK: - Deposit (v3)

    func getDepositInit() async throws -> DepositInitResponse {
        let endpoint = baseUrlWeb + "v3/deposit/init"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DepositInitResponse.self)
    }

    func getDepositPaymentMethods(currencyId: Int) async throws -> DepositPaymentMethodsResponse {
        let endpoint = baseUrlWeb + "v3/deposit/payment-methods"
        let request = DepositPaymentMethodsRequest(currencyId: currencyId)
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DepositPaymentMethodsResponse.self)
    }

    func getDepositWireTransferTypes() async throws -> DepositWireTransferTypesResponse {
        let endpoint = baseUrlWeb + "v3/deposit/wire-transfer-types"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: DepositWireTransferTypesResponse.self)
    }

    func getDepositFeesLimit(request: DepositFeesLimitRequest) async throws -> DepositFeesLimitResponse {
        let endpoint = baseUrlWeb + "v3/deposit/fees-limit"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DepositFeesLimitResponse.self)
    }

    func getDepositConfirmUrl(request: DepositConfirmUrlRequest) async throws -> DepositConfirmUrlResponse {
        let endpoint = baseUrlWeb + "v3/deposit/confirm-url"
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: DepositConfirmUrlResponse.self)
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

    func getUexHolds(currencyId: Int) async throws -> UexHoldsResponse {
        let endpoint = baseUrl + "holds?currency_id=\(currencyId)"
        return try await createRequest(url: endpoint, httpMethod: .GET, resultType: UexHoldsResponse.self)
    }

    func getCurrencyChangeByInterval(currencyId: Int, interval: String) async throws -> CurrencyChangeByIntervalResponse {
        let endpoint = baseUrl + "courses/currency-change-by-interval"
        let request = CurrencyChangeByIntervalRequest(currencyId: currencyId, interval: interval)
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: CurrencyChangeByIntervalResponse.self)
    }

    func getCoinmarketcapInfo(currencyId: Int) async throws -> CoinmarketcapInfoResponse {
        let endpoint = baseUrl + "external/coinmarketcap/info-by-currency"
        let request = CoinmarketcapInfoRequest(currencyId: currencyId)
        return try await createRequest(url: endpoint, httpMethod: .POST, requestBody: request, resultType: CoinmarketcapInfoResponse.self)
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
        logErrors: Bool = true,
        includeToken: Bool = true,
        bodyEncoder: JSONEncoder? = nil
    ) async throws -> Result {
        var currentRetry = 0
        while currentRetry < maxRetries {
            do {
                if logErrors {
                    printRequestDetails(httpMethod: httpMethod, url: url)
                }
                let validatedURL = try validate(url)
                let request = createRequest(url: validatedURL, httpMethod: httpMethod, includeToken: includeToken)
                let (data, response): (Data, URLResponse)
                if requestBody as? [String: String] != ["": ""] {
                    var postData: Data
                    let encoder = bodyEncoder ?? jsonEncoder
                    do {
                        postData = try encoder.encode(requestBody)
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
                        if currentRetry < maxRetries - 1,
                           let refreshed = try await refreshCoordinator.refresh(
                               perform: { [weak self] in
                               guard let self else { return nil }
                               return try await self.refreshAccessTokenBundle()
                               }
                           ) {
                            KeychainManager.shared.setAccessToken(refreshed.accessToken)
                            if let newRefresh = refreshed.refreshToken, !newRefresh.isEmpty {
                                KeychainManager.shared.setRefreshToken(newRefresh)
                            }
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
                    guard Result.self == NoContent.self else {
                        throw APIError.cannotDecode
                    }
                    return NoContent() as! Result
                }
                let result = try jsonDecoder.decode(Result.self, from: data)
                return result
            } catch is CancellationError {
                // Task cancellation is expected during navigation; keep logs clean.
                throw CancellationError()
            } catch let urlError as URLError where urlError.code == .cancelled {
                throw urlError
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
        if includeToken, let token = KeychainManager.shared.getAccessToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            print("APIManager: \(token)")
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

    private func urlEncodedBody(_ parameters: [String: String]) -> Data? {
        guard !parameters.isEmpty else { return nil }
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._* ")
        let encoded = parameters.map { key, value in
            let encodedKey = key
                .addingPercentEncoding(withAllowedCharacters: allowed)?
                .replacingOccurrences(of: " ", with: "+") ?? key
            let encodedValue = value
                .addingPercentEncoding(withAllowedCharacters: allowed)?
                .replacingOccurrences(of: " ", with: "+") ?? value
            return "\(encodedKey)=\(encodedValue)"
        }
        .joined(separator: "&")
        return encoded.data(using: .utf8)
    }
    
    private func deleteDeviceToken() async {
        guard let token = PushNotificationManager.shared.deviceTokenString else { return }
        do {
            _ = try await removeDeviceToken(token)
        } catch {
            print("API: Failed to remove device token: \(error.localizedDescription)")
        }
    }
}

private actor RefreshCoordinator {
    private var task: Task<RefreshTokenResponse?, Error>?

    func refresh(
        perform: @Sendable @escaping () async throws -> RefreshTokenResponse?
    ) async throws -> RefreshTokenResponse? {
        if let task {
            return try await task.value
        }
        let t = Task { try await perform() }
        task = t
        defer { task = nil }
        let value = try await t.value
        return value
    }
}
