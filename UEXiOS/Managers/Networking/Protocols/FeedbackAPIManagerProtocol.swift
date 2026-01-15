//
//  FeedbackAPIManagerProtocol.swift
//  UEXiOS
//
//  Created by Maks Paidych on 15.01.2026.
//

import Foundation

protocol FeedbackAPIManagerProtocol {
    func checkFeedback(type: Int) async throws -> DataContainer<FeedbackCheckResponse>
    func addFeedback(request: FeedbackRequest) async throws -> DataContainer<FeedbackResponse>
}

