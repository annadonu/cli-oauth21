//
//  TokenResponse.swift
//  cli-oauth21
//

import Foundation

struct TokenResponse: Codable {
    let access_token: String
    let refresh_token: String
    let id_token: String
    let expires_in: Int
    let token_type: String
    let scope: String
    
    // Для парсинга JWT и получения времени истечения
    var accessTokenExpiryDate: Date? {
        let parts = access_token.split(separator: ".")
        guard parts.count == 3 else { return nil }
        
        let payload = String(parts[1])
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        
        let paddedLength = payload.count + (4 - payload.count % 4) % 4
        let padded = payload.padding(toLength: paddedLength, withPad: "=", startingAt: 0)
        
        guard let data = Data(base64Encoded: padded) else { return nil }
        
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let exp = json["exp"] as? TimeInterval else { return nil }
        
        return Date(timeIntervalSince1970: exp)
    }
}
