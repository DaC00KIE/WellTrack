import SwiftUI


struct ContentView: View {

    // MARK: - Inputs
    @State private var age: Double = 21
    @State private var screenTime: Double = 5
    @State private var sleep: Double = 7
    @State private var physicalActivity: Double = 3

    // Optional categorical inputs
    @State private var anxiousBeforeExams: String = "no"
    @State private var academicPerformanceChange: String = "stable"

    // MARK: - Output
    @State private var resultText: String = "No prediction yet"
    @State private var probability: Double = 0.0

    var body: some View {
        ScrollView {
            VStack(spacing: 25) {

                Text("Stress Prediction Model")
                    .font(.title)
                    .bold()

                // MARK: - Age
                VStack {
                    Text("Age: \(Int(age))")
                    Slider(value: $age, in: 10...60, step: 1)
                }

                // MARK: - Screen Time
                VStack {
                    Text("Screen Time (hrs/day): \(screenTime, specifier: "%.1f")")
                    Slider(value: $screenTime, in: 0...12, step: 0.5)
                }

                // MARK: - Sleep
                VStack {
                    Text("Sleep (hrs): \(sleep, specifier: "%.1f")")
                    Slider(value: $sleep, in: 0...12, step: 0.5)
                }

                // MARK: - Physical Activity
                VStack {
                    Text("Physical Activity (hrs/week): \(physicalActivity, specifier: "%.1f")")
                    Slider(value: $physicalActivity, in: 0...14, step: 0.5)
                }

                // MARK: - Categorical Inputs
                VStack(alignment: .leading) {
                    Text("Anxious Before Exams")

                    Picker("Anxious", selection: $anxiousBeforeExams) {
                        Text("Yes").tag("yes")
                        Text("No").tag("no")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                VStack(alignment: .leading) {
                    Text("Academic Performance Change")

                    Picker("Performance", selection: $academicPerformanceChange) {
                        Text("Improved").tag("improved")
                        Text("Stable").tag("stable")
                        Text("Declined").tag("declined")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                // MARK: - Predict Button
                Button(action: callAPI) {
                    Text("Predict Stress")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                // MARK: - Result
                VStack(spacing: 10) {
                    Text("Result")
                        .font(.headline)

                    Text(resultText)
                        .font(.title3)
                        .foregroundColor(.primary)

                    Text("Probability: \(probability, specifier: "%.2f")")
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .padding()
        }
    }

    // MARK: - API CALL
    func callAPI() {

        let url = URL(string: "http://127.0.0.1:8000/predict")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "age": age,
            "screen_time": screenTime,
            "sleep": sleep,
            "physical_activity": physicalActivity,
            "anxious_before_exams": anxiousBeforeExams,
            "academic_performance_change": academicPerformanceChange
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in

            if let error = error {
                DispatchQueue.main.async {
                    resultText = "Error: \(error.localizedDescription)"
                }
                return
            }

            guard let data = data else { return }

            // 🔥 1. PRINT RAW JSON (THIS IS WHAT YOU NEED)
            if let raw = String(data: data, encoding: .utf8) {
                print("===== RAW API RESPONSE =====")
                print(raw)
                print("============================")
            }

            // 🔥 2. TRY DECODING
            do {
                let decoded = try JSONDecoder().decode(PredictionResponse.self, from: data)

                DispatchQueue.main.async {
                    resultText = decoded.result.label
                    probability = decoded.result.probability
                }

            } catch {
                DispatchQueue.main.async {
                    resultText = "Decoding error"
                }

                print("===== DECODING ERROR =====")
                print(error)
                print("==========================")
            }

        }.resume()
    }
}

#Preview {
    ContentView()
}
