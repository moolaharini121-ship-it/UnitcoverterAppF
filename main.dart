import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Unit Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ---------------- CONVERSION FUNCTIONS ----------------

// Length conversion: all values are converted through meters.
double convertLength(double value, String fromUnit, String toUnit) {
  const units = <String, double>{
    'Meters': 1.0,
    'Kilometers': 1000.0,
    'Centimeters': 0.01,
    'Millimeters': 0.001,
    'Miles': 1609.344,
    'Feet': 0.3048,
    'Inches': 0.0254,
  };

  final fromFactor = units[fromUnit];
  final toFactor = units[toUnit];

  if (fromFactor == null || toFactor == null) {
    throw ArgumentError('Invalid length unit');
  }

  return value * fromFactor / toFactor;
}

// Weight conversion: all values are converted through kilograms.
double convertWeight(double value, String fromUnit, String toUnit) {
  const units = <String, double>{
    'Kilograms': 1.0,
    'Grams': 0.001,
    'Milligrams': 0.000001,
    'Pounds': 0.45359237,
    'Ounces': 0.028349523125,
  };

  final fromFactor = units[fromUnit];
  final toFactor = units[toUnit];

  if (fromFactor == null || toFactor == null) {
    throw ArgumentError('Invalid weight unit');
  }

  return value * fromFactor / toFactor;
}

// Temperature conversion: Celsius is used as the base unit.
double convertTemperature(double value, String fromUnit, String toUnit) {
  double celsius;

  switch (fromUnit) {
    case 'Celsius':
      celsius = value;
      break;

    case 'Fahrenheit':
      celsius = (value - 32) * 5 / 9;
      break;

    case 'Kelvin':
      celsius = value - 273.15;
      break;

    default:
      throw ArgumentError('Invalid temperature unit');
  }

  switch (toUnit) {
    case 'Celsius':
      return celsius;

    case 'Fahrenheit':
      return celsius * 9 / 5 + 32;

    case 'Kelvin':
      return celsius + 273.15;

    default:
      throw ArgumentError('Invalid temperature unit');
  }
}

// ---------------- CONVERTER CONFIGURATION ----------------

enum ConversionType { length, weight, temperature }

class ConverterConfig {
  final String title;
  final String icon;
  final List<String> units;
  final ConversionType type;

  const ConverterConfig({
    required this.title,
    required this.icon,
    required this.units,
    required this.type,
  });

  double convert(double value, String fromUnit, String toUnit) {
    switch (type) {
      case ConversionType.length:
        return convertLength(value, fromUnit, toUnit);

      case ConversionType.weight:
        return convertWeight(value, fromUnit, toUnit);

      case ConversionType.temperature:
        return convertTemperature(value, fromUnit, toUnit);
    }
  }
}

const lengthConfig = ConverterConfig(
  title: 'Length Converter',
  icon: '📏',
  type: ConversionType.length,
  units: [
    'Meters',
    'Kilometers',
    'Centimeters',
    'Millimeters',
    'Miles',
    'Feet',
    'Inches',
  ],
);

const weightConfig = ConverterConfig(
  title: 'Weight Converter',
  icon: '⚖️',
  type: ConversionType.weight,
  units: ['Kilograms', 'Grams', 'Milligrams', 'Pounds', 'Ounces'],
);

const temperatureConfig = ConverterConfig(
  title: 'Temperature Converter',
  icon: '🌡️',
  type: ConversionType.temperature,
  units: ['Celsius', 'Fahrenheit', 'Kelvin'],
);

// ---------------- HOME SCREEN ----------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void openConverter(BuildContext context, ConverterConfig config) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ConverterScreen(config: config)),
    );
  }

  Widget menuCard(BuildContext context, ConverterConfig config) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Text(config.icon, style: const TextStyle(fontSize: 35)),
        title: Text(
          config.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('Tap to convert units'),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.deepPurple),
        onTap: () {
          openConverter(context, config);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0FF),
      appBar: AppBar(
        title: const Text(
          'Unit Converter',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Icon(Icons.calculate, size: 90, color: Colors.deepPurple),

            const SizedBox(height: 15),

            const Text(
              'Welcome to Unit Converter',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            const Text(
              'Choose a category to convert units',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),

            const SizedBox(height: 30),

            menuCard(context, lengthConfig),

            const SizedBox(height: 15),

            menuCard(context, weightConfig),

            const SizedBox(height: 15),

            menuCard(context, temperatureConfig),
          ],
        ),
      ),
    );
  }
}

// ---------------- SHARED CONVERTER SCREEN ----------------

class ConverterScreen extends StatefulWidget {
  final ConverterConfig config;

  const ConverterScreen({super.key, required this.config});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController valueController = TextEditingController(
    text: '1',
  );

  late String fromUnit;
  late String toUnit;

  @override
  void initState() {
    super.initState();

    fromUnit = widget.config.units.first;
    toUnit = widget.config.units.length > 1
        ? widget.config.units[1]
        : widget.config.units.first;
  }

  double get inputValue {
    return double.tryParse(valueController.text) ?? 0;
  }

  double get convertedValue {
    return widget.config.convert(inputValue, fromUnit, toUnit);
  }

  @override
  void dispose() {
    valueController.dispose();
    super.dispose();
  }

  // Dropdown Widget
  Widget unitDropdown(String selectedUnit, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: selectedUnit,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Select Unit',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
      items: widget.config.units.map((unit) {
        return DropdownMenuItem<String>(value: unit, child: Text(unit));
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0FF),
      appBar: AppBar(
        title: Text(
          widget.config.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            // Icon
            Center(
              child: Text(
                widget.config.icon,
                style: const TextStyle(fontSize: 70),
              ),
            ),

            const SizedBox(height: 25),

            // Input Value
            const Text(
              'Enter Value',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: valueController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(
                hintText: 'Enter a value',
                prefixIcon: const Icon(Icons.edit, color: Colors.deepPurple),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),

            const SizedBox(height: 25),

            // From Unit
            const Text(
              'From Unit',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            unitDropdown(fromUnit, (value) {
              if (value != null) {
                setState(() {
                  fromUnit = value;
                });
              }
            }),

            const SizedBox(height: 25),

            // Swap Icon
            const Center(
              child: Icon(Icons.swap_vert, size: 45, color: Colors.deepPurple),
            ),

            const SizedBox(height: 25),

            // To Unit
            const Text(
              'To Unit',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            unitDropdown(toUnit, (value) {
              if (value != null) {
                setState(() {
                  toUnit = value;
                });
              }
            }),

            const SizedBox(height: 30),

            // Result Card
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    'Conversion Result',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    '${convertedValue.toStringAsFixed(4)} $toUnit',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Reset Button
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  valueController.text = '1';
                  fromUnit = widget.config.units.first;
                  toUnit = widget.config.units.length > 1
                      ? widget.config.units[1]
                      : widget.config.units.first;
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
