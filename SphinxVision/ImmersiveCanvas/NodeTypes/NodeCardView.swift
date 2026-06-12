import SwiftUI

/// Shared card layout used by all five node type views.
struct NodeCardView: View {
    let title: String
    let subtitle: String
    let icon: String
    let accentColor: Color
    let statusBadge: String?
    let priorityBadge: String?
    let assigneeInitials: String?

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Glass background
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(accentColor.opacity(0.6), lineWidth: 1.5)
                )
                .glassBackgroundEffect()

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .foregroundColor(accentColor)
                        .font(.system(size: 14, weight: .semibold))

                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if let initials = assigneeInitials {
                        Circle()
                            .fill(accentColor.opacity(0.25))
                            .frame(width: 22, height: 22)
                            .overlay(
                                Text(initials)
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(accentColor)
                            )
                    }
                }

                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 6) {
                    if let status = statusBadge {
                        Text(status)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(accentColor.opacity(0.2))
                            .cornerRadius(6)
                            .foregroundColor(accentColor)
                    }

                    if let priority = priorityBadge {
                        Text(priority)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(priorityColor(priority).opacity(0.2))
                            .cornerRadius(6)
                            .foregroundColor(priorityColor(priority))
                    }
                }
            }
            .padding(10)
        }
        .frame(width: 240, height: 120)
    }

    private func priorityColor(_ priority: String) -> Color {
        switch priority {
        case "CRITICAL": return .red
        case "HIGH": return .orange
        case "MEDIUM": return .yellow
        case "LOW": return .green
        default: return .secondary
        }
    }
}
