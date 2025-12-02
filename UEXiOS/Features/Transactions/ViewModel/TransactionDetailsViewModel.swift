//
//  TransactionDetailsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import Foundation
import Combine

@MainActor class TransactionDetailsViewModel: ObservableObject {
    
    private(set) var transactionDetails: TransactionDetails? = TransactionDetails(
        id: 1,
        endUserId: 123,
        currencyId: 1,
        paymentMethod: PaymentMethod(type: 1, name: "Withdrawal"),
        merchantId: 1001,
        referenceId: nil,
        uuid: "TX-001",
        transactionType: TransactionType(type: 1, name: "Withdrawal"),
        amount: "1139.00",
        totalFee: "0.00",
        chargePercentage: "0.0",
        chargeFixed: "0.0",
        total: "-1140.00",
        note: nil,
        status: "Success",
        createdAt: "2025-12-02 12:31:00",
        updatedAt: "2025-12-02 12:31:00",
        detail: DetailWrapper(detail: nil),
        userEnd: UserEnd(
            id: 123,
            firstName: "John",
            lastName: "Doe",
            fullName: "John Doe",
            email: "john.doe@example.com"
        ),
        currency: Currency(
            name: "Tether USD",
            code: "USDT",
            symbol: "₮",
            decimal: 2,
            logo: "usdt_ic"
        )
    )
    private let api: APIManagerProtocol
    private let transaction: Transaction
    
    init(api: APIManagerProtocol, transaction: Transaction) {
        self.api = api
        self.transaction = transaction
    }
}
