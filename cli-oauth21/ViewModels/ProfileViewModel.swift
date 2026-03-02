//
//  ProfileViewModel.swift
//  cli-oauth21
//

import SwiftUI

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var profile: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let oauthClient = OAuth21Client()
    
    // ЗАДАЧА 3: Загрузка профиля из /userinfo
    func loadProfile() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let userInfo = try await oauthClient.fetchUserInfo()
            
            // Конвертируем [String: Any] в UserProfile
            if let sub = userInfo["sub"] as? String,
               let name = userInfo["name"] as? String,
               let preferredUsername = userInfo["preferred_username"] as? String,
               let updatedAt = userInfo["updated_at"] as? Int {
                
                self.profile = UserProfile(
                    sub: sub,
                    name: name,
                    preferred_username: preferredUsername,
                    updated_at: updatedAt
                )
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // ЗАДАЧА 3: Парсинг JWT для получения времени истечения
    func getTokenExpiryDate() -> Date? {
        guard let accessToken = KeychainHelper.shared.load(for: "access_token") else {
            return nil
        }
        
        let tokenResponse = TokenResponse(
            access_token: accessToken,
            refresh_token: "",
            id_token: "",
            expires_in: 0,
            token_type: "Bearer",
            scope: ""
        )
        
        return tokenResponse.accessTokenExpiryDate
    }
}
