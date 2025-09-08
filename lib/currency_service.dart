// // // currency_service.dart
// // import 'dart:convert';
// // import 'package:http/http.dart' as http;

// // class CurrencyService {
// //   // Your CurrencyAPI.com API key
// //   static const String _apiKey =
// //       'cur_live_Aten0xn7cYQTIjm8VecGgD3pW5nPy8j2iIQ7dDhQ';
// //   static const String _baseUrl = 'https://api.currencyapi.com/v3/latest';

// //   // Static backup rates (fallback when API fails)
// //   static final Map<String, double> _staticRates = {
// //     'USD': 1.0,
// //     'EUR': 0.85,
// //     'GBP': 0.73,
// //     'GHS': 12.50,
// //     'NGN': 462.0,
// //     'JPY': 110.0,
// //     'CAD': 1.25,
// //     'AUD': 1.35,
// //   };

// //   // Check if device has internet connection by making a test request
// //   static Future<bool> hasInternetConnection() async {
// //     try {
// //       final response = await http.get(
// //         Uri.parse('$_baseUrl?apikey=$_apiKey&base_currency=USD'),
// //         headers: {'Accept': 'application/json'},
// //       ).timeout(const Duration(seconds: 5));

// //       return response.statusCode == 200;
// //     } catch (e) {
// //       print('Internet check failed: $e');
// //       return false;
// //     }
// //   }

// //   // Fetch live exchange rates from CurrencyAPI.com
// //   static Future<Map<String, double>?> fetchLiveRates(
// //       {String baseCurrency = 'USD'}) async {
// //     try {
// //       // Check internet connection first
// //       bool hasInternet = await hasInternetConnection();
// //       if (!hasInternet) {
// //         print('❌ No internet connection - using static rates');
// //         return _staticRates;
// //       }

// //       print('🌐 Fetching LIVE rates from CurrencyAPI.com...');

// //       // Build API URL with your API key
// //       final apiUrl = '$_baseUrl?apikey=$_apiKey&base_currency=$baseCurrency';
// //       print(
// //           '📡 API URL: $_baseUrl?apikey=***[HIDDEN]***&base_currency=$baseCurrency');

// //       // Make API request to CurrencyAPI.com
// //       final response = await http.get(
// //         Uri.parse(apiUrl),
// //         headers: {
// //           'Accept': 'application/json',
// //           'Content-Type': 'application/json',
// //         },
// //       ).timeout(const Duration(seconds: 15));

// //       print('📊 API Response Status: ${response.statusCode}');

// //       if (response.statusCode == 200) {
// //         final data = json.decode(response.body);

// //         print('📦 API Response Keys: ${data.keys}');
// //         print('✅ API call successful!');

// //         // CurrencyAPI.com returns data in 'data' field
// //         if (data.containsKey('data')) {
// //           final ratesData = data['data'] as Map<String, dynamic>;
// //           print('💰 Found ${ratesData.length} currencies in response');

// //           // Extract rates from the data
// //           final Map<String, double> rates = {};

// //           // Add base currency
// //           rates[baseCurrency] = 1.0;

// //           // Process each currency
// //           ratesData.forEach((currencyCode, currencyData) {
// //             if (currencyData is Map && currencyData.containsKey('value')) {
// //               final rate = (currencyData['value'] as num).toDouble();
// //               rates[currencyCode] = rate;
// //               print('💱 $currencyCode: $rate');
// //             }
// //           });

// //           print('🎯 Final rates extracted:');
// //           print('   USD: ${rates['USD']}');
// //           print('   EUR: ${rates['EUR']}');
// //           print('   GBP: ${rates['GBP']}');
// //           print('   GHS: ${rates['GHS']}');
// //           print('   NGN: ${rates['NGN']}');
// //           print('   JPY: ${rates['JPY']}');
// //           print('   CAD: ${rates['CAD']}');
// //           print('   AUD: ${rates['AUD']}');

// //           print('🆚 Comparison with static rates:');
// //           if (rates['EUR'] != null)
// //             print(
// //                 '   EUR: LIVE=${rates['EUR']} vs STATIC=${_staticRates['EUR']}');
// //           if (rates['GHS'] != null)
// //             print(
// //                 '   GHS: LIVE=${rates['GHS']} vs STATIC=${_staticRates['GHS']}');
// //           if (rates['NGN'] != null)
// //             print(
// //                 '   NGN: LIVE=${rates['NGN']} vs STATIC=${_staticRates['NGN']}');

// //           // Ensure we have all required currencies
// //           final requiredCurrencies = _staticRates.keys;
// //           for (String currency in requiredCurrencies) {
// //             if (!rates.containsKey(currency)) {
// //               print('⚠️  Missing $currency, using static rate');
// //               rates[currency] = _staticRates[currency]!;
// //             }
// //           }

// //           print('✅ SUCCESSFULLY LOADED LIVE RATES FROM CURRENCYAPI.COM! 🎉');
// //           return rates;
// //         } else {
// //           print('❌ No "data" field in API response');
// //           print('Response structure: ${data.toString()}');
// //           return _staticRates;
// //         }
// //       } else {
// //         print('❌ API request failed with status: ${response.statusCode}');
// //         print('Response body: ${response.body}');

