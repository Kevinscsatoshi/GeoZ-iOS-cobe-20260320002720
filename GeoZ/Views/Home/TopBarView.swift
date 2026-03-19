import SwiftUI

struct TopBarView: View {
    @Bindable var homeViewModel: HomeViewModel
    @Bindable var searchViewModel: SearchViewModel
    @Bindable var authViewModel: AuthViewModel
    let isCompact: Bool

    var body: some View {
        EmptyView()
    }
}
