import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TrackPage extends StatefulWidget {
  const TrackPage({super.key});

  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage>
    with TickerProviderStateMixin { // <-- Added for smooth animation support
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool _transportExpanded = false;
  bool _energyExpanded = false;
  bool _foodExpanded = false;
  bool _waterExpanded = false;
  bool _wasteExpanded = false;
  bool _shoppingExpanded = false;

  // Controllers
  final _vehicleTypeController = TextEditingController();
  final _modelController = TextEditingController();
  final _distanceController = TextEditingController();
  final _electricityController = TextEditingController();
  final _gasController = TextEditingController();
  final _foodTypeController = TextEditingController();
  final _quantityController = TextEditingController();
  final _waterTypeController = TextEditingController();
  final _waterQuantityController = TextEditingController();
  final _wasteTypeController = TextEditingController();
  final _wasteWeightController = TextEditingController();
  final _shoppingTypeController = TextEditingController();
  final _shoppingAmountController = TextEditingController();

// Transportation emission factors (kg CO2 per km)
  final Map<String, double> _transportFactors = {
    'Gasoline Car': 0.23,
    'Electric Car': 0.05,
    'Diesel Car': 0.29,
    'Hybrid Car': 0.15,
    'Bike': 0.05,
    'Bicycle': 0.02,
    'Walking': 0.0,
    'Bus': 0.08,
    'Train': 0.06,
    'Metro': 0.04,
  };

// Food emission factors (kg CO2 per kg)
  final Map<String, double> _foodFactors = {
    'Meat (Beef/Lamb)': 27.0,
    'Dairy': 6.0,
    'Poultry': 6.0,
    'Plant-Based Foods': 0.5,
    'Fast Food': 0.9,
  };



// Electricity sources (kg CO2 per kWh)

// Water usage (kg CO2 per litre)
  final Map<String, double> _waterFactors = {
    'Tap Water': 0.0003,
    'Filtered Water': 0.0002,
    'Bottled Water': 0.3,
  };

// Waste type (kg CO2 per kg)
  final Map<String, double> _wasteFactors = {
    'Plastic': 6.0,
    'Paper': 1.5,
    'Organic': 0.3,
    'Glass': 1.2,
    'Metal': 3.0,
  };

// Shopping category (kg CO2 per item)
  final Map<String, double> _shoppingFactors = {
    'Clothing': 15.0,
    'Electronics': 35.0,
    'Furniture': 25.0,
    'Groceries': 5.0,
    'Luxury Items': 50.0,
  };



  static const double electricityFactor = 0.85;
  static const double gasFactor = 2.3;

  // Save to Firestore
  Future<void> _saveActivity(Map<String, dynamic> data) async {
    await _db.collection('activities').add({
      ...data,
      'date': DateTime.now().toIso8601String(),
    });

    // 🩵 Show a modal bottom sheet summary after saving
    if (context.mounted) {
      showModalBottomSheet(
        context: context,
        backgroundColor: const Color(0xFF1E293B),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Icon(Icons.check_circle, color: Colors.green, size: 50),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    "Data Saved Successfully!",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Category: ${data['category']}",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                if (data['name'] != null)
                  Text(
                    "Details: ${data['name']}",
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                Text(
                  "CO₂ Emitted: ${data['carbon'].toStringAsFixed(2)} kg",
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text("Close"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
  }

  // Calculation and save methods (unchanged)
  void _saveTransportation() {
    final vehicle = _vehicleTypeController.text;
    final distance = double.tryParse(_distanceController.text) ?? 0.0;
    final factor = _transportFactors[vehicle] ?? 0.23;
    final carbon = distance * factor;
    _saveActivity({
      'category': 'Transportation',
      'vehicleType': vehicle,
      'model': _modelController.text,
      'distance': distance,
      'carbon': carbon,
      'name': "$vehicle - ${distance.toStringAsFixed(1)} km",
    });
    _vehicleTypeController.clear();
    _modelController.clear();
    _distanceController.clear();
  }

  void _saveEnergy() {
    final electricity = double.tryParse(_electricityController.text) ?? 0.0;
    final gas = double.tryParse(_gasController.text) ?? 0.0;
    final carbon = electricity * electricityFactor + gas * gasFactor;
    _saveActivity({
      'category': 'Energy',
      'electricity': electricity,
      'gas': gas,
      'carbon': carbon,
      'name': "Energy - ${electricity.toStringAsFixed(1)} kWh, ${gas.toStringAsFixed(1)} kg gas",
    });
    _electricityController.clear();
    _gasController.clear();
  }

  void _saveFood() {
    final food = _foodTypeController.text;
    final qty = double.tryParse(_quantityController.text) ?? 0.0;
    final factor = _foodFactors[food] ?? 6.0;
    final carbon = qty * factor;
    _saveActivity({
      'category': 'Food',
      'foodType': food,
      'quantity': qty,
      'carbon': carbon,
      'name': "$food (${qty.toStringAsFixed(1)} kg)",
    });
    _foodTypeController.clear();
    _quantityController.clear();
  }

  void _saveWater() {
    final type = _waterTypeController.text;
    final litres = double.tryParse(_waterQuantityController.text) ?? 0.0;
    final factor = _waterFactors[type] ?? 0.0003;
    final carbon = litres * factor;
    print("Selected type: $type, factor: $factor, litres: $litres, carbon: $carbon");

    _saveActivity({
      'category': 'Water',
      'type': type,
      'litres': litres,
      'carbon': carbon,
      'name': "$type - ${litres.toStringAsFixed(1)} L",
    });
    _waterTypeController.clear();
    _waterQuantityController.clear();
  }

  void _saveWaste() {
    final type = _wasteTypeController.text;
    final kg = double.tryParse(_wasteWeightController.text) ?? 0.0;
    final factor = _wasteFactors[type] ?? 1.8;
    final carbon = kg * factor;
    _saveActivity({
      'category': 'Waste',
      'type': type,
      'weight': kg,
      'carbon': carbon,
      'name': "$type - ${kg.toStringAsFixed(1)} kg",
    });
    _wasteTypeController.clear();
    _wasteWeightController.clear();
  }

  void _saveShopping() {
    final type = _shoppingTypeController.text.trim();
    final item = _shoppingAmountController.text.trim();

    if (type.isEmpty || item.isEmpty) return;

    final factor = _shoppingFactors[type] ?? 0.6;
    final carbon = factor; // assume 1 unit of purchase = factor kg CO2

    _saveActivity({
      'category': 'Shopping',
      'type': type,
      'item': item,
      'carbon': carbon,
      'name': "$item ($type)",
    });

    _shoppingTypeController.clear();
    _shoppingAmountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Track Carbon Footprint"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: ExpansionPanelList(
          animationDuration: const Duration(milliseconds: 500), // 👈 smooth expand
          expansionCallback: (index, isExpanded) {
            setState(() {
              if (index == 0) _transportExpanded = !_transportExpanded;
              if (index == 1) _energyExpanded = !_energyExpanded;
              if (index == 2) _foodExpanded = !_foodExpanded;
              if (index == 3) _waterExpanded = !_waterExpanded;
              if (index == 4) _wasteExpanded = !_wasteExpanded;
              if (index == 5) _shoppingExpanded = !_shoppingExpanded;
            });
          },
          children: [
            _buildAnimatedPanel("Transportation", _transportExpanded, Icons.directions_car,
                _buildTransportationBody(), Colors.green),
            _buildAnimatedPanel("Energy Usage", _energyExpanded, Icons.bolt,
                _buildEnergyBody(), Colors.green),
            _buildAnimatedPanel("Food Consumption", _foodExpanded, Icons.fastfood,
                _buildFoodBody(), Colors.green),
            _buildAnimatedPanel("Water Usage", _waterExpanded, Icons.water_drop,
                _buildWaterBody(), Colors.green),
            _buildAnimatedPanel("Waste Generation", _wasteExpanded, Icons.delete_outline,
                _buildWasteBody(), Colors.green),
            _buildAnimatedPanel("Shopping", _shoppingExpanded, Icons.shopping_bag,
                _buildShoppingBody(), Colors.green),
          ],
        ),
      ),
    );
  }

  // 🔹 Reusable animated panel builder
  ExpansionPanel _buildAnimatedPanel(
      String title,
      bool expanded,
      IconData icon,
      Widget body,
      Color color,
      ) {
    return ExpansionPanel(
      canTapOnHeader: true,
      backgroundColor: const Color(0xFF161B22),
      headerBuilder: (context, _) => Container(
        height: 90, // 🔹 increase this value for taller collapsed panel
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ListTile(
          leading: Icon(icon, color: color),
          title: Text(
            title,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
      body: AnimatedSize(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
        child: expanded
            ? Padding(
          padding: const EdgeInsets.all(16),
          child: body,
        )
            : const SizedBox.shrink(),
      ),
      isExpanded: expanded,
    );
  }

  // Individual bodies
  Widget _buildTransportationBody() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Vehicle Type",
        style: TextStyle(color: Colors.white70, fontSize: 16),
      ),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _vehicleTypeController.text.isEmpty
                ? null
                : _vehicleTypeController.text,
            dropdownColor: const Color(0xFF1E293B),
            iconEnabledColor: Colors.white70,
            hint: const Text(
              "Select Vehicle Type",
              style: TextStyle(color: Colors.white54),
            ),
            items: _transportFactors.keys.map((type) {
              return DropdownMenuItem<String>(
                value: type,
                child: Text(type, style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _vehicleTypeController.text = value ?? '';
              });
            },
          ),
        ),
      ),

      const SizedBox(height: 12),
      _buildInput("Distance Travelled (km)", _distanceController, TextInputType.number),

      const SizedBox(height: 10),
      ElevatedButton.icon(
        onPressed: _saveTransportation,
        icon: const Icon(Icons.save),
        label: const Text("Save Transportation Data"),
      ),
    ],
  );

  Widget _buildEnergyBody() => Column(
    children: [
      _buildInput("Electricity Used (kWh)", _electricityController, TextInputType.number),
      _buildInput("Gas Used (kg)", _gasController, TextInputType.number),
      const SizedBox(height: 10),
      ElevatedButton.icon(
        onPressed: _saveEnergy,
        icon: const Icon(Icons.save),
        label: const Text("Save Energy Data"),
      ),
    ],
  );

  Widget _buildFoodBody() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Food Type",
        style: TextStyle(color: Colors.white70, fontSize: 16),
      ),
      const SizedBox(height: 8),

      // Dropdown Menu
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _foodTypeController.text.isEmpty
                ? null
                : _foodTypeController.text,
            dropdownColor: const Color(0xFF1E293B),
            iconEnabledColor: Colors.white70,
            hint: const Text(
              "Select Food Type",
              style: TextStyle(color: Colors.white54),
            ),
            items: _foodFactors.keys.map((food) {
              return DropdownMenuItem<String>(
                value: food,
                child: Text(
                  food,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _foodTypeController.text = value ?? '';
              });
            },
          ),
        ),
      ),

      const SizedBox(height: 12),
      _buildInput("Quantity (kg)", _quantityController, TextInputType.number),

      const SizedBox(height: 10),
      ElevatedButton.icon(
        onPressed: _saveFood,
        icon: const Icon(Icons.save),
        label: const Text("Save Food Data"),
      ),
    ],
  );

  Widget _buildWaterBody() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Water Usage Type",
        style: TextStyle(color: Colors.white70, fontSize: 16),
      ),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _waterTypeController.text.isEmpty
                ? null
                : _waterTypeController.text,
            dropdownColor: const Color(0xFF1E293B),
            iconEnabledColor: Colors.white70,
            hint: const Text(
              "Select Water Type",
              style: TextStyle(color: Colors.white54),
            ),
            items: _waterFactors.keys.map((type) {
              return DropdownMenuItem<String>(
                value: type,
                child: Text(type, style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _waterTypeController.text = value ?? '';
              });
            },
          ),
        ),
      ),

      const SizedBox(height: 12),
      _buildInput("Litres Used", _waterQuantityController, TextInputType.number),

      const SizedBox(height: 10),
      ElevatedButton.icon(
        onPressed: _saveWater,
        icon: const Icon(Icons.save),
        label: const Text("Save Water Data"),
      ),
    ],
  );

  Widget _buildWasteBody() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Waste Type",
        style: TextStyle(color: Colors.white70, fontSize: 16),
      ),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _wasteTypeController.text.isEmpty
                ? null
                : _wasteTypeController.text,
            dropdownColor: const Color(0xFF1E293B),
            iconEnabledColor: Colors.white70,
            hint: const Text(
              "Select Waste Type",
              style: TextStyle(color: Colors.white54),
            ),
            items: _wasteFactors.keys.map((type) {
              return DropdownMenuItem<String>(
                value: type,
                child: Text(type, style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _wasteTypeController.text = value ?? '';
              });
            },
          ),
        ),
      ),

      const SizedBox(height: 12),
      _buildInput("Weight (kg)", _wasteWeightController, TextInputType.number),

      const SizedBox(height: 10),
      ElevatedButton.icon(
        onPressed: _saveWaste,
        icon: const Icon(Icons.save),
        label: const Text("Save Waste Data"),
      ),
    ],
  );

