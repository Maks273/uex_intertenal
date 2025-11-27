//
//  URLResponse+Extension.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation

extension URLResponse {
    func getStatusCode() -> Int {
        if let httpResponse = self as? HTTPURLResponse {
            return httpResponse.statusCode
        }
        return 500
    }
    
    func isStatusCodeValid() -> Bool {
        self.getStatusCode() <= 299
    }
}
