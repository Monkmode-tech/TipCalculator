//
//  ContentView.swift
//  TipCalculator
//
//  Created by Caleb Tetteh on 10/21/25.
//

import SwiftUI

struct ContentView: View {
    @State private var billAmount: String = ""
    @State private var selectedTipIndex: Int = 0
    @State private var customTip: Int = 18
    @State private var numberOfPeople: Int = 1
    @State private var animateTotal: Bool = false
    
    let tipOptions = [15, 18, 20, -1] // -1 for custom
    
    // Computed properties
    var billValue: Double {
        Double(billAmount) ?? 0.0
    }
    var tipPercent: Int {
        tipOptions[selectedTipIndex] == -1 ? customTip : tipOptions[selectedTipIndex]
    }
    var tipValue: Double {
        billValue * Double(tipPercent) / 100.0
    }
    var total: Double {
        billValue + tipValue
    }
    var totalPerPerson: Double {
        numberOfPeople > 0 ? total / Double(numberOfPeople) : 0.0
    }
    var totalColor: Color {
        if tipPercent >= 20 {
            return .green
        } else if tipPercent >= 15 {
            return .yellow
        } else {
            return .orange
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Bill Amount")) {
                    TextField("Enter bill amount", text: $billAmount)
                        .keyboardType(.decimalPad)
                        .onChange(of: billAmount) { newValue in
                            // Allow only numbers and decimal point
                            let filtered = newValue.filter { "0123456789.".contains($0) }
                            if filtered != newValue {
                                billAmount = filtered
                            }
                        }
                }
                Section(header: Text("Tip")) {
                    Picker("Tip Percentage", selection: $selectedTipIndex) {
                       ForEach(0..<tipOptions.count, id: \.self) { i in
                           if tipOptions[i] == -1 {
                               Text("Custom")
                           } else {
                               Text("\(tipOptions[i])%")
                           }
                       }
                    }
                    .pickerStyle(.segmented)
                    if tipOptions[selectedTipIndex] == -1 {
                        Stepper(value: $customTip, in: 0...100) {
                            Text("Custom Tip: \(customTip)%")
                        }
                    }
                }
                Section(header: Text("Split")) {
                    Stepper(value: $numberOfPeople, in: 0...20) {
                        Text("Number of People: \(numberOfPeople)")
                    }
                }
                Section(header: Text("Results")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tip: $\(tipValue, specifier: "%.2f")")
                        Text("Total: $\(total, specifier: "%.2f")")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(totalColor)
                            .modifier(BounceAnimator(trigger: total))
                        if numberOfPeople > 0 {
                            Text("Total per Person: $\(totalPerPerson, specifier: "%.2f")")
                                .font(.headline)
                        }
                    }
                }
            }
            .navigationTitle("Tip Calculator")
        }
    }
}

// Custom Keyframe/Bounce Animator
struct BounceAnimator: AnimatableModifier {
    var trigger: Double
    var animatableData: Double {
        get { trigger }
        set { trigger = newValue }
    }
    @State private var scale: CGFloat = 1.0
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: trigger) { _ in
                withAnimation(.interpolatingSpring(stiffness: 300, damping: 10)) {
                    scale = 1.2
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring()) {
                        scale = 1.0
                    }
                }
            }
    }
}

#Preview {
    ContentView()
}
