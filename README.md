# Smart Pizza Shop
Smart Pizza Shop is a Flutter-based mobile application that enables users to customize and order pizzas through an interactive and user-friendly interface. The application demonstrates modern mobile development practices through the integration of Flutter, Provider state management, Firebase Cloud Firestore, and Google Gemini AI recommendations.

## Features
- Browse available pizza options
- Customize pizza size, crust, toppings, drinks, and side items
- Add multiple customized pizzas to a shopping cart
- View a dynamic cart badge and order summary
- Store completed orders in Firebase Cloud Firestore
- Receive AI-generated pizza recommendations using Google Gemini
- Automatic fallback recommendations when the AI service is unavailable

## Technologies Used
- Flutter
- Dart
- Provider
- Firebase Cloud Firestore
- FlutterFire
- Google Gemini API

## Application Structure
- Menu Screen: Browse available pizza options
- Customize Screen: Customize pizzas, drinks, and side items
- Cart Screen: Review and manage selected orders
- Confirmation Screen: Display successful order confirmation

## AI Recommendation Feature
The application integrates Google Gemini AI to generate pizza recommendations.
To improve reliability, the implementation includes:
- Retry logic
- Timeout handling
- Exception handling
- Alternative model fallback
- Local recommendation fallback when Gemini is unavailable

## Firebase Integration
Completed orders are stored in Firebase Cloud Firestore and include:
- Pizza details
- Selected customization options
- Order timestamp information
This allows order data to persist beyond the current application session.



