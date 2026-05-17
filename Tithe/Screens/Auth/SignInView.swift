import SwiftUI

struct SignInView: View {

    @EnvironmentObject var authService: AuthService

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

}

#Preview {
    SignInView()
        .preferredColorScheme(.dark)
}
