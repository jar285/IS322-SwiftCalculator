//
//  JRcalculatorMain.swift
//  JRcalculator
//
//  Created by Franklin D. Rosario Abreu on 2/5/26.
//

import SwiftUI

/// Dedicated entry point for the app.
///
/// Keeping `@main` out of `JRcalculatorApp` makes it less likely that the SwiftUI
/// app lifecycle is started in contexts where it shouldn't be (like some unit-test
/// host configurations).
@main
struct JRcalculatorMain {
    static func main() {
        JRcalculatorApp.main()
    }
}