// 🧩 Shopping items mapped by category
  final Map<String, List<String>> _shoppingItems = {
    'Clothing': ['Shirt', 'Pants', 'Shoes', 'Jacket', 'Dress'],
    'Electronics': ['Mobile', 'Laptop', 'Television', 'Headphones', 'Smartwatch'],
    'Furniture': ['Chair', 'Table', 'Sofa', 'Bed', 'Cupboard'],
    'Groceries': ['Rice', 'Vegetables', 'Fruits', 'Bread', 'Snacks'],
    'Luxury Items': ['Watch', 'Handbag', 'Jewelry', 'Perfume', 'Sunglasses'],
  };

  Widget _buildShoppingBody() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Shopping Type",
        style: TextStyle(color: Colors.white70, fontSize: 16),
      ),
      const SizedBox(height: 8),

      // 🔽 Dropdown for Shopping Category
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              alignment: Alignment.centerLeft, // 👈 Dropdown text aligned left
              value: _shoppingTypeController.text.isEmpty
                  ? null
                  : _shoppingTypeController.text,
              dropdownColor: const Color(0xFF1E293B),
              iconEnabledColor: Colors.white70,
              hint: const Text(
                "Select Shopping Type",
                style: TextStyle(color: Colors.white54),
              ),
              items: _shoppingFactors.keys.map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  alignment: Alignment.centerLeft, // 👈 Items left aligned
                  child: Text(
                    type,
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _shoppingTypeController.text = value ?? '';
                  _shoppingAmountController.clear();
                });
              },
            ),
          ),
        ),
      ),

      const SizedBox(height: 12),

      // 🔽 Dynamic Dropdown for items within selected category
      if (_shoppingTypeController.text.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "What Item Was Bought?",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    alignment: Alignment.centerLeft, // 👈 Left aligned
                    value: _shoppingAmountController.text.isEmpty
                        ? null
                        : _shoppingAmountController.text,
                    dropdownColor: const Color(0xFF1E293B),
                    iconEnabledColor: Colors.white70,
                    hint: const Text(
                      "Select Item",
                      style: TextStyle(color: Colors.white54),
                    ),
                    items: (_shoppingItems[_shoppingTypeController.text] ?? [])
                        .map((item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        alignment: Alignment.centerLeft, // 👈 Left aligned
                        child: Text(
                          item,
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _shoppingAmountController.text = value ?? '';
                      });
                    },
                  ),
                ),
              ),
            ),
          ],
        ),

      const SizedBox(height: 16),
      ElevatedButton.icon(
        onPressed: _saveShopping,
        icon: const Icon(Icons.save),
        label: const Text("Save Shopping Data"),
      ),
    ],
  );

  Widget _buildInput(String label, TextEditingController controller,
      [TextInputType type = TextInputType.text]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextField(
        controller: controller,
        keyboardType: type,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.white24),
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.green),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
