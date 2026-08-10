//
//  MangaDetailView.swift
//  ShinyMangaApp
//

import SwiftUI

struct MangaDetailView: View {
    var body: some View {
        ContentUnavailableView(
            "Manga Detail",
            systemImage: "book.closed",
            description: Text("Title metadata arrives in a later task.")
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("Background"))
    }
}

#Preview {
    NavigationStack {
        MangaDetailView()
            .navigationTitle("Detail")
    }
    .preferredColorScheme(.dark)
}
