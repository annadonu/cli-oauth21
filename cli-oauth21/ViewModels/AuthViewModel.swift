//
//  AuthViewModel.swift
//  cli-oauth21
//

import SwiftUI

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var timeUntilTokenExpiry: String = ""
    
    private let oauthClient = OAuth21Client()
    private var tokenExpiryTimer: Timer?
    
    init() {
        print("=== AuthViewModel INIT ===")
        Task {
            print("=== CHECKING EXISTING SESSION STARTED ===")
            await checkExistingSession()
            print("=== CHECKING EXISTING SESSION FINISHED ===")
        }
    }
    
    // ЗАДАЧА 1: Проверка токена при старте (0.5 балла)
    func checkExistingSession() async {
        print("=== CHECKING EXISTING SESSION ===")
        isLoading = true
        defer { isLoading = false }
        
        // Проверяем есть ли токен в Keychain
        guard let accessToken = KeychainHelper.shared.load(for: "access_token") else {
            print("❌ No access token found")
            isAuthenticated = false
            return
        }
        
        print("✅ Access token found: \(accessToken.prefix(20))...")
        
        // Парсим JWT чтобы проверить срок
        let tokenResponse = TokenResponse(
            access_token: accessToken,
            refresh_token: "",
            id_token: "",
            expires_in: 0,
            token_type: "Bearer",
            scope: ""
        )
        
        if let expiryDate = tokenResponse.accessTokenExpiryDate {
            print("📅 Token expires at: \(expiryDate)")
            if expiryDate > Date() {
                print("✅ Token is valid, auto-login successful")
                isAuthenticated = true
                startTokenExpiryTimer(expiryDate: expiryDate)
            } else {
                print("⏰ Token expired, refreshing...")
                await refreshToken()
            }
        } else {
            print("❌ Could not parse token expiry")
            isAuthenticated = false
        }
    }
    
    // ЗАДАЧА 1: Автоматическое обновление токена (1 балл)
    func refreshToken() async {
        isLoading = true
        defer { isLoading = false }
        
        guard let refreshToken = KeychainHelper.shared.load(for: "refresh_token") else {
            isAuthenticated = false
            return
        }
        
        do {
            // TODO: Добавить метод refreshToken в OAuth21Client
            // Пока заглушка
            print("Refreshing token with: \(refreshToken)")
            isAuthenticated = true
        } catch {
            errorMessage = "Failed to refresh token: \(error.localizedDescription)"
            isAuthenticated = false
        }
    }
    
    // ЗАДАЧА 1: Logout (1 балл)
    func logout() {
        // Очищаем Keychain
        KeychainHelper.shared.delete(for: "access_token")
        KeychainHelper.shared.delete(for: "refresh_token")
        
        // Сбрасываем состояние
        isAuthenticated = false
        timeUntilTokenExpiry = ""
        tokenExpiryTimer?.invalidate()
        tokenExpiryTimer = nil
        
        // Вызываем logout из OAuth21Client
        oauthClient.logout()
    }
    
    // ЗАДАЧА 3: Таймер для отображения срока токена
    private func startTokenExpiryTimer(expiryDate: Date) {
        tokenExpiryTimer?.invalidate()
        
        tokenExpiryTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            let timeInterval = expiryDate.timeIntervalSince(Date())
            
            // ИСПРАВЛЕНО: используем DispatchQueue.main.async вместо Task
            DispatchQueue.main.async {
                if timeInterval > 0 {
                    let minutes = Int(timeInterval) / 60
                    let seconds = Int(timeInterval) % 60
                    self.timeUntilTokenExpiry = String(format: "%02d:%02d", minutes, seconds)
                } else {
                    self.timeUntilTokenExpiry = "Expired"
                    // Токен истек - пробуем обновить
                    Task { await self.refreshToken() }
                }
            }
        }
    }
    
    // ЗАДАЧА 4: Обработка ошибок с понятными сообщениями
    func handleError(_ error: Error) -> String {
        switch error {
        case OAuthError.serverError(let message):
            if message.contains("401") || message.contains("unauthorized") {
                return "Session expired. Please log in again."
            } else if message.contains("429") {
                return "Too many attempts. Please wait."
            } else if message.contains("400") {
                return "Invalid request. Check your data."
            } else {
                return "Server error: \(message)"
            }
        case URLError.notConnectedToInternet:
            return "No internet connection."
        default:
            return error.localizedDescription
        }
    }
}
