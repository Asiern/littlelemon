//
//  FetchedObjects.swift
//  Little Lemon
//

import CoreData
import SwiftUI

struct FetchedObjects<T, Content>: View where T: NSManagedObject, Content: View {
    var content: ([T]) -> Content

    @FetchRequest var fetchedResults: FetchedResults<T>

    init(
        predicate: NSPredicate = NSPredicate(value: true),
        sortDescriptors: [NSSortDescriptor] = [],
        @ViewBuilder content: @escaping ([T]) -> Content
    ) {
        _fetchedResults = FetchRequest<T>(
            sortDescriptors: sortDescriptors,
            predicate: predicate
        )
        self.content = content
    }

    var body: some View {
        content(Array(fetchedResults))
    }
}
