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

        let screen = appState.averageScreenTimeLast7Days()
        let sleep = appState.averageSleepLast7Days()
        let activity = appState.totalActivityLast7Days()

        return VStack(alignment: .leading, spacing: 14) {

            Text("Current Status")
                .font(.title3)
                .bold()

            // MARK: - METRICS
            VStack(spacing: 10) {
                metricRow(title: "Screen Time", value: screen, unit: "hrs")
                metricRow(title: "Sleep", value: sleep, unit: "hrs avg/night")
                metricRow(title: "Physical Activity", value: activity, unit: "hrs/week")
            }

            Divider().padding(.vertical, 4)

            // MARK: - HEALTH SYNC
            healthSyncSection

            // MARK: - PREDICTION
            predictionSection

            // MARK: - REFRESH BUTTON
            refreshButton(screen: screen, sleep: sleep, activity: activity)
        }
        .font(.subheadline)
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

    // MARK: - HEALTH SYNC SECTION

    private var healthSyncSection: some View {

        VStack(alignment: .leading, spacing: 10) {

            // Sync button
            Button {
                appState.syncHealthData()
            } label: {
                HStack(spacing: 8) {
                    if appState.isSyncing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "heart.fill")
                    }
                    Text(appState.isSyncing ? "Syncing..." : "Sync with Apple Health")
                        .bold()
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(appState.isSyncing)

            // Sync result notification
            if let result = appState.syncResult {
                syncResultView(result: result)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .animation(.easeInOut(duration: 0.3), value: appState.syncResult != nil)
            }
        }
    }

    // MARK: - SYNC RESULT VIEW

    private func syncResultView(result: SyncResult) -> some View {

        VStack(alignment: .leading, spacing: 6) {

            // Sleep row
            syncDataRow(
                icon: "moon.fill",
                label: "Sleep (last 7 days)",
                value: result.sleepHours,
                unit: "hrs avg/night",
                isNew: result.sleepIsNew
            )

            // Activity row
            syncDataRow(
                icon: "figure.run",
                label: "Physical Activity (last 7 days)",
                value: result.activityHours,
                unit: "hrs total",
                isNew: result.activityIsNew
            )
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.tertiarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        )
    }

    private func syncDataRow(
        icon: String,
        label: String,
        value: Double?,
        unit: String,
        isNew: Bool
    ) -> some View {

        HStack(spacing: 8) {

            Image(systemName: icon)
                .foregroundColor(value != nil ? .blue : .gray)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)

                if let value {
                    HStack(spacing: 4) {
                        Text("\(value, specifier: "%.1f") \(unit)")
                            .foregroundColor(.secondary)

                        if isNew {
                            Text("NEW")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.green)
                                .cornerRadius(4)
                        } else {
                            Text("Already up to date")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                } else {
                    Text("No data found in Apple Health")
                        .foregroundColor(.orange)
                }
            }
        }
    }

    // MARK: - METRIC ROW

    private func metricRow(title: String, value: Double?, unit: String) -> some View {

        HStack {
            Text(title)
                .fontWeight(.semibold)

            Spacer()

            if let value {
                Text("\(value, specifier: "%.1f") \(unit)")
            } else {
                Text("Missing")
                    .foregroundColor(.red)
                    .bold()
            }
        }
    }

    // MARK: - PREDICTION SECTION

    private var predictionSection: some View {

        Group {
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
        }
    }

    // MARK: - REFRESH BUTTON

    private func refreshButton(
        screen: Double?,
        sleep: Double?,
        activity: Double?
    ) -> some View {

        Button {

            guard let screen,
                  let sleep,
                  let activity else { return }

            appState.fetchPrediction(
                age: Double(appState.user.age ?? 0),
                screenTime: screen,
                sleep: sleep,
                activity: activity,
                gender: appState.user.gender ?? "Male",
                anxious: "No",
                performance: "Same"
            )

        } label: {

            Text("Refresh Prediction")
                .bold()
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    screen == nil || sleep == nil || activity == nil
                    ? Color.gray
                    : Color.blue
                )
                .foregroundColor(.white)
                .cornerRadius(12)
        }
        .padding(.top, 8)
        .disabled(screen == nil || sleep == nil || activity == nil)
    }
}

// MARK: - PREVIEW

#Preview {
    let state = AppState(name: "Gavin", age: 21, gender: "Male", profile: .balanced)

    HomeView()
        .environmentObject(state)
}
