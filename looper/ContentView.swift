//
//  ContentView.swift
//  looper
//
//  Created by Anton Tropashko on 1.09.25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            ScoreViewControllerWrapper()
                        .edgesIgnoringSafeArea(.all)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

