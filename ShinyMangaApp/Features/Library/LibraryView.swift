//
//  LibraryView.swift
//  ShinyMangaApp
//

import SwiftUI

struct LibraryView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Library",
                systemImage: "books.vertical",
                description: Text("Local library will live here later.")
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("Background"))
            .navigationTitle("Library")
        }
    }
}

#Preview {
    LibraryView()
        .preferredColorScheme(.dark)
}
