//
//  AddGoalOrDepositView.swift
//  PocketBankKids
//
//  Created by Nazaret, Claiton Milton Augusto on 26/11/26.
//
import SwiftUI

struct AddGoalOrDepositView: View {
    @Environment(\.dismiss) private var dismiss
    let dashboardViewModel: DashboardViewModel

    @State private var mode = 0 // 0 = Depósito rápido, 1 - Nova meta
    @State private var title = ""
    @State private var amountText = ""
    @State private var selectedIcon = "bicycle"

    let icons: [(title: String, image: String)] = [
        (title: "Bicicleta", image: "bicycle"),
        (title: "Video Game", image: "gamecontroller.fill"),
        (title: "Brinquedo", image: "airplane"),
        (title: "Livro", image: "book.fill"),
        (title: "Presente", image: "gift.fill")
    ]

    var body: some View {
        NavigationStack {
            Form {
                HStack(spacing: 0) {
                    modeButton(title: "Guardar Moedas 💰", selectedMode: 0)
                        .accessibilityIdentifier("deposit_mode_button")
                    modeButton(title: "Nova Meta 🎯", selectedMode: 1)
                        .accessibilityIdentifier("goal_mode_button")
                }
                .padding(4)
                .background(Color(.tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                Section("Detalhes \(mode == 0 ? "do Depósito" : "da Meta")") {
                    TextField(
                        mode == 0 ? "Origem (ex. Mesada, Troco)" : "Nome da Meta (ex. Bicicleta)",
                        text: $title
                    )
                    .accessibilityIdentifier("text-origem")

                    TextField("Valor em R$ (ex: 20.00)", text: $amountText)
                        .keyboardType(.decimalPad)
                        .accessibilityIdentifier("textfield-valor")

                    if mode == 1 {
                        Picker("Ícone", selection: $selectedIcon) {
                            ForEach(icons, id: \.image) { icon in
                                Label(icon.title, systemImage: icon.image).tag(icon.image)
                            }
                        }
                    }
                }

                Section {
                    Button(mode == 0 ? "Confirmar Depósito (+XP)" : "Criar Meta") {
                        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
                        guard let value = Double(normalized), value > 0 else { return }
                        let finalTitle = title.isEmpty ? (mode == 0 ? "Depósito no Cofrinho" : "Minha Meta") : title

                        if mode == 0 {
                            dashboardViewModel.makeQuickDeposit(title: finalTitle, amount: value)
                        } else {
                            dashboardViewModel.createGoal(title: finalTitle, targetAmount: value, icon: selectedIcon)
                        }
                        dismiss()
                    }
                    .accessibilityIdentifier("add_goal_or_deposit_submit_button")
                    .frame(maxWidth: .infinity)
                    .font(.headline)
                    .foregroundStyle(.orange)
                }
            }
            .navigationTitle(mode == 0 ? "Guardar Moedas" : "Criar Meta")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }

    private func modeButton(title: String, selectedMode: Int) -> some View {
        Button {
            mode = selectedMode
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .foregroundStyle(mode == selectedMode ? .primary : .secondary)
                .background {
                    if mode == selectedMode {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemBackground))
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(selectedMode == 0 ? "guardar_moedas_id" : "nova_meta_id")
    }
}
