import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:travel_ai/config/env/env_config.dart';

class GeminiDatasource {
  Future<List<Map<String, dynamic>>> generateTravelPlans({
    required String destination,
    required int numberOfPeople,
    required int numberOfDays,
    required double budget,
    required DateTime startDate,
  }) async {
    final String apiKey = EnvConfig.geminiApiKey;

    if (apiKey.isEmpty) {
      throw Exception('Falta la API key de Gemini.');
    }

    final GenerativeModel model = GenerativeModel(
      model: 'gemini-2.0-flash-exp',
      apiKey: apiKey,
      generationConfig: GenerationConfig(maxOutputTokens: 8192, temperature: 0.7),
    );

    final double budgetPerPerson = budget / numberOfPeople;
    final int nights = numberOfDays - 1;

    // Generar los 3 planes uno por uno para evitar límite de tokens
    final List<Map<String, dynamic>> allPlans = <Map<String, dynamic>>[];

    final List<Map<String, dynamic>> planConfigs = <Map<String, dynamic>>[
      <String, dynamic>{
        'name': 'Económico',
        'budgetMultiplier': 0.8,
        'description': 'Hostales y Airbnb económicos, restaurantes locales y mercados, transporte público',
      },
      <String, dynamic>{
        'name': 'Ajustado',
        'budgetMultiplier': 0.98,
        'description': 'Hoteles 3★ y Airbnb confortables, restaurantes de rango medio, mix de transporte',
      },
      <String, dynamic>{
        'name': 'Premium',
        'budgetMultiplier': 1.2,
        'description': 'Hoteles 4-5★ y Airbnb de lujo, restaurantes gourmet, transporte privado',
      },
    ];

    for (final Map<String, dynamic> config in planConfigs) {
      final double planBudget = budget * (config['budgetMultiplier'] as double);
      final Map<String, dynamic>? plan = await _generateSinglePlan(
        model: model,
        destination: destination,
        numberOfPeople: numberOfPeople,
        numberOfDays: numberOfDays,
        nights: nights,
        budget: budget,
        planBudget: planBudget,
        budgetPerPerson: budgetPerPerson,
        startDate: startDate,
        planName: config['name'] as String,
        planDescription: config['description'] as String,
      );

      if (plan != null) {
        allPlans.add(plan);
      }
    }

    if (allPlans.isEmpty) {
      throw Exception('No se pudo generar ningún plan de viaje');
    }

    return allPlans;
  }

