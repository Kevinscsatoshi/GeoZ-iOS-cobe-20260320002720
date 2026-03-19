import SwiftUI

struct ChainRailView: View {
    @Bindable var viewModel: HomeViewModel

    var body: some View {
        List {
            if let name = viewModel.primaryChainName {
                Section("Chain") {
                    LabeledContent("Name", value: name)
                    LabeledContent("Nodes", value: "\(viewModel.activeGraph?.nodes.count ?? 0)")
                    LabeledContent("Links", value: "\(viewModel.traceItems.count)")
                    LabeledContent("Mode", value: viewModel.flowInteractionMode == .inspectLink ? "Inspect" : "Select")
                }
            }

            if let event = viewModel.selectedLiveEvent {
                Section("Selected Event") {
                    Text(event.title)
                        .font(.subheadline.weight(.semibold))
                    HStack(spacing: 8) {
                        SeverityBadge(severity: event.severity)
                        Text(event.locationLabel)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Trace Relations") {
                if viewModel.traceItems.isEmpty {
                    Text("Search a company or commodity to populate the relation inspector.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.traceItems) { item in
                        TraceItemRow(item: item) {
                            viewModel.openTraceRelation(item.id)
                            Task { await viewModel.loadTraceInsight(for: item) }
                        }
                        .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                        .listRowBackground(Color.clear)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .navigationTitle("Details")
    }
}
