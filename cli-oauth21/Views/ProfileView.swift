//
//  ProfileView.swift
//  cli-oauth21
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if viewModel.isLoading {
                    ProgressView("Loading profile...")
                } else if let profile = viewModel.profile {
                    // ЗАДАЧА 3: Отображение профиля
                    profileCard(profile)
                    
                    // ЗАДАЧА 3: Таймер срока токена
                    tokenExpiryCard
                } else if let error = viewModel.errorMessage {
                    VStack {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text(error)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.red)
                    }
                }
                
                Spacer()
                
                // ЗАДАЧА 1: Кнопка Logout
                Button(action: {
                    authViewModel.logout()
                }) {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                        Text("Logout")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
            }
            .padding()
            .navigationTitle("Profile")
            .task {
                await viewModel.loadProfile()
            }
        }
    }
    
    @ViewBuilder
    private func profileCard(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading) {
                    Text(profile.name)
                        .font(.title2)
                        .bold()
                    Text("@\(profile.preferred_username)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Divider()
            
            infoRow(label: "User ID", value: profile.sub)
            infoRow(label: "Last Updated", value: profile.lastUpdated.formatted())
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var tokenExpiryCard: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "timer")
                    .foregroundColor(.orange)
                Text("Token expires in:")
                    .font(.headline)
                Spacer()
                Text(authViewModel.timeUntilTokenExpiry)
                    .font(.title3)
                    .monospacedDigit()
                    .foregroundColor(authViewModel.timeUntilTokenExpiry == "Expired" ? .red : .primary)
            }
            
            ProgressView(value: tokenExpiryProgress)
                .progressViewStyle(LinearProgressViewStyle(tint: tokenExpiryColor))
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var tokenExpiryProgress: Double {
        // Рассчитываем прогресс истечения токена
        // TODO: Реализовать расчет
        return 0.5
    }
    
    private var tokenExpiryColor: Color {
        // Меняем цвет в зависимости от оставшегося времени
        if authViewModel.timeUntilTokenExpiry.contains("Expired") {
            return .red
        } else if authViewModel.timeUntilTokenExpiry.hasPrefix("00:") {
            return .orange
        } else {
            return .green
        }
    }
    
    private func infoRow(label: String, value: String) -> some View {
        HStack(alignment: .top) {
            Text(label + ":")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(width: 100, alignment: .leading)
            Text(value)
                .font(.subheadline)
                .textSelection(.enabled)
            Spacer()
        }
    }
}
