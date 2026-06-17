//
//  UserProfile.swift
//  Little Lemon
//
//  Created by Asier Nuñez on 17/06/2026.
//

import SwiftUI

private let profileGreen  = Color(red: 0x49/255, green: 0x5E/255, blue: 0x57/255)
private let profileYellow = Color(red: 0xF4/255, green: 0xCE/255, blue: 0x14/255)
private let profileSalmon = Color(red: 0xEE/255, green: 0x99/255, blue: 0x72/255)
private let profileDark   = Color(red: 0x33/255, green: 0x33/255, blue: 0x33/255)
private let profileGray   = Color(red: 0x71/255, green: 0x80/255, blue: 0x7B/255)

struct UserProfile: View {
    @Environment(\.presentationMode) var presentation

    @State private var firstName: String
    @State private var lastName:  String
    @State private var email:     String

    init() {
        _firstName = State(initialValue: UserDefaults.standard.string(forKey: kFirstName) ?? "")
        _lastName  = State(initialValue: UserDefaults.standard.string(forKey: kLastName)  ?? "")
        _email     = State(initialValue: UserDefaults.standard.string(forKey: kEmail)     ?? "")
    }

    var body: some View {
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
                    Button(action: logout) {
                        Text("Logout")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(profileSalmon)
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)

                // Avatar
                VStack(spacing: 8) {
                    Image("profile-image-placeholder")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(profileGreen, lineWidth: 3))
                        .shadow(radius: 4)

                    Text("\(firstName) \(lastName)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(profileDark)
                }
                .padding(.vertical, 24)

                Divider()
                    .padding(.horizontal)

                // Personal information form
                VStack(alignment: .leading, spacing: 20) {
                    Text("Personal information")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(profileDark)
                        .padding(.top, 8)

                    profileField(label: "First name", text: $firstName)
                    profileField(label: "Last name",  text: $lastName)
                    profileField(label: "Email",      text: $email, keyboard: .emailAddress)

                    Button(action: saveChanges) {
                        Text("Save changes")
                            .font(.headline)
                            .foregroundColor(profileDark)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(profileYellow)
                            .cornerRadius(12)
                    }
                    .padding(.top, 8)

                    Button(action: logout) {
                        Text("Log out")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(profileSalmon)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }

    @ViewBuilder
    private func profileField(label: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(profileGray)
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

    private func saveChanges() {
        UserDefaults.standard.set(firstName, forKey: kFirstName)
        UserDefaults.standard.set(lastName,  forKey: kLastName)
        UserDefaults.standard.set(email,     forKey: kEmail)
    }

    private func logout() {
        UserDefaults.standard.set(false, forKey: kIsLoggedIn)
        presentation.wrappedValue.dismiss()
    }
}

#Preview {
    UserProfile()
}
