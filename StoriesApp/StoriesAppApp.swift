//
//  StoriesAppApp.swift
//  StoriesApp
//
//  Created by jvic on 05/03/26.
//

import SwiftUI

@main
struct StoriesAppApp: App {
    init() {
        // Use a shared cache so prefetcher and AsyncImage (URLSession.shared) share the same cache.
        // Story images then load instantly when navigating next/previous.
        let cache = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024,
            diskPath: "stories-shared-cache"
        )
        URLCache.shared = cache
    }

    var body: some Scene {
        WindowGroup {
            StoriesFlowRootScreen()
        }
    }
}
