//
//  SearchView.swift
//  ShinyMangaApp
//

import SwiftUI

struct SearchView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Search",
                systemImage: "magnifyingglass",
                description: Text("Title search arrives in a later task.")
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("Background"))
            .navigationTitle("Search")
        }
    }
}

#Preview {
    SearchView()
        .preferredColorScheme(.dark)
}
