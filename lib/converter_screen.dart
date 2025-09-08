// converter_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'currency_service.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController _amountController = TextEditingController();
  String _fromCurrency = 'USD';
  String _toCurrency = 'GHS';
  double _convertedAmount = 0.0;
  bool _isLoading = false;
  bool _isLoadingRates = true;
  bool _isUsingLiveRates = false;

  // Exchange rates - will be populated from API or static
  Map<String, double> _exchangeRates = {};

  // Currency info from service
  late Map<String, String> _currencyNames;
  late Map<String, String> _currencySymbols;

  @override
  void initState() {
    super.initState();
    _currencyNames = CurrencyService.getCurrencyNames();
    _currencySymbols = CurrencyService.getCurrencySymbols();
    _loadExchangeRates();
  }

  // Load exchange rates (try API first, fallback to static)
  Future<void> _loadExchangeRates() async {
    setState(() {
      _isLoadingRates = true;
    });

    try {
      // Check for internet connection before fetching
      bool isOnline = await CurrencyService.hasInternetConnection();

      if (isOnline) {
        Map<String, double>? liveRates = await CurrencyService.fetchLiveRates();

        if (liveRates != null && liveRates.isNotEmpty) {
          setState(() {
            _exchangeRates = liveRates;
            _isUsingLiveRates = true;
            _isLoadingRates = false;
          });

          _showSnackBar('✅ Live rates loaded successfully', Colors.green);
          return;
        }
      }

      // If no internet or failed to fetch, use static
      setState(() {
        _exchangeRates = CurrencyService.getStaticRates();
        _isUsingLiveRates = false;
        _isLoadingRates = false;
      });

      _showSnackBar('📱 Using offline rates', Colors.orange);
    } catch (e) {
      setState(() {
        _exchangeRates = CurrencyService.getStaticRates();
        _isUsingLiveRates = false;
        _isLoadingRates = false;
      });
      _showSnackBar('❌ Failed to load rates, using offline data', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingRates) {
      return Scaffold(
        backgroundColor: const Color(0xFF1B365D),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Color(0xFFFF8C00),
                strokeWidth: 3,
              ),
              SizedBox(height: 20),
              Text(
                'Loading Exchange Rates...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Currency Converter'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadExchangeRates,
            tooltip: 'Refresh rates',
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32, // Account for padding
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header with status indicator
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1B365D), Color(0xFF2C5282)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.currency_exchange,
                              size: 40,
                              color: Color(0xFFFF8C00),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Convert Your Money',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Status indicator
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isUsingLiveRates
                                      ? Icons.wifi
                                      : Icons.wifi_off,
                                  color: _isUsingLiveRates
                                      ? Colors.green
                                      : Colors.orange,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isUsingLiveRates
                                      ? 'Live Rates'
                                      : 'Offline Mode',
                                  style: TextStyle(
                                    color: _isUsingLiveRates
                                        ? Colors.green
                                        : Colors.orange,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Amount Input
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Enter Amount',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _amountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*')),
                              ],
                              decoration: InputDecoration(
                                hintText: '0.00',
                                prefixText:
                                    '${_currencySymbols[_fromCurrency]} ',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF1B365D),
                                    width: 2,
                                  ),
                                ),
                              ),
                              style: const TextStyle(fontSize: 18),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Currency Selection
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'From',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButton<String>(
                                    value: _fromCurrency,
                                    isExpanded: true,
                                    underline: Container(),
                                    // items: _exchangeRates.keys.map((currency) {
                                    items: CurrencyService.getCurrencySymbols()
                                        .keys
                                        .map((currency) {
                                      return DropdownMenuItem<String>(
                                        value: currency,
                                        child: Text(
                                          // '${_currencySymbols[currency]} $currency',
                                          '${_currencySymbols[currency] ?? currency} $currency',
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _fromCurrency = value!;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Swap Button
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            child: GestureDetector(
                              onTap: _swapCurrencies,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF8C00),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.swap_horiz,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),

                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'To',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButton<String>(
                                    value: _toCurrency,
                                    isExpanded: true,
                                    underline: Container(),
                                    // items: _exchangeRates.keys.map((currency) {
                                    items: CurrencyService.getCurrencySymbols()
                                        .keys
                                        .map((currency) {
                                      return DropdownMenuItem<String>(
                                        value: currency,
                                        child: Text(
                                          // '${_currencySymbols[currency]} $currency',
                                          '${_currencySymbols[currency] ?? currency} $currency',
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _toCurrency = value!;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Convert Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _convertCurrency,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF8C00),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text(
                                  'Convert',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Result
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Converted Amount',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${_currencySymbols[_toCurrency]}${_convertedAmount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B365D),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _currencyNames[_toCurrency]!,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Extra bottom padding for scrolling
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _convertCurrency() {
    if (_amountController.text.isEmpty) {
      _showSnackBar('Please enter an amount', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate processing time
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      double amount = double.tryParse(_amountController.text) ?? 0;

      if (amount <= 0) {
        _showSnackBar('Please enter a valid amount', Colors.red);
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Use the CurrencyService to convert
      double convertedAmount = CurrencyService.convertCurrency(
        amount: amount,
        fromCurrency: _fromCurrency,
        toCurrency: _toCurrency,
        rates: _exchangeRates,
      );

      setState(() {
        _convertedAmount = convertedAmount;
        _isLoading = false;
      });

      // Show success message
      String rateType = _isUsingLiveRates ? 'live' : 'offline';
      _showSnackBar('✅ Converted using $rateType rates', Colors.green);
    });
  }

  void _swapCurrencies() {
    setState(() {
      String temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
    });
  }

  void _showSnackBar(String message, Color backgroundColor) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
