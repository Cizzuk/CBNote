//
//  FileRow.swift
//  CBNote
//
//  Created by Cizzuk on 2025/12/02.
//

import SwiftUI

struct FileRow: View {
    let url: URL
    let onPreview: () -> Void

    @ObservedObject private var userSettings = UserSettings.shared
    private var imagePreviewMode: ImagePreviewMode { userSettings.imagePreviewMode }

    var body: some View {
        VStack(alignment: .leading) {
            if !FileManager.default.fileExists(atPath: url.path) {
                AnyFileNotFoundItem(url: url)
            } else if FileTypes.isDirectory(url) {
                NavigationLink(value: url) {
                    AnyFileItem(url: url)
                }
                .tint(.accent)
                .navigationLinkIndicatorVisibility(.hidden)
            } else if FileTypes.isEditableText(url) {
                if userSettings.disableTextEditor {
                    Button(action: onPreview) {
                        TextEditView(url: url)
                    }
                    .buttonStyle(.plain)
                } else {
                    TextEditView(url: url)
                }
            } else if imagePreviewMode != .off && FileTypes.isPreviewableImage(url) {
                Button(action: onPreview) {
                    ImageView(url: url)
                }
                .accessibility(addTraits: [.isImage, .isButton])
                .accessibilityLabel(FileTypes.name(for: url))
            } else {
                Button(action: onPreview) {
                    AnyFileItem(url: url)
                }
            }

            Spacer()
            HStack {
                Text(url.lastPathComponent)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(FileTypes.isDirectory(url))
            }
        }
    }
}

struct AnyFileItem: View {
    var url: URL

    var body: some View {
        HStack {
            Image(systemName: FileTypes.systemImage(for: url))
            if FileTypes.isDirectory(url) {
                Text(url.lastPathComponent)
                    .lineLimit(1)
                    .truncationMode(.middle)
            } else {
                Text(FileTypes.name(for: url))
            }
        }
        .foregroundStyle(.accent)
        .padding()
        .frame(maxWidth: .infinity, alignment: .center)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
}

struct AnyFileNotFoundItem: View {
    var url: URL

    var body: some View {
        HStack {
            Image(systemName: FileTypes.systemImageQuestionmark(for: url))
            Text(url.hasDirectoryPath ? "Folder Not Found" : "File Not Found")
        }
        .foregroundStyle(.gray)
        .padding()
        .frame(maxWidth: .infinity, alignment: .center)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
}
