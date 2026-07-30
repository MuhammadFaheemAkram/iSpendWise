//
//  ReportsView.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI
import Charts

/// Tab root for reports: month selector, headline stats, and three Swift
/// Charts visuals — income vs. expense (bar), spending trend (line), and
/// spending by category (donut).
struct ReportsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var model: ReportsViewModel?

    var body: some View {
        Group {
            if let model {
                content(model: model)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Reports")
        .toolbar {
            if let report = model?.report, !report.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: Self.exportText(report)) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel("Export Report")
                }
            }
        }
        .task {
            let created = model ?? {
                let vm = ReportsViewModel(environment: environment)
                self.model = vm
                return vm
            }()
            await created.observe()
        }
    }

    @ViewBuilder
    private func content(model: ReportsViewModel) -> some View {
        let report = model.report

        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                MonthSelector(month: Binding(
                    get: { model.selectedMonth },
                    set: { model.selectMonth($0) }
                ))

                if report.isEmpty {
                    EmptyStateView(
                        systemImage: "chart.bar.xaxis",
                        title: "No Data",
                        message: "Add transactions this month to see reports."
                    )
                    .frame(minHeight: 320)
                } else {
                    statCards(report)
                    incomeVsExpenseChart(report)
                    trendChart(report)
                    categoryChart(report)
                }
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Colors.background)
    }

    // MARK: - Stat cards

    private func statCards(_ report: MonthlyReport) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.md) {
                SummaryCard(title: "Net", value: report.net.formatted, systemImage: "equal.circle.fill",
                            tint: report.net.amount < 0 ? Theme.Colors.expense : Theme.Colors.income)
                SummaryCard(title: "Top Category", value: report.topCategory?.categoryName ?? "—",
                            systemImage: "crown.fill", tint: Theme.Colors.warning)
            }
            if let highest = report.highestTransaction {
                CardContainer {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Highest Transaction")
                                .font(Theme.Typography.caption)
                                .foregroundStyle(Theme.Colors.secondaryText)
                            Text(highest.title).font(Theme.Typography.headline)
                        }
                        Spacer()
                        Text(highest.amount.formatted)
                            .font(.headline)
                            .foregroundStyle(highest.type == .income ? Theme.Colors.income : Theme.Colors.expense)
                    }
                }
            }
        }
    }

    // MARK: - Charts

    private struct BarPoint: Identifiable {
        let id = UUID()
        let month: String
        let kind: String
        let amount: Double
    }

    private func incomeVsExpenseChart(_ report: MonthlyReport) -> some View {
        let points = report.trend.flatMap { total in
            [
                BarPoint(month: shortMonth(total.month), kind: "Income", amount: total.income.doubleValue),
                BarPoint(month: shortMonth(total.month), kind: "Expense", amount: total.expense.doubleValue)
            ]
        }
        return chartCard(title: "Income vs. Expense") {
            Chart(points) { point in
                BarMark(
                    x: .value("Month", point.month),
                    y: .value("Amount", point.amount)
                )
                .foregroundStyle(by: .value("Kind", point.kind))
                .position(by: .value("Kind", point.kind))
            }
            .chartForegroundStyleScale([
                "Income": Theme.Colors.income,
                "Expense": Theme.Colors.expense
            ])
            .frame(height: 200)
        }
    }

    private func trendChart(_ report: MonthlyReport) -> some View {
        chartCard(title: "Net Trend") {
            Chart(report.trend) { total in
                LineMark(
                    x: .value("Month", shortMonth(total.month)),
                    y: .value("Net", (total.net as NSDecimalNumber).doubleValue)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Theme.Colors.accent)
                PointMark(
                    x: .value("Month", shortMonth(total.month)),
                    y: .value("Net", (total.net as NSDecimalNumber).doubleValue)
                )
                .foregroundStyle(Theme.Colors.accent)
            }
            .frame(height: 200)
        }
    }

    private func categoryChart(_ report: MonthlyReport) -> some View {
        chartCard(title: "Spending by Category") {
            VStack(spacing: Theme.Spacing.md) {
                Chart(report.byCategory) { item in
                    SectorMark(
                        angle: .value("Amount", item.amount.doubleValue),
                        innerRadius: .ratio(0.6),
                        angularInset: 1.5
                    )
                    .foregroundStyle(Color(hex: item.colorHex))
                    .cornerRadius(4)
                }
                .frame(height: 200)

                // Compact legend.
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(report.byCategory.prefix(5)) { item in
                        HStack(spacing: Theme.Spacing.sm) {
                            Circle().fill(Color(hex: item.colorHex)).frame(width: 10, height: 10)
                            Text(item.categoryName).font(Theme.Typography.caption)
                            Spacer()
                            Text(item.amount.formatted).font(Theme.Typography.caption)
                                .foregroundStyle(Theme.Colors.secondaryText)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func chartCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title).font(Theme.Typography.title)
            CardContainer { content() }
        }
    }

    // MARK: - Helpers

    private func shortMonth(_ key: String) -> String {
        guard let date = MonthKey.date(from: key) else { return key }
        return date.formatted(.dateTime.month(.abbreviated))
    }

    private static func exportText(_ report: MonthlyReport) -> String {
        var lines = ["SpendWise Report — \(report.month.monthKeyDisplayName)"]
        lines.append("Income: \(report.income.formatted)")
        lines.append("Expense: \(report.expense.formatted)")
        lines.append("Net: \(report.net.formatted)")
        if let top = report.topCategory { lines.append("Top category: \(top.categoryName) (\(top.amount.formatted))") }
        lines.append("")
        lines.append("Spending by category:")
        for item in report.byCategory {
            lines.append("• \(item.categoryName): \(item.amount.formatted)")
        }
        return lines.joined(separator: "\n")
    }
}

#Preview {
    NavigationStack {
        ReportsView().environment(AppEnvironment.preview())
    }
}
