//
//  DashboardView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel
    
    init(viewModel: DashboardViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        PaddedScrollView(horizontalPadding: 25) {
            VStack(alignment: .center, spacing: 10) {
                Spacer()
            }
        }
    }
}

#Preview {
    DashboardView(viewModel: DashboardViewModel(api: MockApiManager()))
}
