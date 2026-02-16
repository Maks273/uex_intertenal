//
//  SendCryptoWebView.swift
//  UEXiOS
//

import SwiftUI

struct SendCryptoWebView: View {
    let path: String
    @EnvironmentObject var router: Router

    var body: some View {
        AuthWebView(title: "Send Crypto", path: path)
    }
}

#Preview {
    SendCryptoWebView(path: "token/send/tatumio/seg1/seg2")
        .environmentObject(Router())
}
