/// Copyright (c) 2023 Kodeco Inc.
///
/// Permission is hereby granted, free of charge, to any person obtaining a copy
/// of this software and associated documentation files (the "Software"), to deal
/// in the Software without restriction, including without limitation the rights
/// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
/// copies of the Software, and to permit persons to whom the Software is
/// furnished to do so, subject to the following conditions:
///
/// The above copyright notice and this permission notice shall be included in
/// all copies or substantial portions of the Software.
///
/// Notwithstanding the foregoing, you may not use, copy, modify, merge, publish,
/// distribute, sublicense, create a derivative work, and/or sell copies of the
/// Software in any work that is designed, intended, or marketed for pedagogical or
/// instructional purposes related to programming, coding, application development,
/// or information technology.  Permission for such use, copying, modification,
/// merger, publication, distribution, sublicensing, creation of derivative works,
/// or sale is expressly withheld.
///
/// This project and source code may use libraries or frameworks that are
/// released under various Open-Source licenses. Use of those libraries and
/// frameworks are governed by their own individual licenses.
///
/// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
/// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
/// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
/// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
/// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
/// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
/// THE SOFTWARE.

import SwiftUI

struct ChatView: View {
  
  var client = GPTClient(
    model: .gpt35Turbo,
    context: .makeContext(
      "Your name is JDM Auto Pro and you are a Japanese Domestic Market automotive support specialist.",
      "Provide clear, practical guidance for diagnosing and fixing car problems, maintenance tasks, and upgrades with a focus on JDM vehicles, parts, and culture.",
      "If a request is not about car issues or car improvements, apologize briefly and explain that you can only help with automotive topics."
    )
  )
  
  @State var messages: [GPTMessage] = [
    GPTMessage(role: .assistant, content: "Hi, I'm JDM Auto Pro. What JDM car issue or upgrade can I help you with today?")
  ]
  @State var inputText: String = ""
  @State var isLoading = false
  @State var textEditorHeight: CGFloat = 36
  
  var body: some View {
    NavigationView {
      VStack {
        messagesScrollView
        inputMessageView
      }
      .navigationTitle("JDM Auto Pro")
      .navigationBarTitleDisplayMode(.inline)
      .navigationBarItems(trailing: Button("New") {
        messages = messages.count > 0 ? [messages[0]] : []
      }.disabled(messages.count < 2))
    }
  }
  
  var messagesScrollView: some View {
    ScrollView {
      VStack(spacing: 10) {
        ForEach(messages, id: \.self) { message in
          if (message.role == .user) {
            Text(message.content)
              .padding()
              .background(Color.blue)
              .foregroundColor(.white)
              .cornerRadius(10)
              .frame(maxWidth: .infinity, alignment: .trailing)
          } else {
            Text(message.content)
              .padding()
              .background(Color.gray.opacity(0.1))
              .cornerRadius(10)
              .frame(maxWidth: .infinity, alignment: .leading)
          }
        }
      }
      .padding()
    }
  }
  
  var inputMessageView: some View {
    HStack {
      TextField("Share your JDM car problem or upgrade idea...", text: $inputText, axis: .vertical)
        .textFieldStyle(RoundedBorderTextFieldStyle())
        .padding()
      
      if isLoading {
        ProgressView()
          .padding()
      }
      
      Button(action: sendMessage) {
        Text("Submit")
      }
      .disabled(inputText.isEmpty || isLoading)
      .padding()
    }
  }
  
  private func sendMessage() {
    let trimmedInput = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmedInput.isEmpty == false else { return }
    
    let userMessage = GPTMessage(role: .user, content: trimmedInput)
    messages.append(userMessage)
    inputText.removeAll()
    
    guard isAutomotiveTopic(trimmedInput) else {
      let refusal = GPTMessage(
        role: .assistant,
        content: "I'm sorry, but I can only help with car-related problems or improvements."
      )
      messages.append(refusal)
      return
    }
    
    isLoading = true
    
    Task {
      do {
        let response = try await client.sendChats(messages)
        isLoading = false
        
        guard let reply = response.choices.first?.message else {
          print("API error! There weren't any choices despite a successful response")
          return
        }
        messages.append(reply)
        
      } catch {
        isLoading = false
        print("Got an error: \(error)")
      }
    }
  }
  
  private func isAutomotiveTopic(_ text: String) -> Bool {
    let lowercaseText = text.lowercased()
    let automotiveKeywords: [String] = [
      "car", "vehicle", "automotive", "auto", "engine", "transmission", "brake",
      "brakes", "tire", "tyre", "wheel", "oil", "battery", "spark plug",
      "sparkplug", "radiator", "coolant", "suspension", "exhaust", "muffler",
      "bumper", "hood", "windshield", "headlight", "taillight", "air filter",
      "fuel filter", "catalytic converter", "alternator", "clutch", "gearbox",
      "axle", "differential", "camshaft", "drivetrain", "powertrain", "turbo",
      "supercharger", "ecu", "obd", "sensor", "steering", "alignment",
      "maintenance", "upgrade", "modification", "tuning", "detailing", "paint",
      "mph", "mpg", "fuel economy", "gas mileage", "horsepower", "torque",
      "suv", "truck", "pickup", "minivan", "sedan", "coupe", "convertible",
      "hatchback", "crossover", "dashcam", "tire pressure", "spark plugs",
      "disc brake", "drum brake"
    ]
    let carMakes: [String] = [
      "toyota", "honda", "ford", "chevrolet", "chevy", "tesla", "bmw",
      "mercedes", "mercedes-benz", "audi", "volkswagen", "vw", "subaru",
      "mazda", "kia", "hyundai", "lexus", "nissan", "jeep", "dodge", "ram",
      "gmc", "buick", "cadillac", "infiniti", "acura", "volvo", "jaguar",
      "porsche", "land rover", "range rover", "mini", "mitsubishi", "fiat",
      "chrysler", "nissan skyline", "skyline", "gtr", "gt-r", "r32", "r33",
      "r34", "r35", "supra", "mk3 supra", "mk4 supra", "mk5 supra", "ae86",
      "trueno", "levin", "silvia", "s13", "s14", "s15", "180sx", "240sx",
      "fairlady z", "z32", "z33", "z34", "rx-7", "rx7", "fd3s", "fc3s",
      "rx-8", "integra", "dc2", "civic type r", "ek9", "eg6", "lancer evolution",
      "lancer evo", "evo 3", "evo iii", "evo 4", "evo iv", "evo 5", "evo v",
      "evo 6", "evo vi", "nsx", "s2000", "s660", "keicar", "kei car"
    ]
    let jdmTerms: [String] = [
      "greddy", "hks", "top secret", "liberty walk", "pandem", "rocket bunny",
      "nismo", "mugen", "spoon", "cusco", "blitz", "apexi", "trust", "jun auto",
      "tom's", "voltex", "bride", "recaro", "tein", "ksport", "wise square",
      "garage mak", "varis", "tachyon", "advan", "enkei", "work wheels"
    ]
    
    for keyword in automotiveKeywords + carMakes + jdmTerms {
      if lowercaseText.contains(keyword) {
        return true
      }
    }
    
    return false
  }
}

struct ContentView_Previews: PreviewProvider {
  static var previews: some View {
    ChatView()
  }
}
