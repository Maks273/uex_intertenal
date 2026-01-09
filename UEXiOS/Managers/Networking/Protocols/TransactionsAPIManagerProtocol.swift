//
//  TransactionsAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 09.01.2026.
//

import Foundation

protocol TransactionsAPIManagerProtocol {
    func getTransactions(page: Int, perPage: Int, dateFrom: String?, dateTo: String?, currency: String?, status: String?, type: String?, paymentMethod: String?) async throws -> DataContainer<LaravelPaginationContainer<Transaction>>
    func getTransactionDetails(id: Int) async throws -> DataContainer<TransactionDetails>
    func getTransactionsMetadata() async throws -> DataContainer<TransactionMetadata>
    func downloadTransactionPDF(id: Int) async throws -> Data
}

