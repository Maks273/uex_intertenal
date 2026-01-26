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
    private var sanitizedSvg: String {
        var result = whiteSvg
        result = removeTagBlock("pattern", from: result)
        result = removeTagBlock("linearGradient", from: result)
        result = removeTagBlock("radialGradient", from: result)
        result = replaceUrlAttribute("fill", with: "#FFFFFF", in: result)
        result = replaceUrlAttribute("stroke", with: "#FFFFFF", in: result)
        return result
    }

    func makeUIView(context: Context) -> SVGKFastImageView {
        let svgData = Data(sanitizedSvg.utf8)
        let svgImage = SVGKImage(data: svgData)
        return SVGKFastImageView(svgkImage: svgImage)!
    }

    func updateUIView(_ uiView: SVGKFastImageView, context: Context) {
        let svgData = Data(sanitizedSvg.utf8)
        let svgImage = SVGKImage(data: svgData)
        uiView.image = svgImage
    }

    private func removeTagBlock(_ tag: String, from input: String) -> String {
        var result = input
        while let startRange = result.range(of: "<\(tag)") {
            guard let endRange = result.range(of: "</\(tag)>", range: startRange.lowerBound..<result.endIndex) else {
                break
            }
            result.removeSubrange(startRange.lowerBound..<endRange.upperBound)
        }
        return result
    }

    private func replaceUrlAttribute(_ attribute: String, with value: String, in input: String) -> String {
        var result = input
        let pattern = "\(attribute)=\"url(#"
        while let startRange = result.range(of: pattern) {
            guard let endRange = result.range(of: ")\"", range: startRange.upperBound..<result.endIndex) else {
                break
            }
            result.replaceSubrange(startRange.lowerBound..<endRange.upperBound, with: "\(attribute)=\"\(value)\"")
        }
        return result
    }
}