// //         // Check if it's an API key issue
// //         if (response.statusCode == 401) {
// //           print('🔑 Possible API key issue - check your key');
// //         } else if (response.statusCode == 429) {
// //           print('⏰ Rate limit exceeded - using static rates');
// //         }

// //         return _staticRates;
// //       }
// //     } catch (e) {
// //       print('❌ Error fetching live rates: $e');
// //       print('📱 Falling back to static rates');
// //       return _staticRates;
// //     }
// //   }

// //   // Convert currency amount
// //   static double convertCurrency({
// //     required double amount,
// //     required String fromCurrency,
// //     required String toCurrency,
// //     required Map<String, double> rates,
// //   }) {
// //     try {
// //       // Get exchange rates
// //       double fromRate = rates[fromCurrency] ?? 1.0;
// //       double toRate = rates[toCurrency] ?? 1.0;

// //       // Convert via USD (base currency)
// //       double usdAmount = amount / fromRate;
// //       double convertedAmount = usdAmount * toRate;

// //       print('🔄 Converting $amount $fromCurrency to $toCurrency');
// //       print('📊 Rates: $fromCurrency=$fromRate, $toCurrency=$toRate');
// //       print('💰 Result: $convertedAmount $toCurrency');

// //       return convertedAmount;
// //     } catch (e) {
// //       print('❌ Error in currency conversion: $e');
// //       return 0.0;
// //     }
// //   }

// //   // Get static rates (backup)
// //   static Map<String, double> getStaticRates() {
// //     print('📱 Using static/offline rates');
// //     return Map.from(_staticRates);
// //   }

// //   // Currency display info
// //   static Map<String, String> getCurrencyNames() {
// //     return {
// //       'USD': 'US Dollar',
// //       'EUR': 'Euro',
// //       'GBP': 'British Pound',
// //       'GHS': 'Ghana Cedis',
// //       'NGN': 'Nigerian Naira',
// //       'JPY': 'Japanese Yen',
// //       'CAD': 'Canadian Dollar',
// //       'AUD': 'Australian Dollar',
// //     };
// //   }

// //   static Map<String, String> getCurrencySymbols() {
// //     return {
// //       'USD': '\$',
// //       'EUR': '€',
// //       'GBP': '£',
// //       'GHS': '₵',
// //       'NGN': '₦',
// //       'JPY': '¥',
// //       'CAD': 'C\$',
// //       'AUD': 'A\$',
// //     };
// //   }
// // }

// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class CurrencyService {
//   // CurrencyAPI.com API key
//   static const String _apiKey =
//       'cur_live_Aten0xn7cYQTIjm8VecGgD3pW5nPy8j2iIQ7dDhQ';
//   static const String _baseUrl = 'https://api.currencyapi.com/v3/latest';

//   // Static backup rates (fallback when API fails)
//   static final Map<String, double> _staticRates = {
//     'USD': 1.0,
//     'EUR': 0.85,
//     'GBP': 0.73,
//     'GHS': 12.50,
//     'NGN': 462.0,
//     'JPY': 110.0,
//     'CAD': 1.25,
//     'AUD': 1.35,
//     'ZAR': 18.5,
//     'INR': 83.0,
//     'CNY': 7.3,
//     'BRL': 5.0,
//     'CHF': 0.9,
//     'SEK': 10.5,
//     'NOK': 10.2,
//     'MXN': 17.2,
//     'NZD': 1.6,
//     'SGD': 1.37,
//     'HKD': 7.82,
//   };

//   static Future<bool> hasInternetConnection() async {
//     try {
//       final response = await http
//           .get(
//             Uri.parse('$_baseUrl?apikey=$_apiKey&base_currency=USD'),
//           )
//           .timeout(const Duration(seconds: 5));
//       return response.statusCode == 200;
//     } catch (e) {
//       print('Internet check failed: $e');
//       return false;
//     }
//   }

//   static Future<Map<String, double>?> fetchLiveRates(
//       {String baseCurrency = 'USD'}) async {
//     try {
//       final apiUrl = '$_baseUrl?apikey=$_apiKey&base_currency=$baseCurrency';
//       final response = await http.get(
//         Uri.parse(apiUrl),
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//         },
//       ).timeout(const Duration(seconds: 15));

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);

//         if (data.containsKey('data')) {
//           final ratesData = data['data'] as Map<String, dynamic>;
//           final Map<String, double> rates = {baseCurrency: 1.0};

//           ratesData.forEach((currencyCode, currencyData) {
//             if (currencyData is Map && currencyData.containsKey('value')) {
//               rates[currencyCode] = (currencyData['value'] as num).toDouble();
//             }
//           });

//           // Fill missing with static rates
//           for (String currency in _staticRates.keys) {
//             rates.putIfAbsent(currency, () => _staticRates[currency]!);
//           }

//           return rates;
//         }
//       }

//       return null;
//     } catch (e) {
//       print('Error fetching live rates: $e');
//       return null;
//     }
//   }

