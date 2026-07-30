//
//  TransactionDetailView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI

/// Full details for one transaction, with Edit (opens the form sheet) and
/// Delete (confirmation dialog) actions. Pushed onto a tab's `NavigationStack`.
struct TransactionDetailView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(Router.self) private var router
    @Environment(\.dismiss) private var dismiss

    let transactionId: UUID
    @State private var model: TransactionDetailViewModel?
    @State private var isConfirmingDelete = false

    var body: some View {
        Group {
            if let transaction = model?.transaction {
                content(transaction: transaction)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .background(Theme.Colors.background)
        .toolbar {
            if model?.transaction != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") {
                        router.present(.editTransaction(transactionId))
                    }
                }
            }
        }
        .task {
            let created = model ?? {
                let vm = TransactionDetailViewModel(environment: environment, transactionId: transactionId)
                self.model = vm
                return vm
            }()
            await created.observe()
        }
        .onChange(of: model?.isMissing) { _, isMissing in
            if isMissing == true { dismiss() }
        }
    }

    @ViewBuilder
    private func content(transaction: Transaction) -> some View {
        let tint = model?.category.map { Color(hex: $0.colorHex) } ?? Theme.Colors.accent

        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                header(transaction: transaction, tint: tint)

                CardContainer {
                    VStack(spacing: 0) {
                        detailRow("Type", value: transaction.type.title)
                        Divider()
                        detailRow("Category", value: model?.category?.name ?? "—")
                        Divider()
                        detailRow("Account", value: model?.account?.name ?? "—")
                        Divider()
                        detailRow("Date", value: transaction.date.formatted(date: .long, time: .omitted))
                    }
                }

                if let note = transaction.note, !note.isEmpty {
                    CardContainer {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text("Notes")
                                .font(Theme.Typography.caption)
                                .foregroundStyle(Theme.Colors.secondaryText)
                            Text(note)
                                .font(Theme.Typography.body)
                        }
                    }
                }

                CardContainer {
                    VStack(spacing: 0) {
                        detailRow("Created", value: transaction.createdAt.formatted(date: .abbreviated, time: .shortened))
                        Divider()
                        detailRow("Updated", value: transaction.updatedAt.formatted(date: .abbreviated, time: .shortened))
                    }
                }

                Button(role: .destructive) {
                    isConfirmingDelete = true
                } label: {
                    Label("Delete Transaction", systemImage: "trash")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.md)
                        .foregroundStyle(Theme.Colors.expense)
                        .background(Theme.Colors.expense.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
                }
                .padding(.top, Theme.Spacing.sm)
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .confirmationDialog(
            "Delete this transaction?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                model?.delete()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This can't be undone.")
        }
    }

    private func header(transaction: Transaction, tint: Color) -> some View {
        let sign = transaction.type == .income ? "+" : "-"
        return VStack(spacing: Theme.Spacing.sm) {
            ZStack {
                Circle().fill(tint.opacity(0.15))
                Image(systemName: model?.category?.iconName ?? "questionmark.circle")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 64, height: 64)

            Text(transaction.title)
                .font(Theme.Typography.title)
                .multilineTextAlignment(.center)

            Text(sign + transaction.amount.formatted)
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .foregroundStyle(transaction.type == .income ? Theme.Colors.income : Theme.Colors.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
    }

    private func detailRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(Theme.Colors.secondaryText)
            Spacer()
            Text(value)
                .foregroundStyle(Theme.Colors.primaryText)
                .multilineTextAlignment(.trailing)
        }
        .font(Theme.Typography.body)
        .padding(.vertical, Theme.Spacing.sm)
    }
}
