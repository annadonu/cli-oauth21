//
//  UserProfile.swift
//  cli-oauth21
//

import Foundation

struct UserProfile: Codable {
    let sub: String           // User ID
    let name: String          // Username
    let preferred_username: String
    let updated_at: Int
    
    var lastUpdated: Date {
        Date(timeIntervalSince1970: TimeInterval(updated_at))
    }
}
