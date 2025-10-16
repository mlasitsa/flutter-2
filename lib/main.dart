import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget with MaterialApp + theme.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CIS 3334 Tip Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      home: const TipHomePage(title: 'CIS 3334 Tip Calculator'),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// StatefulWidget because we recalculate and update UI.
class TipHomePage extends StatefulWidget {
  const TipHomePage({super.key, required this.title});
  final String title;

  @override
  State<TipHomePage> createState() => _TipHomePageState();
}

class _TipHomePageState extends State<TipHomePage> {
  // Controller for the bill amount input
  final TextEditingController billController = TextEditingController();

  // State
  bool _outstandingService = false; // false = normal (15%), true = outstanding (20%)
  double _bill = 0.0;
  double _tip = 0.0;

  // Fixed base percentages
  final double _normalRate = 0.15;
  final double _outstandingRate = 0.20;

  // Simple number input formatter
  final List<TextInputFormatter> _numberOnly = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r'^[0-9]*[.]?[0-9]*$')),
  ];

  @override
  void dispose() {
    billController.dispose();
    super.dispose();
  }

  // Calculate tip when user taps the button
  void _calculateTip() {
    setState(() {
      final text = billController.text.trim();
      _bill = text.isEmpty ? 0.0 : double.parse(text);
      final rate = _outstandingService ? _outstandingRate : _normalRate;
      _tip = _bill * rate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rateLabel = _outstandingService ? '20%' : '15%';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Text(
                'Tip Calculator',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),

              // Bill Amount
              Text('Total Bill Amount', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              TextField(
                controller: billController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _numberOnly,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixText: '\$ ',
                  hintText: 'Enter bill total (e.g. 42.50)',
                ),
              ),

              const SizedBox(height: 16),

              // Service quality 
              Row(
                children: [
                  const Icon(Icons.room_service_outlined),
                  const SizedBox(width: 8),
                  const Text('Outstanding service'),
                  const Spacer(),
                  Switch(
                    value: _outstandingService,
                    onChanged: (val) {
                      setState(() => _outstandingService = val);
                    },
                  ),
                ],
              ),
              Text(
                'Current tip rate: $rateLabel',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 16),

              // Calculate button
              ElevatedButton(
                onPressed: _calculateTip,
                child: const Text('Calculate Tip'),
              ),

              const SizedBox(height: 20),

              // Result
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Tip', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      '\$ ${_tip.toStringAsFixed(2)}',
                      textAlign: TextAlign.left,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Total with tip: \$ ${(_bill + _tip).toStringAsFixed(2)}',
                      textAlign: TextAlign.left,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Rules: Normal = 15%, Outstanding = 20%',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
