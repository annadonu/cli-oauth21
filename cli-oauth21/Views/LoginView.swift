//
//  LoginView.swift
//  cli-oauth21
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var username = ""
    @State private var password = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("OAuth 2.1 Authentication")
                    .font(.title2)
                    .bold()
                
                VStack(spacing: 16) {
                    TextField("Username", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .disabled(viewModel.isLoading)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .disabled(viewModel.isLoading)
                    
                    Button(action: {
                        Task {
                            await viewModel.login(username: username, password: password)
                        }
                    }) {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Sign In")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(username.isEmpty || password.isEmpty || viewModel.isLoading)
                }
                .padding()
                
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
            .navigationTitle("Login")
        }
    }
}

extension AuthViewModel {
    func login(username: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Используем существующий метод authenticate из OAuth21Client
            let oauthClient = OAuth21Client()
            _ = try await oauthClient.authenticate(username: username, password: password)
            
            await MainActor.run {
                isAuthenticated = true
            }
        } catch {
            await MainActor.run {
                errorMessage = handleError(error)
            }
        }
        
        isLoading = false
    }
}
