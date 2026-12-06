//
//  Settings.swift
//  CBNote
//
//  Created by Cizzuk on 2025/12/04.
//

import Photos
import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var userSettings = UserSettings.shared
    @State private var cameraAccessStatus = AVCaptureDevice.authorizationStatus(for: .video)
    @State private var nameFormatSample: String = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Auto Paste from Clipboard", isOn: $userSettings.autoPasteWhenOpening)
                        .tint(.dropblue)
                    if TrueDevice.isCamControlAvailable {
                        Picker("Camera Control Action", selection: $userSettings.cameraControlAction) {
                            ForEach(OpenAppOption.allCases) { action in
                                Text(action.displayName).tag(action)
                            }
                        }
                        if userSettings.cameraControlAction == .openURL {
                            TextField("URL", text: $userSettings.cameraControlActionOpenURL, prompt: Text(verbatim: "cbnote://open/camera"))
                                .disableAutocorrection(true)
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                                .environment(\.layoutDirection, .leftToRight)
                                .submitLabel(.done)
                        }
                    }
                }

                if TrueDevice.isCameraAvailable {
                    Section {
                        if cameraAccessStatus == .notDetermined {
                            Button("Request Camera Access") {
                                AVCaptureDevice.requestAccess(for: .video) { _ in
                                    cameraAccessStatus = AVCaptureDevice.authorizationStatus(for: .video)
                                }
                            }
                        }

                        Toggle("Remain in Camera After Shooting", isOn: $userSettings.remainCameraAfterCapture)
                            .tint(.dropblue)

                        if TrueDevice.isSaveToPhotosAllowed() {
                            Toggle("Save Captured Image to Photos", isOn: $userSettings.saveCapturedImageToPhotos)
                                .tint(.dropblue)
                        }
                    } header: {
                        Text("Camera")
                    }
                }

                Section {
                    Picker("Image Preview", selection: $userSettings.imagePreviewMode) {
                        ForEach(ImagePreviewMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    Toggle("Disable Text Editing", isOn: $userSettings.disableTextEditor)
                        .tint(.dropblue)
                    Toggle("Show Hidden Files", isOn: $userSettings.showHiddenFiles)
                        .tint(.dropblue)
                } header: {
                    Text("Note List")
                }

                Section {
                    TextField("yyyy-MM-dd-HH-mm-ss", text: $userSettings.nameFormat)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                        .submitLabel(.done)
                        .onChange(of: userSettings.nameFormat) {
                            updateNameFormatSample()
                        }
                } header: {
                    Text("File Name Format")
                } footer: {
                    VStack(alignment: .leading) {
                        Text("Use date format patterns to customize file names.")
                        Text("Sample: \(nameFormatSample)")
                    }
                }
                .onAppear {
                    updateNameFormatSample()
                }

                Section {
                    TextField("URL", text: $userSettings.searchEngine, prompt: Text(verbatim: TrueDevice.defaultSearchEngine))
                        .disableAutocorrection(true)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .environment(\.layoutDirection, .leftToRight)
                        .submitLabel(.done)
                } header: {
                    Text("Search Engine")
                } footer: {
                    VStack(alignment: .leading) {
                        Text("Set a search engine used for searching within notes.")
                        Text("Replace query with %s.")
                    }
                }

                Section {
                    NavigationLink(destination: AboutView()) {
                        Label("About", systemImage: "info.circle")
                            .foregroundStyle(.primary)
                    }
                    if UIApplication.shared.supportsAlternateIcons {
                        NavigationLink(destination: ChangeIconView()) {
                            Label("Change App Icon", systemImage: "app.dashed")
                                .foregroundStyle(.primary)
                        }
                    }
                }
            }
            .animation(.default, value: userSettings.cameraControlAction)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close, action: { dismiss() })
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(role: .close) {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
        }
    }

    private func updateNameFormatSample() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = userSettings.nameFormat
        nameFormatSample = dateFormatter.string(from: Date()) + ".txt"
    }
}
