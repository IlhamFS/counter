//
//  ContentView.swift
//  counter
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            CounterView(switchToSaved: { selectedTab = 1 })
                .tabItem {
                    Label("Counter", systemImage: "plus.circle")
                }
                .tag(0)

            SavedListView()
                .tabItem {
                    Label("Saved", systemImage: "tablecells")
                }
                .tag(1)
        }
        .tint(Color("AccentPurple"))
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Counter.self, inMemory: true)
}
