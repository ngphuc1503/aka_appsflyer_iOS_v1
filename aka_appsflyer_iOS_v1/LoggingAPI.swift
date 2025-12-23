import Foundation

func sendLogToGoogleSheet(method: String = "", data: Any) {
    guard let url = URL(string: "https://script.google.com/macros/s/AKfycbzJemoezlizKvCUTQxMxizjGrPwGfm8XNRPlr0Y-JMsQbm9oAru9tM8LbyJgWD3Q9PG/exec") else {
        print("❌ Invalid URL")
        return
    }
    
    let timestamp = ISO8601DateFormatter().string(from: Date())

    let payload: [String: Any] = [
        "method": method,
        "data": data,
        "timestamp": timestamp
    ]

    guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
        print("❌ Failed to serialize JSON")
        return
    }

    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = jsonData

    let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
        if let error = error {
            print("❌ [LogAPI] Request error: \(error.localizedDescription)")
            return
        }

        if let httpResponse = response as? HTTPURLResponse {
//            print("📡 [LogAPI] Status code: \(httpResponse.statusCode)")
        }

        if let data = data, let text = String(data: data, encoding: .utf8) {
//            print("✅ [LogAPI] Response: \(text)")
        } else {
//            print("⚠️ [LogAPI] Empty response")
        }
    }

    task.resume()
}
