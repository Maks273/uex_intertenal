//
//  TransactionsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import Foundation
import Combine

enum TimelineTransactionInterval: String, CaseIterable {
    case overTime = "Over time"
    case today = "Today"
    case yesterday = "Yesterday"
    case four = "Date range"
}

@MainActor class TransactionsViewModel: ObservableObject {
    @Published var interval: TimelineTransactionInterval = .overTime
    @Published var navigateToDetails: Bool = false
    @Published private(set) var isFilterOpened: Bool = false
    @Published private(set) var loadingState: LoadingState = .idle
    
    var selectedTransaction: Transaction?
    private(set) var transactions: [Transaction] = [
        Transaction(
            id: 1,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Withdrawal"),
            merchantId: 1001,
            uuid: "TX-001",
            transactionType: .init(type: 1, name: "Withdrawal"),
            subtotal: "-1140",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "-1140",
            status: "Success",
            createdAt: "2025-12-02 12:31:00",
            updatedAt: "2025-12-02 12:31:00",
            currency: .init(name: "Tether USD", code: "USDT", symbol: "₮", decimal: 2, logo: "usdt_ic")
        ),
        
        Transaction(
            id: 2,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Exchange To"),
            merchantId: 1001,
            uuid: "TX-002",
            transactionType: .init(type: 1, name: "Exchange To"),
            subtotal: "1140",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "1140",
            status: "Success",
            createdAt: "2025-12-02 12:30:00",
            updatedAt: "2025-12-02 12:30:00",
            currency: .init(name: "Tether USD", code: "USDT", symbol: "₮", decimal: 2, logo: "usdt_ic")
        ),
        
        Transaction(
            id: 3,
            endUserId: 123,
            paymentMethod: .init(type: 2, name: "Exchange From"),
            merchantId: 1001,
            uuid: "TX-003",
            transactionType: .init(type: 1, name: "Exchange From"),
            subtotal: "-1140",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "-1140",
            status: "Success",
            createdAt: "2025-12-02 12:30:00",
            updatedAt: "2025-12-02 12:30:00",
            currency: .init(name: "US Dollar", code: "USD", symbol: "$", decimal: 2, logo: "usd_ic")
        ),
        
        Transaction(
            id: 4,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Request Sent"),
            merchantId: 1001,
            uuid: "TX-004",
            transactionType: .init(type: 1, name: "Request Sent"),
            subtotal: "1140",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "1140",
            status: "Success",
            createdAt: "2025-11-29 10:01:00",
            updatedAt: "2025-11-29 10:01:00",
            currency: .init(name: "US Dollar", code: "USD", symbol: "$", decimal: 2, logo: "usd_ic")
        ),
        
        Transaction(
            id: 5,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Request Sent"),
            merchantId: 1001,
            uuid: "TX-005",
            transactionType: .init(type: 1, name: "Request Sent"),
            subtotal: "1140",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "1140",
            status: "Canceled",
            createdAt: "2025-11-28 23:46:00",
            updatedAt: "2025-11-28 23:46:00",
            currency: .init(name: "US Dollar", code: "USD", symbol: "$", decimal: 2, logo: "usd_ic")
        ),
        
        Transaction(
            id: 6,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Withdrawal"),
            merchantId: 1001,
            uuid: "TX-006",
            transactionType: .init(type: 1, name: "Withdrawal"),
            subtotal: "-779",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "-779",
            status: "Success",
            createdAt: "2025-11-18 11:01:00",
            updatedAt: "2025-11-18 11:01:00",
            currency: .init(name: "Tether USD", code: "USDT", symbol: "₮", decimal: 2, logo: "usdt_ic")
        ),
        
        Transaction(
            id: 7,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Exchange To"),
            merchantId: 1001,
            uuid: "TX-007",
            transactionType: .init(type: 1, name: "Exchange To"),
            subtotal: "779",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "779",
            status: "Success",
            createdAt: "2025-11-18 10:59:00",
            updatedAt: "2025-11-18 10:59:00",
            currency: .init(name: "Tether USD", code: "USDT", symbol: "₮", decimal: 2, logo: "usdt_ic")
        ),
        
        Transaction(
            id: 8,
            endUserId: 123,
            paymentMethod: .init(type: 2, name: "Exchange From"),
            merchantId: 1001,
            uuid: "TX-008",
            transactionType: .init(type: 1, name: "Exchange From"),
            subtotal: "-779",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "-779",
            status: "Success",
            createdAt: "2025-11-18 10:59:00",
            updatedAt: "2025-11-18 10:59:00",
            currency: .init(name: "US Dollar", code: "USD", symbol: "$", decimal: 2, logo: "usd_ic")
        ),
        
        Transaction(
            id: 9,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Request Sent"),
            merchantId: 1001,
            uuid: "TX-009",
            transactionType: .init(type: 1, name: "Request Sent"),
            subtotal: "779",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "779",
            status: "Success",
            createdAt: "2025-11-17 10:31:00",
            updatedAt: "2025-11-17 10:31:00",
            currency: .init(name: "US Dollar", code: "USD", symbol: "$", decimal: 2, logo: "usd_ic")
        ),
        
        Transaction(
            id: 10,
            endUserId: 123,
            paymentMethod: .init(type: 1, name: "Withdrawal"),
            merchantId: 1001,
            uuid: "TX-010",
            transactionType: .init(type: 1, name: "Withdrawal"),
            subtotal: "-1290",
            percentage: "0.0",
            chargePercentage: "0.0",
            chargeFixed: "0.0",
            total: "-1290",
            status: "Success",
            createdAt: "2025-11-04 08:04:00",
            updatedAt: "2025-11-04 08:04:00",
            currency: .init(name: "Tether USD", code: "USDT", symbol: "₮", decimal: 2, logo: "usdt_ic")
        )
    ]
    let api: APIManagerProtocol
    
    init(api: APIManagerProtocol) {
        self.api = api
    }
    
    func toggleFilter() {
        isFilterOpened.toggle()
    }
}
