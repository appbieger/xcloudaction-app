//
//  StoreSheet.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 21.09.23.
//

import SwiftUI
import StoreKit

struct StoreSheet: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
            SubscriptionStoreView(groupID: "21391011")
            // , visibleRelationships: .all)
            //    .subscriptionStoreButtonLabel(.multiline)
                .onInAppPurchaseStart { product in
                    print(product.displayName)
                }
            
                .onInAppPurchaseCompletion { _, _ in
                    dismiss()
                }
        
                .subscriptionStoreControlStyle(.prominentPicker)
                .subscriptionStorePolicyDestination(url: Constants.privacyPolicyURL, for: .privacyPolicy)
               .subscriptionStorePolicyDestination(url:  Constants.termsOfServiceURL, for: .termsOfService)
               .subscriptionStoreButtonLabel(.multiline)
             .storeButton(.visible, for: .restorePurchases)
               
        .frame(minHeight: 650)
    
    }
}

#Preview {
    StoreSheet()
}
      
