import SwiftUI

struct SubscriptionView: View {
    let plan: SubscriptionPlan
    @State private var showPaymentAlert = false
    @State private var showCancelAlert = false

    private let proBenefits = [
        "AI-powered swing analysis with frame-by-frame breakdown",
        "Unlimited video storage and cloud sync",
        "Advanced performance metrics and trends",
        "Priority access to new features",
        "Custom training plans from AI coach",
        "Export detailed reports and posters",
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Current Plan Card
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Current Plan")
                                .font(.aceBody(13))
                                .foregroundColor(.aceSecondary)
                            Text(plan.tier.rawValue.uppercased())
                                .font(.aceDisplay(28))
                                .foregroundColor(.acePrimary)
                        }
                        Spacer()
                        Text(plan.status.rawValue.capitalized)
                            .font(.aceMono(12, weight: .bold))
                            .foregroundColor(.aceSuccess)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.aceSuccess.opacity(0.15))
                            .clipShape(Capsule())
                    }

                    Divider().background(Color.aceSurface)

                    // Billing Details
                    VStack(spacing: 10) {
                        HStack {
                            Text("Price")
                                .font(.aceBody(14))
                                .foregroundColor(.aceSecondary)
                            Spacer()
                            Text("$\(plan.price, specifier: "%.2f") / \(plan.billingCycle.rawValue)")
                                .font(.aceMono(15, weight: .semibold))
                                .foregroundColor(.acePrimary)
                        }

                        HStack {
                            Text("Next Billing")
                                .font(.aceBody(14))
                                .foregroundColor(.aceSecondary)
                            Spacer()
                            Text(plan.nextBillingDate)
                                .font(.aceMono(14))
                                .foregroundColor(.acePrimary)
                        }

                        HStack {
                            Text("Payment Method")
                                .font(.aceBody(14))
                                .foregroundColor(.aceSecondary)
                            Spacer()
                            HStack(spacing: 6) {
                                Image(systemName: plan.paymentMethod.type == .card ? "creditcard" : "apple.logo")
                                    .foregroundColor(.aceSecondary)
                                Text("···· \(plan.paymentMethod.last4)")
                                    .font(.aceMono(14))
                                    .foregroundColor(.acePrimary)
                            }
                        }
                    }
                }
                .padding(16)
                .aceCard()
                .padding(.horizontal)

                // Action Buttons
                VStack(spacing: 10) {
                    Button {
                        showPaymentAlert = true
                    } label: {
                        Text("Update Payment Method")
                            .font(.aceBody(15, weight: .semibold))
                            .foregroundColor(.aceBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.aceAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button {
                        showCancelAlert = true
                    } label: {
                        Text("Cancel Plan")
                            .font(.aceBody(15, weight: .medium))
                            .foregroundColor(.aceSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.aceSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal)

                // Pro Benefits
                VStack(alignment: .leading, spacing: 12) {
                    Text("Pro Benefits")
                        .font(.aceDisplay(20))
                        .foregroundColor(.acePrimary)

                    ForEach(proBenefits, id: \.self) { benefit in
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.acePremium)
                                .frame(width: 24, height: 24)
                                .background(Color.acePremium.opacity(0.1))
                                .clipShape(Circle())

                            Text(benefit)
                                .font(.aceBody(14))
                                .foregroundColor(.acePrimary)
                        }
                    }
                }
                .padding(16)
                .aceCard()
                .padding(.horizontal)

                // Alert
                HStack(spacing: 10) {
                    Image(systemName: "info.circle")
                        .foregroundColor(.aceAccent)
                    Text("Cancellation takes effect at the end of your current billing cycle")
                        .font(.aceBody(13))
                        .foregroundColor(.aceAccent)
                }
                .padding(12)
                .background(Color.aceAccent.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
            }
            .padding(.bottom, 40)
        }
        .background(Color.aceBase)
        .navigationTitle("Subscription")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Update Payment", isPresented: $showPaymentAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Payment method update will be available when the billing system is connected.")
        }
        .alert("Cancel Subscription", isPresented: $showCancelAlert) {
            Button("Keep Plan", role: .cancel) {}
            Button("Cancel Plan", role: .destructive) {}
        } message: {
            Text("Are you sure you want to cancel your Pro plan? You'll lose access to premium features at the end of your current billing cycle.")
        }
    }
}
