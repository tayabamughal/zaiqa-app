

https://github.com/user-attachments/assets/0177480b-e919-4c44-91f8-e2f0678b3f40

# Zaiqa - AI Restaurant Ordering App

Zaiqa is a Flutter app where customers order food by chatting (or speaking) with an AI waiter. The restaurant gets the orders live in an admin panel.

## Features

**Customer**
- Sign up / login with email verification
- Browse menu by category, view item details
- AI waiter: type or use the mic to place an order, ask for the menu, or ask for the bill
- Cart, checkout (cash on delivery) and live order tracking
- Order history, profile, notifications, help & support
- Light and dark theme

**Restaurant admin**
- Live incoming orders with status updates (received, preparing, ready, delivered, cancelled)
- Add, edit and remove menu items and categories
- Sample menu loader
- App settings

## How the AI ordering works

1. The customer sends a message (text or voice).
2. The app sends the message, the available menu and the chat history to a backend API.
3. The AI replies with what the waiter should say and which items to add (with quantity and notes like "no onion").
4. The app adds the items to the cart. Prices and totals always come from the menu and cart, never from the AI, and are checked again when the order is placed.

## Tech Stack

- Flutter and Dart
- Riverpod (state management)
- go_router (navigation)
- Firebase Authentication, Cloud Firestore, Cloud Messaging
- speech_to_text (voice input)
- AI backend hosted on Vercel (separate from this repo)

## Project Structure

```
lib/
  core/        theme, colors, routes, shared widgets
  features/    admin, assistant, auth, cart, home, onboarding, orders, profile, splash
  models/      data models
  providers/   Riverpod providers
  services/    Firebase, AI and voice services
```

## Getting Started

1. Install Flutter and clone this repo.
2. Create your own Firebase project and run `flutterfire configure` to generate `firebase_options.dart`.
3. Enable Email/Password sign-in and Cloud Firestore in Firebase.
4. Set the AI backend URL in `lib/services/ai_service.dart`.
5. Run:

```
flutter pub get
flutter run
```

To make an admin account, change the `role` field of a user document in Firestore from `customer` to `admin`.

## Author

Tayyaba Razzaq
Software Engineering student, University of Gujrat
Email: tayyabamughal861@gmail.com
