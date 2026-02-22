//
//  APIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 07.08.2025.
//

import Foundation

/// Main API Manager Protocol that combines all API protocols
protocol APIManagerProtocol: AnyObject, Sendable,
                              AuthAPIManagerProtocol,
                              NotificationsAPIManagerProtocol,
                              TransactionsAPIManagerProtocol,
                              BalancesAPIManagerProtocol,
                              ExchangeAPIManagerProtocol,
                              FeedbackAPIManagerProtocol,
                              HoldsAPIManagerProtocol,
                              WithdrawalAPIManagerProtocol,
                              DepositAPIManagerProtocol,
                              AccountAPIManagerProtocol,
                              KycAPIManagerProtocol {
}
