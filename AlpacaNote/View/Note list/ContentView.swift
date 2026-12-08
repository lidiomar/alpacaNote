//
//  ContentView.swift
//  AlpacaNote
//
//  Created by Lidiomar Fernando dos Santos Machado on 23/11/22.
//

import SwiftUI
import AlpacaNoteFramework

/// A button style that slightly enlarges the button's label while it is pressed,
/// giving the user tactile visual feedback.
struct GrowingButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding([.leading, .trailing])
            // Scale up to 120% while pressed, back to normal on release.
            .scaleEffect(configuration.isPressed ? 1.2 : 1)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

/// Shared flag used to request a refresh of the notes list.
///
/// Injected into the environment by `ContentView` so that child views
/// (e.g. the screen that creates or edits a note) can set `shouldFetch`
/// to `true` and trigger a reload when they finish.
class FetchNotesManagement: ObservableObject, Equatable {
    static func == (lhs: FetchNotesManagement, rhs: FetchNotesManagement) -> Bool {
        lhs.shouldFetch == rhs.shouldFetch
    }

    /// When set to `true`, `ContentView` fetches the notes again and resets it to `false`.
    @Published
    var shouldFetch: Bool = false
}

/// Root screen of the app: shows the list of notes and a toolbar button to add a new one.
///
/// Generic over the view model so a real implementation can be used in the app
/// and a stub (`NotesListContentViewModelPreview`) in SwiftUI previews.
struct ContentView<T>: View where T: NotesListContentViewModel {
    /// Builds the child views (notes list, manage note screen) with their dependencies.
    @EnvironmentObject var navigationComposer: Assembler
    /// Provides the notes and the current loading state.
    @ObservedObject var notesListContentViewModel: T
    /// Owned here and shared with child views so they can request a refresh.
    @StateObject var fetchNotesManagement = FetchNotesManagement()

    var body: some View {
        NavigationView {
            VStack {
                // Render a different view for each loading state of the view model.
                switch notesListContentViewModel.state {
                case let .loaded(notes):
                    navigationComposer.notesListContent(withNoteContent: NoteContent(notes: notes))
                case .empty:
                    NoContent()
                case .loading, .idle:
                    Text("Loading...")
                case .failure:
                    Text("Failure")
                }
            }
            .toolbar {
                // "New note" button: navigates to the screen for creating a note.
                NavigationLink(destination: navigationComposer.manageNoteView) {
                    Image(systemName: "doc.badge.plus")
                }.buttonStyle(GrowingButton())
            }
            .navigationBarTitle("Notes", displayMode: .large)
        }.onChange(of: fetchNotesManagement.shouldFetch) { shouldFetch in
            // A child view asked for a refresh: reload the notes and clear the flag.
            if shouldFetch {
                notesListContentViewModel.fetchNotes()
                self.fetchNotesManagement.shouldFetch = false
            }
        }
        .task {
            // Initial load when the view appears.
            notesListContentViewModel.fetchNotes()
        }.environmentObject(fetchNotesManagement) // Make the refresh flag available to child views.
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        // Uses a preview view model and a default Assembler so the preview needs no real data.
        ContentView(notesListContentViewModel: NotesListContentViewModelPreview()).environmentObject(Assembler())
    }
}

sbruct Fail {
    var fail: String
}
