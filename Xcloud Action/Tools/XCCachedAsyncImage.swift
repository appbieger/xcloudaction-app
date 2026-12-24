import Foundation
import SwiftUI
import CachedAsyncImage

struct XCCachedAsyncImage: View {
    let imageUrl:URL?
    let systemName:String
    let asCircle: Bool

    var body: some View {
        CachedAsyncImage(url:imageUrl) { phase in
            switch phase {
            case .empty:
                Image(systemName: systemName)
                    .resizable()
                    .scaledToFit() 
            case .success(let image):
                if asCircle {
                image
                    .resizable()
                    .aspectRatio(1.0, contentMode: .fit)
                    .clipShape(Circle() )
                } else {
                    image
                        .resizable()
                        .aspectRatio(1.0, contentMode: .fit)
                        .clipShape(.rect(cornerRadius: 3))
                }

            case .failure:
                Image(systemName: systemName)
                    .resizable()
                    .scaledToFit() 
            @unknown default:
                Image(systemName: systemName)
                    .resizable()
                    .scaledToFit()
            }
        }
    }
}
