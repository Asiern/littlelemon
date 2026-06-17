//
//  Onboarding.swift
//  Little Lemon
//
//  Created by Asier Nuñez on 16/06/2026.
//

let kFirstName = "first name key"
let kLastName = "last name key"
let kEmail = "email key"
let kIsLoggedIn = "kIsLoggedIn"

import SwiftUI

private let primaryGreen  = Color(red: 0x49/255, green: 0x5E/255, blue: 0x57/255)
private let primaryYellow = Color(red: 0xF4/255, green: 0xCE/255, blue: 0x14/255)
private let highlightRed  = Color(red: 0xEE/255, green: 0x99/255, blue: 0x72/255)
private let darkText      = Color(red: 0x33/255, green: 0x33/255, blue: 0x33/255)

struct Onboarding: View {
    @State private var firstName = ""
    @State private var lastName  = ""
    @State private var email     = ""
    @State private var isLoggedIn = false
    @State private var showError  = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Spacer()
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 40)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)

                    // Hero banner
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Little Lemon")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(primaryYellow)
                        Text("Chicago")
                            .font(.title2)
                            .foregroundColor(.white)
                        Text("We are a family owned Mediterranean restaurant, focused on traditional recipes served with a modern twist.")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(primaryGreen)

                    // Form
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Personal information")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(darkText)
                            .padding(.top, 8)

                        fieldGroup(label: "First name", text: $firstName)
                        fieldGroup(label: "Last name",  text: $lastName)
                        fieldGroup(label: "Email",      text: $email, keyboard: .emailAddress)

                        if showError {
                            Text("Please fill in all fields.")
                                .font(.footnote)
                                .foregroundColor(highlightRed)
                        }

                        Button(action: register) {
                            Text("Register")
                                .font(.headline)
                                .foregroundColor(darkText)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(primaryYellow)
                                .cornerRadius(12)
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $isLoggedIn) {
                Home()
            }
            .onAppear {
                if UserDefaults.standard.bool(forKey: kIsLoggedIn) {
                    isLoggedIn = true
                }
            }
        }
    }

    @ViewBuilder
    private func fieldGroup(label: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(Color(red: 0x71/255, green: 0x80/255, blue: 0x7B/255))
                .textCase(.uppercase)
            TextField(label, text: text)
                .keyboardType(keyboard)
                .autocapitalization(keyboard == .emailAddress ? .none : .words)
                .padding(12)
                .background(Color(UIColor.systemGray6))
                .cornerRadius(8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(UIColor.systemGray4), lineWidth: 1))
        }
    }

    private func register() {
        guard !firstName.isEmpty, !lastName.isEmpty, !email.isEmpty else {
            showError = true
            return
        }
        UserDefaults.standard.set(firstName, forKey: kFirstName)
        UserDefaults.standard.set(lastName,  forKey: kLastName)
        UserDefaults.standard.set(email,     forKey: kEmail)
        UserDefaults.standard.set(true,      forKey: kIsLoggedIn)
        isLoggedIn = true
    }
}

#Preview {
    Onboarding()
}
