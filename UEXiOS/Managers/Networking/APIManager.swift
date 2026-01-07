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
    
    // MARK: - Private methods
    
    private func validate(_ url: String) throws -> URL {
        guard let url = URL(string: url) else {
            print("API Error: Invalid URL for \(url)")
            throw APIError.invalidURL
        }
        return url
    }
    
    private func createRequest<RequestBody: Encodable, Result: Decodable>(url: String, httpMethod: HTTPMethod, requestBody: RequestBody = ["": ""], resultType: Result.Type, skipRetry: Bool = false) async throws -> Result {
        var currentRetry = 0
        while currentRetry < maxRetries {
            do {
                printRequestDetails(httpMethod: httpMethod, url: url)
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
                    print("API Error: Bad response. Code \(response.getStatusCode()) for \(httpMethod.rawValue) \(url)")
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
                print("API: Success! Code \(response.getStatusCode()) for \(httpMethod.rawValue) \(url)")
                data.printJson()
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
    }
    
    private func deleteDeviceToken() async {
//        if let userId = SessionManager.shared.currentUser?.id, let deviceToken = UserDefaultsManager.deviceToken {
//            do {
//                _ = try await deleteDeviceToken(DeviceTokenRequest(user: userId, token: deviceToken))
//            } catch { }
//        }
    }
}
