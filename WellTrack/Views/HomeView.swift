import SwiftUI

struct HomeView: View {

    @EnvironmentObject var appState: AppState

    var body: some View {

        NavigationView {

            VStack(spacing: 20) {

                // MARK: - STATUS CARD
                statusCard

                // MARK: - QUICK ACTIONS
                VStack(spacing: 12) {

                    NavigationLink(destination: AddDataView()) {
                        HomeButton(
                            title: "Add Data",
                            subtitle: "Screen time, sleep, activity",
                            color: .blue,
                            icon: "plus.circle.fill"
                        )
                    }

                    NavigationLink(destination: ProfileView()) {
                        HomeButton(
                            title: "Profile",
                            subtitle: "View your history",
                            color: .green,
                            icon: "person.circle.fill"
                        )
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Dashboard")
        }
    }

    // MARK: - STATUS CARD

    private var statusCard: some View {

        VStack(alignment: .leading, spacing: 14) {

            Text("Current Status")
                .font(.title3)
                .bold()

            let screen = appState.averageScreenTimeLast7Days()
            let sleep = appState.averageSleepLast7Days()
            let activity = appState.totalActivityLast7Days()

            VStack(alignment: .leading, spacing: 10) {

                // SCREEN
                HStack {
                    Text("Screen Time")
                        .fontWeight(.semibold)

                    Spacer()

                    if let screen {
                        Text("\(screen, specifier: "%.1f") hrs")
                    } else {
                        Text("Missing")
                            .foregroundColor(.red)
                            .bold()
                    }
                }

                // SLEEP
                HStack {
                    Text("Sleep")
                        .fontWeight(.semibold)

                    Spacer()

                    if let sleep {
                        Text("\(sleep, specifier: "%.1f") hrs")
                    } else {
                        Text("Missing")
                            .foregroundColor(.red)
                            .bold()
                    }
                }

                // ACTIVITY
                HStack {
                    Text("Physical Activity")
                        .fontWeight(.semibold)

                    Spacer()

                    if let activity {
                        Text("\(activity, specifier: "%.1f") hrs/week")
                    } else {
                        Text("Missing")
                            .foregroundColor(.red)
                            .bold()
                    }
                }

                Divider()
                    .padding(.vertical, 4)
                
                Button("Sync with Apple Health") {
                    appState.syncHealthData()
                }
                .buttonStyle(.borderedProminent)

                // MARK: - PREDICTION SECTION (WITH INTERPRETED OUTPUT)

                if let prediction = appState.lastPrediction {

                    let interpreted = appState.interpretedPrediction(from: prediction)

                    VStack(alignment: .leading, spacing: 6) {

                        Text("Prediction")
                            .font(.headline)

                        Text(interpreted.label)
                            .font(.title3)
                            .bold()
                            .foregroundColor(interpreted.color)

                        Text("Risk: \(prediction.result.probability, specifier: "%.2f")")
                            .foregroundColor(.secondary)
                    }

                } else {

                    Text("No prediction yet — press refresh to generate")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                // MARK: - REFRESH BUTTON (CALLS API)

                Button {

                    guard let screen = screen,
                          let sleep = sleep,
                          let activity = activity else { return }

                    appState.fetchPrediction(
                        age: Double(appState.user.age ?? 0),
                        screenTime: screen,
                        sleep: sleep,
                        activity: activity,
                        anxious: "no",
                        performance: "stable"
                    )

                } label: {

                    Text("Refresh Prediction")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(screen == nil || sleep == nil || activity == nil ? Color.gray : Color.blue)                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.top, 8)
                .disabled(screen == nil || sleep == nil || activity == nil)

            }
            .font(.subheadline)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
}
