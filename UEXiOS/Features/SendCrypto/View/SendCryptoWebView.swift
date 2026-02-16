//
//  SendCryptoWebView.swift
//  UEXiOS
//

import SwiftUI

struct SendCryptoWebView: View {
    let path: String
    @EnvironmentObject var router: Router

    var body: some View {
        AuthWebView(
            title: "Send Crypto",
            path: path,
            additionalQueryItems: [URLQueryItem(name: "allowed_features", value: "send_crypto")]
        )
    }
}

#Preview {
    SendCryptoWebView(path: "token/send/tatumio/seg1/seg2")
        .environmentObject(Router())
}