  Future<Map<String, dynamic>?> _generateSinglePlan({
    required GenerativeModel model,
    required String destination,
    required int numberOfPeople,
    required int numberOfDays,
    required int nights,
    required double budget,
    required double planBudget,
    required double budgetPerPerson,
    required DateTime startDate,
    required String planName,
    required String planDescription,
  }) async {
    final String prompt =
        '''
Eres un experto planificador de viajes. Genera 1 plan de viaje DETALLADO Y COMPLETO para visitar $destination.

📋 INFORMACIÓN DEL VIAJE:
- Destino: $destination
- Viajeros: $numberOfPeople personas
- Duración: $numberOfDays días ($nights noches)
- Fecha de inicio: ${startDate.day}/${startDate.month}/${startDate.year}
- Presupuesto total: S/ $budget (S/ $budgetPerPerson por persona)

🎯 TIPO DE PLAN: $planName

Costo objetivo: S/ ${planBudget.toStringAsFixed(2)}
Características: $planDescription

⏰ DISTRIBUCIÓN HORARIA DE ACTIVIDADES (MUY IMPORTANTE):

Para CADA día incluye:
- MAÑANA (6:00-12:00): 1-2 actividades
- TARDE (12:00-18:00): 1-2 actividades
- NOCHE (18:00-23:00): 1 actividad

Las actividades ALTERNATIVAS deben incluir AL MENOS 3 opciones totales.

🍽️ COMIDAS - 2 OPCIONES POR COMIDA POR DÍA:

Para CADA DÍA del viaje, para desayuno, almuerzo y cena, proporciona EXACTAMENTE 2 restaurantes con:
- Platos TÍPICOS de $destination
- Precios según el tipo de plan (económico/ajustado/premium)
- Ubicaciones específicas

🏨 ALOJAMIENTO - MEZCLA DE OPCIONES:

Incluye AL MENOS:
- 2 opciones de Airbnb (con ubicación y características)
- 2 opciones de Hotel (con categoría de estrellas)

📊 ESTRUCTURA JSON EXACTA:

{
  "planName": "Plan $planName - $destination",
  "description": "$planDescription",
  "budgetCategory": "${planName.toLowerCase()}",
  "startDate": "${startDate.toIso8601String()}",
  "endDate": "ISO8601",

  "dailyPlans": [
        {
          "day": 1,
          "date": "ISO8601",
          "activities": [
            {
              "name": "Nombre de la actividad",
              "description": "Descripción detallada",
              "duration": "1-2 horas",
              "timeOfDay": "mañana|tarde|noche",
              "pricePerPerson": 50.0
            }
            // Mínimo 3-4 actividades por día
          ],
          "alternativeActivities": [
            {
              "name": "Actividad alternativa",
              "description": "Opción diferente",
              "duration": "1-2 horas",
              "timeOfDay": "mañana|tarde|noche",
              "pricePerPerson": 45.0
            }
            // Mínimo 3 alternativas
          ],
          "meals": {
            "breakfast": [
              {
                "restaurantName": "Nombre del restaurante",
                "dishSuggestion": "Plato típico",
                "pricePerPerson": 15.0,
                "location": "Ubicación en $destination",
                "cuisine": "Local"
              }
              // EXACTAMENTE 2 opciones para desayuno de este día
            ],
            "lunch": [
              {
                "restaurantName": "Nombre del restaurante",
                "dishSuggestion": "Plato típico",
                "pricePerPerson": 25.0,
                "location": "Ubicación en $destination",
                "cuisine": "Local"
              }
              // EXACTAMENTE 2 opciones para almuerzo de este día
            ],
            "dinner": [
              {
                "restaurantName": "Nombre del restaurante",
                "dishSuggestion": "Plato típico",
                "pricePerPerson": 35.0,
                "location": "Ubicación en $destination",
                "cuisine": "Local"
              }
              // EXACTAMENTE 2 opciones para cena de este día
            ]
          },
          "estimatedDailyCost": 200.0
        }
        // Repetir para TODOS los días del viaje
      ],
      
      "accommodation": {
        "type": "Descripción general (ej: Hostales y Airbnb económicos)",
        "pricePerNightPerPerson": 60.0,
        "totalPerPerson": ${60.0 * nights},
        "totalNightsCost": ${60.0 * nights * numberOfPeople},
        "recommendations": [
          {
            "name": "Nombre real del lugar",
            "type": "airbnb|hotel",
            "stars": "3|4|5",
            "pricePerNight": 120.0,
            "pricePerNightPerPerson": 60.0,
            "location": "Zona específica de $destination",
            "amenities": "WiFi, Desayuno, Piscina, Gym"
          }
          // Mínimo 4 recomendaciones: 2 Airbnb + 2 Hoteles
        ]
      },
      
      "costBreakdown": {
        "activitiesTotal": 800.0,
        "accommodationTotal": ${60.0 * nights * numberOfPeople},
        "mealsTotal": 720.0,
        "transportTotal": 150.0,
        "contingencyTotal": 167.0,
        "grandTotal": 1837.0
      },

  "totalEstimatedCost": ${planBudget.toStringAsFixed(2)}
}

✅ VALIDACIONES IMPORTANTES:

1. Cada día DEBE tener actividades en los 3 horarios (mañana, tarde, noche)
2. CADA DÍA debe tener su propio objeto "meals" con breakfast/lunch/dinner
3. CADA comida (breakfast/lunch/dinner) debe tener EXACTAMENTE 2 opciones de restaurantes
4. Los restaurantes deben ser lugares REALES o típicos de $destination
5. Los platos deben ser TÍPICOS de la gastronomía de $destination
6. Mínimo 2 Airbnb + 2 Hoteles en accommodation.recommendations
7. El desglose de costos debe sumar correctamente
8. Los precios deben ser realistas para $destination
9. Las fechas deben ser consecutivas desde ${startDate.toIso8601String()}

⚠️ RESPONDE SOLO CON EL JSON VÁLIDO, SIN TEXTO ADICIONAL, SIN MARKDOWN, SIN EXPLICACIONES.

Genera el plan ahora.
''';

    try {
      final GenerateContentResponse response = await model.generateContent(<Content>[Content.text(prompt)]);

      final String? text = response.text;

      if (text == null || text.trim().isEmpty) {
        return null;
      }

      // Limpieza del JSON
      String jsonString = text.trim();
      jsonString = jsonString.replaceAll('```json', '');
      jsonString = jsonString.replaceAll('```', '');
      jsonString = jsonString.trim();

      final int jsonStart = jsonString.indexOf('{');
      if (jsonStart > 0) {
        jsonString = jsonString.substring(jsonStart);
      }

      final dynamic decoded = json.decode(jsonString);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      } else {
        return null;
      }
    } catch (e) {
      print('Error generando plan $planName: $e');
      return null;
    }
  }
}
