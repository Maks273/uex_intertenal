//
//  SVGView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI
import SVGKit

struct SVGView: UIViewRepresentable {
    let svgString: String
    private var whiteSvg: String {
        return svgString
            .replacingOccurrences(of: "currentColor", with: "#FFFFFF")
            .replacingOccurrences(of: "#000000", with: "#FFFFFF")
            .replacingOccurrences(of: "#000", with: "#FFFFFF")
            .replacingOccurrences(of: "black", with: "#FFFFFF")
            .replacingOccurrences(of: "Black", with: "#FFFFFF")
    }

    func makeUIView(context: Context) -> SVGKFastImageView {
        let svgData = Data(whiteSvg.utf8)
        let svgImage = SVGKImage(data: svgData)
        return SVGKFastImageView(svgkImage: svgImage)!
    }

    func updateUIView(_ uiView: SVGKFastImageView, context: Context) {
        let svgData = Data(whiteSvg.utf8)
        let svgImage = SVGKImage(data: svgData)
        uiView.image = svgImage
    }
}
