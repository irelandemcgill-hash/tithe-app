import SwiftUI

struct SignInView: View {

    @EnvironmentObject var authService: AuthService
    @State private var showEmailForm = false
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var isSignUp = true

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Logo at top
                TitheLogo(size: 36, color: TitheColors.accent)
                    .padding(.top, TitheSpacing.xxl)

                Spacer()

                // Headline
                VStack(spacing: TitheSpacing.md) {
                    Text("Let's make it official.")
                        .font(TitheTypography.headlineLarge)
                        .foregroundColor(TitheColors.primaryText)
                        .multilineTextAlignment(.center)

                    Text("Your focus deserves a name behind it.")
                        .font(TitheTypography.bodyMedium)
                        .foregroundColor(TitheColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                Spacer()
                    .frame(height: TitheSpacing.bottom)

                // Sign in with Apple button
                Button(action: { authService.startSignInWithApple() }) {
                    HStack(spacing: 8) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 18, weight: .medium))
                        Text("Sign in with Apple")
                            .font(TitheTypography.labelLarge)
                    }
                    .foregroundColor(TitheColors.accentForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(TitheColors.accent)
                    .cornerRadius(TitheSpacing.radiusMd)
                }
                .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                // "or sign in with email" toggle
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        showEmailForm.toggle()
                    }
                }) {
                    Text("or sign in with email")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .underline()
                }
                .padding(.top, TitheSpacing.lg)

                // Expandable email/password form
                if showEmailForm {
                    emailForm
                        .transition(.opacity.combined(with: .move(edge: .top)))
                        .padding(.top, TitheSpacing.lg)
                }

                // Error message
                if let errorMsg = authService.errorMessage {
                    Text(errorMsg)
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(.red.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, TitheSpacing.onboardingHorizontal)
                        .padding(.top, TitheSpacing.md)
                }

                Spacer()
            }

            // Loading overlay
            if authService.isLoading {
                Color.black.opacity(0.3).ignoresSafeArea()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: TitheColors.accentForeground))
                    .scaleEffect(1.5)
            }
        }
    }

    // MARK: - Email Form

    private var emailForm: some View {
        VStack(spacing: TitheSpacing.md) {
            // Display name (sign-up only)
            if isSignUp {
                styledTextField(
                    placeholder: "Display name (optional)",
                    text: $displayName
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Email
            styledTextField(
                placeholder: "Email",
                text: $email,
                keyboardType: .emailAddress,
                textContentType: .emailAddress,
                autocapitalization: .never
            )

            // Password
            styledSecureField(
                placeholder: "Password",
                text: $password
            )

            // Submit button
            Button(action: {
                Task {
                    do {
                        if isSignUp {
                            try await authService.signUp(
                                email: email,
                                password: password,
                                displayName: displayName
                            )
                        } else {
                            try await authService.signIn(email: email, password: password)
                        }
                    } catch {
                        // authService.errorMessage is set internally
                    }
                }
            }) {
                Text(isSignUp ? "Sign Up" : "Sign In")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.accent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.clear)
                    .cornerRadius(TitheSpacing.radiusMd)
                    .overlay(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .stroke(TitheColors.accent, lineWidth: 1.5)
                    )
            }
            .padding(.horizontal, TitheSpacing.onboardingHorizontal)

            // Toggle sign-up / sign-in
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isSignUp.toggle()
                }
            }) {
                Text(isSignUp
                     ? "Already have an account? Sign in"
                     : "Need an account? Sign up")
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
            }
        }
        .padding(.horizontal, TitheSpacing.onboardingHorizontal)
    }

    // MARK: - Field Helpers

    private func styledTextField(
        placeholder: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType = .default,
        textContentType: UITextContentType? = nil,
        autocapitalization: TextInputAutocapitalization = .sentences
    ) -> some View {
        TextField(placeholder, text: text)
            .font(TitheTypography.bodyMedium)
            .foregroundColor(TitheColors.primaryText)
            .keyboardType(keyboardType)
            .textContentType(textContentType)
            .textInputAutocapitalization(autocapitalization)
            .padding()
            .background(TitheColors.surface)
            .cornerRadius(TitheSpacing.radiusSm)
            .overlay(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                    .stroke(TitheColors.border, lineWidth: 1)
            )
    }

    private func styledSecureField(
        placeholder: String,
        text: Binding<String>
    ) -> some View {
        SecureField(placeholder, text: text)
            .font(TitheTypography.bodyMedium)
            .foregroundColor(TitheColors.primaryText)
            .textContentType(.password)
            .padding()
            .background(TitheColors.surface)
            .cornerRadius(TitheSpacing.radiusSm)
            .overlay(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                    .stroke(TitheColors.border, lineWidth: 1)
            )
    }
}

#Preview {
    SignInView()
        .preferredColorScheme(.dark)
}
