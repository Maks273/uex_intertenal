//
//  LoadableViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import Foundation

@MainActor
protocol LoadableViewModel: ObservableObject {
    var loadingState: LoadingState { get }
    var errorMessage: String? { get set }
    func load() async
}

extension LoadableViewModel {
    var isLoading: Bool {
        loadingState == .loading
    }
}

