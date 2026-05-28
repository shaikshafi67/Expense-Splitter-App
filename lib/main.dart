import 'package:flutter/material.dart';

void main() {
  runApp(const ExpenseSplitterApp());
}

class ExpenseSplitterApp extends StatelessWidget {
  const ExpenseSplitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Splitter',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.green.shade50,
        ),
      ),
      home: const SplitterScreen(),
    );
  }
}

class SplitterScreen extends StatefulWidget {
  const SplitterScreen({super.key});

  @override
  State<SplitterScreen> createState() => _SplitterScreenState();
}

enum SplitType { equal, custom }

class _SplitterScreenState extends State<SplitterScreen> {
  // Controllers
  final TextEditingController _totalAmountController = TextEditingController();
  
  // State Variables
  double _totalAmount = 0.0;
  int _personCount = 2; // Default to 2 people
  SplitType _splitType = SplitType.equal;

  // Stores custom amounts entered by users in Custom mode
  // We use a Map or List to track individual values
  final List<TextEditingController> _customControllers = [];

  @override
  void initState() {
    super.initState();
    _updateControllers();
  }

  // Ensure we have enough controllers for the number of people
  void _updateControllers() {
    // Add new controllers if needed
    while (_customControllers.length < _personCount) {
      _customControllers.add(TextEditingController(text: '0'));
    }
    // Remove extra controllers if needed
    while (_customControllers.length > _personCount) {
      _customControllers.last.dispose();
      _customControllers.removeLast();
    }
  }

  @override
  void dispose() {
    _totalAmountController.dispose();
    for (var controller in _customControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleTotalChange(String value) {
    setState(() {
      _totalAmount = double.tryParse(value) ?? 0.0;
    });
  }

  // Calculate sum of custom entries
  double get _currentCustomSum {
    return _customControllers.fold(0.0, (sum, controller) {
      return sum + (double.tryParse(controller.text) ?? 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Splitter'),
        backgroundColor: Colors.green.shade200,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section 1: Inputs
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(
                      controller: _totalAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Total Bill Amount (\$)',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      onChanged: _handleTotalChange,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Number of People:", style: TextStyle(fontSize: 16)),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: _personCount > 1 
                                  ? () => setState(() {
                                      _personCount--;
                                      _updateControllers();
                                    }) 
                                  : null,
                            ),
                            Text(
                              '$_personCount',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: _personCount < 20
                                  ? () => setState(() {
                                      _personCount++;
                                      _updateControllers();
                                    })
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),

            // Section 2: Split Type Toggle
            SegmentedButton<SplitType>(
              segments: const [
                ButtonSegment(
                  value: SplitType.equal,
                  label: Text('Split Equally'),
                  icon: Icon(Icons.call_split),
                ),
                ButtonSegment(
                  value: SplitType.custom,
                  label: Text('Custom Amount'),
                  icon: Icon(Icons.edit),
                ),
              ],
              selected: {_splitType},
              onSelectionChanged: (Set<SplitType> newSelection) {
                setState(() {
                  _splitType = newSelection.first;
                });
              },
            ),
            
            const SizedBox(height: 20),

            // Section 3: Dynamic List of People
            _splitType == SplitType.equal 
                ? _buildEqualSplitView() 
                : _buildCustomSplitView(),
          ],
        ),
      ),
    );
  }

  Widget _buildEqualSplitView() {
    double splitAmount = _personCount > 0 ? _totalAmount / _personCount : 0;
    double percentage = _personCount > 0 ? 100 / _personCount : 0;

    return Column(
      children: List.generate(_personCount, (index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green,
              child: Text("P${index + 1}", style: const TextStyle(color: Colors.white)),
            ),
            title: Text("Person ${index + 1}"),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "\$${splitAmount.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  "${percentage.toStringAsFixed(1)}%",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCustomSplitView() {
    double remaining = _totalAmount - _currentCustomSum;
    bool isBalanced = remaining.abs() < 0.01;

    return Column(
      children: [
        // Balance Indicator
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isBalanced ? Colors.green.shade100 : Colors.red.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isBalanced ? Icons.check_circle : Icons.warning,
                   color: isBalanced ? Colors.green : Colors.red),
              const SizedBox(width: 10),
              Text(
                isBalanced
                    ? "Fully Allocated"
                    : remaining > 0
                        ? "Remaining: \$${remaining.toStringAsFixed(2)}"
                        : "Over by: \$${remaining.abs().toStringAsFixed(2)}",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isBalanced ? Colors.green.shade800 : Colors.red.shade800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        
        // Editable List
        ...List.generate(_personCount, (index) {
          // Calculate percentage for this specific entry
          double currentVal = double.tryParse(_customControllers[index].text) ?? 0;
          double percent = _totalAmount > 0 ? (currentVal / _totalAmount) * 100 : 0;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    child: Text("P${index + 1}", style: const TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: TextField(
                      controller: _customControllers[index],
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Amount for Person ${index + 1}',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onChanged: (_) => setState(() {}), // Refresh to update calculation
                    ),
                  ),
                  const SizedBox(width: 15),
                  Text(
                    "${percent.toStringAsFixed(1)}%",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}