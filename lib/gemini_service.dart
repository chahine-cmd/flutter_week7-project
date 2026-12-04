import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

//----------------------------------
// Gemini AI Recommendation Service
//----------------------------------

class GeminiService {
  // Run with: flutter run --dart-define=GEMINI_API_KEY=your_new_key
  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY');

  // Tried in order. If the first fails, the second is used.
  static const List<String> models = [
    'gemini-3.8-flash',
    'gemini-3.5-flash-lite',
  ];

  // Shown when every attempt fails
  static const String busyMessage = '''
Our Pizza Bot is taking a quick break!

Please try again in a few moments.

In the meantime, why not build your own pizza using our customization options?
''';

  static final Random _random = Random();
  static const List<String> _pizzas = ['Margherita', 'Pepperoni', 'Veggie'];

  static const String _prompt = '''
  You are a pizza ordering assistant.

  Return ONLY valid JSON.

  Use ONLY items from this menu:

  Pizza:
  - Margherita
  - Pepperoni
  - Veggie

  Size:
  - Small
  - Medium
  - Large

  Crust:
  - Thin Crust
  - Thick Crust
  - Cheese Stuffed Crust

  Toppings:
  - Extra Cheese
  - Olive
  - Mushrooms
  - Peppers
  - Pineapple
  - Onions
  - Jalapenos
  - Chicken
  - Beef

  Drink:
  - Pepsi
  - Fanta
  - Sprite
  - Water

  Side:
  - Garlic Bread
  - French Fries
  - Chicken Wings
  - Mozzarella Sticks

  Return exactly this format:

  {
    "pizza":"Pepperoni",
    "size":"Large",
    "crust":"Thin Crust",
    "toppings":["Extra Cheese","Mushrooms"],
    "drink":"Pepsi",
    "side":"Garlic Bread",
    "message":"I recommend this combination because it is one of our most popular meals."
  }

  Return JSON only.
  ''';

/*
  static const String _prompt = '''
You are a friendly pizza shop assistant. Recommend one order.
Reply with ONE short, friendly sentence only, no lists, no markdown, no extra text.

You may ONLY use items from this menu. Never mention anything else:
- Pizza (pick one): Margherita, Pepperoni, Veggie
- Size (pick one): Small, Medium, Large
- Crust (pick one): Thin Crust, Thick Crust, Cheese Stuffed Crust
- Toppings (pick two): Extra Cheese, Olive, Mushrooms, Peppers, Pineapple, Onions, Jalapenos, Chicken, Beef
- Drink (pick one): Pepsi, Fanta, Sprite, Water
- Side (pick one): Garlic Bread, French Fries, Chicken Wings, Mozzarella Sticks

Include the pizza, size, crust, two toppings, a drink and a side.
Use the exact item names from the menu.
Vary your choices each time.
''';
*/


  static bool _isRetryable(Object e) {
    final msg = e.toString().toLowerCase();
    return e is TimeoutException ||
        msg.contains('503') ||
        msg.contains('unavailable') ||
        msg.contains('overloaded') ||
        msg.contains('high demand');
  }

  static Future<String> getPizzaRecommendation() async {
    if (apiKey.isEmpty) {
      debugPrint('Gemini: API key is empty. Did you pass --dart-define?');
    }

    for (final modelName in models) {
      for (var attempt = 1; attempt <= 2; attempt++) {
        try {
          final model = GenerativeModel(
            model: modelName,
            apiKey: apiKey,
            generationConfig: GenerationConfig(temperature: 1.2),
          );

          // Random starting pizza so replies differ between taps
          final starter = _pizzas[_random.nextInt(_pizzas.length)];
          final prompt = '$_prompt\nBuild this order around a $starter pizza.';

          final response = await model
              .generateContent([Content.text(prompt)])
              .timeout(const Duration(seconds: 15));

          final text = response.text;
          print('GEMINI RAW RESPONSE:');
          print(text);

          if (text != null && text.isNotEmpty) {
          return text.replaceAll('*', '').trim();
          }
          /*  
          final text = response.text;
          if (text != null && text.isNotEmpty) {
            return text.replaceAll('*', '').trim();
          }
          */

        } catch (e) {
          debugPrint('Gemini [$modelName, attempt $attempt]: $e');
          if (!_isRetryable(e)) break; // quota/key/model error: try next model
          await Future.delayed(Duration(seconds: 2 * attempt));
        }
      }
    }

    return busyMessage;
  }
}

// new API key, 3.8 was valid, single-attempt code?
/*
import 'package:google_generative_ai/google_generative_ai.dart';

//----------------------------------
// Gemini AI Recommendation Service
//----------------------------------

class GeminiService {

  static const String apiKey = 'I removed the API key - secret issue pushing to Git;

  

    
  static Future<String> getPizzaRecommendation() async {
    try {
      final model = GenerativeModel(
        model: 'gemini-3.8-flash',
        apiKey: apiKey,
      );

      final prompt = '''
      A customer is visiting a pizza shop.
      Recommend:
      1. A pizza
      2. A size
      3. A crust
      4. Two toppings
      5. A drink
      6. A side item
      Keep the response short and friendly.
      ''';

      final response = await model.generateContent([Content.text(prompt)]).timeout(
        const Duration(seconds: 60),
      );

      return response.text ?? 'No recommendation available.';

      /*} catch (e) {
          print('Gemini Error: $e');

          return 'Gemini Error:\n\n$e'; */
        

    } catch (e) {
        print('Gemini Error: $e');

        return '''
      Our Pizza Bot is taking a quick break!

      Please try again in a few moments.

      In the meantime, why not build your own pizza using our customization options?


      ''';
    }
  }
}
*/