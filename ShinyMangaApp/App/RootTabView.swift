//
//  RootTabView.swift
//  ShinyMangaApp
//

import SwiftUI

enum AppTab: Hashable {
    case home
    case search
    case library
}

struct RootTabView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeView()
            }

            Tab("Search", systemImage: "magnifyingglass", value: AppTab.search) {
                SearchView()
            }

            Tab("Library", systemImage: "books.vertical", value: AppTab.library) {
                LibraryView()
            }
        }
        .tint(Color("AccentPrimary"))
    }
}

#Preview {
    RootTabView()
        .preferredColorScheme(.dark)
}
