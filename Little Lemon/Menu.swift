//
//  Menu.swift
//  Little Lemon
//
//  Created by Asier Nuñez on 16/06/2026.
//

import SwiftUI
import CoreData

private let primaryGreen = Color(red: 0x49 / 255, green: 0x5E / 255, blue: 0x57 / 255)
private let primaryYellow = Color(red: 0xF4 / 255, green: 0xCE / 255, blue: 0x14 / 255)
private let highlightRed = Color(red: 0xEE / 255, green: 0x99 / 255, blue: 0x72 / 255)

struct MenuItemRow: View {
    let dish: Dish

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(dish.title ?? "")
                    .font(.headline)
                    .foregroundColor(Color(red: 0x33/255, green: 0x33/255, blue: 0x33/255))
                Text(dish.dishDescription ?? "")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                Text("$\(dish.price ?? "")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(highlightRed)
            }
            Spacer()
            AsyncImage(url: URL(string: dish.image ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color(red: 0xAF/255, green: 0xAF/255, blue: 0xAF/255)
            }
            .frame(width: 80, height: 80)
            .clipped()
            .cornerRadius(8)
        }
        .padding(.vertical, 8)
    }
}

struct Menu: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var searchText = ""
    @State private var selectedCategory = "All"

    private let categories = ["All", "Starters", "Mains", "Desserts", "Drinks"]

    private func buildSortDescriptors() -> [NSSortDescriptor] {
        return [NSSortDescriptor(key: "title", ascending: true, selector: #selector(NSString.localizedStandardCompare(_:)))]
    }

    private func buildPredicate() -> NSPredicate {
        if searchText.isEmpty {
            return NSPredicate(value: true)
        }
        return NSPredicate(format: "title CONTAINS[cd] %@", searchText)
    }

    private func filteredDishes(_ dishes: [Dish]) -> [Dish] {
        dishes.filter { dish in
            selectedCategory == "All" ||
                dish.category?.lowercased() == selectedCategory.lowercased()
        }
    }

    func getMenuData() async {
        PersistenceController.shared.clear()

        let urlString = "https://raw.githubusercontent.com/Meta-Mobile-Developer-PC/Working-With-Data-API/main/menu.json"
        let url = URL(string: urlString)!
        let request = URLRequest(url: url)

        guard let (data, _) = try? await URLSession.shared.data(for: request) else { return }

        let decoder = JSONDecoder()
        guard let menuList = try? decoder.decode(MenuList.self, from: data) else { return }

        for item in menuList.menu {
            let dish = Dish(context: viewContext)
            dish.title = item.title
            dish.image = item.image
            dish.price = item.price
            dish.category = item.category
            dish.dishDescription = item.description
        }
        try? viewContext.save()
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Spacer()
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 40)
                Spacer()
                Image("profile-image-placeholder")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
            }
            .padding(.horizontal)
            .padding(.vertical, 8)

            // Hero
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Little Lemon")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(primaryYellow)
                        Text("Chicago")
                            .font(.title2)
                            .foregroundColor(.white)
                        Text("We are a family owned Mediterranean restaurant, focused on traditional recipes served with a modern twist.")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                    Image("hero-image")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 140)
                        .clipped()
                        .cornerRadius(12)
                }

                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search menu", text: $searchText)
                }
                .padding(10)
                .background(Color.white)
                .cornerRadius(8)
            }
            .padding()
            .background(primaryGreen)

            // Order for Delivery + categories
            VStack(alignment: .leading, spacing: 12) {
                Text("Order for Delivery!")
                    .font(.title3)
                    .fontWeight(.bold)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(categories, id: \.self) { category in
                            Button(action: { selectedCategory = category }) {
                                Text(category)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(selectedCategory == category ? primaryYellow : Color(UIColor.systemGray5))
                                    .foregroundColor(Color(red: 0x33/255, green: 0x33/255, blue: 0x33/255))
                                    .cornerRadius(16)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)

            Divider()

            FetchedObjects(predicate: buildPredicate(), sortDescriptors: buildSortDescriptors()) { (dishes: [Dish]) in
                List(filteredDishes(dishes)) { dish in
                    MenuItemRow(dish: dish)
                        .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
            }
        }
        .onAppear {
            Task {
                await getMenuData()
            }
        }
    }
}

#Preview {
    Menu()
}
