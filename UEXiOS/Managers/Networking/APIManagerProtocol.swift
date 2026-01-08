//
//  APIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.08.2025.
//

import Foundation

protocol APIManagerProtocol {
    func login(_ model: LoginRequest) async throws -> DataContainer<LoginResponse>
    func logout() async throws -> NoContent
    func getLatestNotifications() async throws -> DataContainer<[NotificationModel]>
    func getLatestModalNotification() async throws -> DataContainer<[NotificationModel]>
    func markNotificationAsRead(id: Int) async throws -> DataContainer<SuccessResponse>
    
    // MARK: - Transactions
    func getTransactions(page: Int, perPage: Int, dateFrom: String?, dateTo: String?, currency: String?, status: String?, type: String?, paymentMethod: String?) async throws -> DataContainer<LaravelPaginationContainer<Transaction>>
    func getTransactionDetails(id: Int) async throws -> DataContainer<TransactionDetails>
    func getTransactionsMetadata() async throws -> DataContainer<TransactionMetadata>
    func downloadTransactionPDF(id: Int) async throws -> Data
}
