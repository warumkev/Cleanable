import SwiftUI
import Photos

struct GalleryView: View {
    @StateObject private var viewModel = GalleryViewModel()
    @State private var dragOffset: CGSize = .zero

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()

    var body: some View {
        VStack {
            HStack {
                Text("Cleanable")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.orange)
            }
        }
        VStack {
            if viewModel.isLoading {
                Spacer()
                ProgressView()
                Text(LocalizedStringKey("gallery.loading"))
                    .foregroundColor(.gray)
                    .padding()
                Spacer()
            } else if viewModel.isGalleryAccessDenied {
                Spacer()
                Text(LocalizedStringKey("gallery.accessDenied"))
                    .foregroundColor(.red)
                    .padding()
                Spacer()
            } else if viewModel.isGalleryEmpty {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: 50)
                        .foregroundColor(.orange)

                    Text(LocalizedStringKey("gallery.completed"))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                        .padding()
                }
                Spacer()
            } else {
                ZStack {
                    ZStack {
                        if viewModel.currentIndex < viewModel.images.count - 1 {
                            Image(uiImage: viewModel.images[viewModel.currentIndex + 1].image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.gray, lineWidth: 2)
                                )
                                .padding()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .opacity(0) // Hide next image
                        }

                        ZStack {
                            if dragOffset.width > 0 {
                                Text(LocalizedStringKey("gallery.keep"))
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                                    .opacity(Double(min(dragOffset.width / 100, 1)))
                            } else if dragOffset.width < 0 {
                                Text(LocalizedStringKey("gallery.delete"))
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(.red)
                                    .opacity(Double(min(abs(dragOffset.width) / 100, 1)))
                            }

                            ZStack(alignment: .bottom) {
                                ZStack {
                                    Image(uiImage: viewModel.images[viewModel.currentIndex].image)
                                        .resizable()
                                        .scaledToFit()
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.gray, lineWidth: 2)
                                        )

                                    if let creationDate = viewModel.images[viewModel.currentIndex].asset.creationDate {
                                        VStack {
                                            Spacer()
                                            Text(dateFormatter.string(from: creationDate))
                                                .font(.caption)
                                                .padding(4)
                                                .background(Color.black.opacity(0.7))
                                                .foregroundColor(.white)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                                .padding(8)
                                        }
                                    }
                                }
                                .padding()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .offset(x: dragOffset.width) // Constrain offset to horizontal axis
                                .rotationEffect(
                                    .degrees(Double(dragOffset.width / 20)), // Rotate based on swipe distance
                                    anchor: .bottom // Anchor rotation at the bottom center
                                )
                                .gesture(
                                    DragGesture()
                                        .onChanged { value in
                                            dragOffset = CGSize(width: value.translation.width, height: 0) // Ignore vertical movement
                                        }
                                        .onEnded { value in
                                            if value.translation.width < -150 {
                                                withAnimation {
                                                    dragOffset = .init(width: -1000, height: 0)
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                    viewModel.deleteImage()
                                                    dragOffset = .zero
                                                }
                                            } else if value.translation.width > 150 {
                                                withAnimation {
                                                    dragOffset = .init(width: 1000, height: 0)
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                    viewModel.keepImage()
                                                    dragOffset = .zero
                                                }
                                            } else {
                                                withAnimation {
                                                    dragOffset = .zero
                                                }
                                            }
                                        }
                                )
                            }
                        }
                    }
                }
                HStack {
                    Button(action: {
                        withAnimation {
                            dragOffset = .init(width: -1000, height: 0)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            viewModel.deleteImage()
                            dragOffset = .zero
                        }
                    }) {
                        Image(systemName: "xmark")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Color.red)
                            .clipShape(Circle())
                    }

                    Spacer()

                    Spacer()

                    Button(action: {
                        withAnimation {
                            dragOffset = .init(width: 1000, height: 0)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            viewModel.keepImage()
                            dragOffset = .zero
                        }
                    }) {
                        Image(systemName: "checkmark")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Color.green)
                            .clipShape(Circle())
                    }
                }
                .padding()
            }
        }
        .onAppear {
            viewModel.requestGalleryAccess()
        }
    }
}

struct GalleryView_Previews: PreviewProvider {
    static var previews: some View {
        GalleryView()
    }
}
