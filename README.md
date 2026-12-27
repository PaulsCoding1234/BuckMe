# Buck Me

A show-only iPhone app that recreates the fictional "BuckMe" banking app. Built with SwiftUI.

Every balance, name and transaction is fixed sample content in `BuckMe/DemoData.swift`. The app has no
network access, stores nothing and cannot move money.

## Run it

Requires Xcode 27 and iOS 18 or later.

1. Open `BuckMe.xcodeproj`.
2. Under **Signing & Capabilities**, choose your team. Change the bundle identifier if Xcode asks for a unique one.
3. Select your iPhone or a simulator and press Run.

## Where things are

| File | Contents |
| --- | --- |
| `Design.swift` | Colours, type styles and the measurement scale |
| `Artwork.swift` | Logo, wordmark, card artwork and icons |
| `Mascot.swift` | Animated mascot and coins |
| `Components.swift` | Headers, buttons, rows and the scroll bar |
| `HomeView.swift` | Main menu |
| `AccountViews.swift` | Checking, savings, transactions and payment screens |
| `InfoViews.swift` | FAQ pages, perks and the video page |
| `DemoData.swift` | All sample content |