//   static double convertCurrency({
//     required double amount,
//     required String fromCurrency,
//     required String toCurrency,
//     required Map<String, double> rates,
//   }) {
//     try {
//       double fromRate = rates[fromCurrency] ?? 1.0;
//       double toRate = rates[toCurrency] ?? 1.0;
//       double usdAmount = amount / fromRate;
//       double convertedAmount = usdAmount * toRate;
//       return convertedAmount;
//     } catch (e) {
//       print('Conversion error: $e');
//       return 0.0;
//     }
//   }

//   static Map<String, double> getStaticRates() {
//     return Map.from(_staticRates);
//   }

//   static Map<String, String> getCurrencyNames() {
//     return {
//       'USD': 'US Dollar',
//       'EUR': 'Euro',
//       'GBP': 'British Pound',
//       'GHS': 'Ghana Cedis',
//       'NGN': 'Nigerian Naira',
//       'JPY': 'Japanese Yen',
//       'CAD': 'Canadian Dollar',
//       'AUD': 'Australian Dollar',
//       'ZAR': 'South African Rand',
//       'INR': 'Indian Rupee',
//       'CNY': 'Chinese Yuan',
//       'BRL': 'Brazilian Real',
//       'CHF': 'Swiss Franc',
//       'SEK': 'Swedish Krona',
//       'NOK': 'Norwegian Krone',
//       'MXN': 'Mexican Peso',
//       'NZD': 'New Zealand Dollar',
//       'SGD': 'Singapore Dollar',
//       'HKD': 'Hong Kong Dollar',
//     };
//   }

//   static Map<String, String> getCurrencySymbols() {
//     return {
//       'USD': '\$',
//       'EUR': '€',
//       'GBP': '£',
//       'GHS': '₵',
//       'NGN': '₦',
//       'JPY': '¥',
//       'CAD': 'C\$',
//       'AUD': 'A\$',
//       'ZAR': 'R',
//       'INR': '₹',
//       'CNY': '¥',
//       'BRL': 'R\$',
//       'CHF': 'CHF',
//       'SEK': 'kr',
//       'NOK': 'kr',
//       'MXN': '\$',
//       'NZD': 'NZ\$',
//       'SGD': 'S\$',
//       'HKD': 'HK\$',
//     };
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const String _apiKey =
      'cur_live_Aten0xn7cYQTIjm8VecGgD3pW5nPy8j2iIQ7dDhQ';
  static const String _baseUrl = 'https://api.currencyapi.com/v3/latest';

  // Only support these currencies
  static final List<String> _supportedCurrencies = [
    'USD',
    'EUR',
    'GBP',
    'GHS',
    'NGN',
    'JPY',
    'CAD',
    'AUD',
  ];

  static final Map<String, double> _staticRates = {
    'USD': 1.0,
    'EUR': 0.85,
    'GBP': 0.73,
    'GHS': 12.50,
    'NGN': 462.0,
    'JPY': 110.0,
    'CAD': 1.25,
    'AUD': 1.35,
  };

  static Future<bool> hasInternetConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl?apikey=$_apiKey&base_currency=USD'),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      print('Internet check failed: $e');
      return false;
    }
  }

  static Future<Map<String, double>?> fetchLiveRates(
      {String baseCurrency = 'USD'}) async {
    try {
      final apiUrl = '$_baseUrl?apikey=$_apiKey&base_currency=$baseCurrency';
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.containsKey('data')) {
          final ratesData = data['data'] as Map<String, dynamic>;
          final Map<String, double> rates = {baseCurrency: 1.0};

          ratesData.forEach((currencyCode, currencyData) {
            if (_supportedCurrencies.contains(currencyCode) &&
                currencyData is Map &&
                currencyData.containsKey('value')) {
              rates[currencyCode] = (currencyData['value'] as num).toDouble();
            }
          });

          // Add missing supported currencies from static rates
          for (String currency in _supportedCurrencies) {
            rates.putIfAbsent(currency, () => _staticRates[currency]!);
          }

          return rates;
        }
      }

      return null;
    } catch (e) {
      print('Error fetching live rates: $e');
      return null;
    }
  }

  static double convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
    required Map<String, double> rates,
  }) {
    try {
      double fromRate = rates[fromCurrency] ?? 1.0;
      double toRate = rates[toCurrency] ?? 1.0;
      double usdAmount = amount / fromRate;
      return usdAmount * toRate;
    } catch (e) {
      print('Conversion error: $e');
      return 0.0;
    }
  }

  static Map<String, double> getStaticRates() {
    return Map.from(_staticRates);
  }

  static Map<String, String> getCurrencyNames() {
    return {
      'USD': 'US Dollar',
      'EUR': 'Euro',
      'GBP': 'British Pound',
      'GHS': 'Ghana Cedis',
      'NGN': 'Nigerian Naira',
      'JPY': 'Japanese Yen',
      'CAD': 'Canadian Dollar',
      'AUD': 'Australian Dollar',
    };
  }

  static Map<String, String> getCurrencySymbols() {
    return {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'GHS': '₵',
      'NGN': '₦',
      'JPY': '¥',
      'CAD': 'C\$',
      'AUD': 'A\$',
    };
  }
}
