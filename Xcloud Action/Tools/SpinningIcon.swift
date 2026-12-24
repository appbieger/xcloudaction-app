import SwiftUI

struct SpinningIcon: View {
    let imageName : String
    let imageColor : Color
    let isSpinning : Bool

    @State private var isRotating = 0.0

    var body: some View {
        if ( isSpinning ) {
            Image(systemName: imageName)
                .resizable()
                .scaledToFit()
                .foregroundColor( imageColor )
                 .rotationEffect(.degrees(isRotating))
                         .onAppear {
                             withAnimation(.linear(duration: 3)
                                     .repeatForever(autoreverses: false)) {
                                 isRotating = 360.0
                             }
                         }

        } else {
            Image(systemName: imageName)
                .resizable()
                .scaledToFit()
                .foregroundColor( imageColor )
        }

    }
}
