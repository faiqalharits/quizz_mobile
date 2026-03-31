import 'package:flutter/material.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  double _bmiResult = 0;
  String _status = "";

  final Color primaryDark = const Color(0xFF1A237E); // Navy
  final Color accentColor = const Color(0xFFE65100); // Burnt Orange
  final Color bgLight = const Color(0xFFFBFBFB);

  void _calculateBMI() {
    double? height = double.tryParse(_heightController.text);
    double? weight = double.tryParse(_weightController.text);

    if (height != null && weight != null && height > 0) {
      setState(() {
        _bmiResult = weight / ((height / 100) * (height / 100));

        if (_bmiResult < 18.5) {
          _status = "Underweight";
        } else if (_bmiResult < 25) {
          _status = "Normal Range";
        } else if (_bmiResult < 30) {
          _status = "Overweight";
        } else {
          _status = "Obese";
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid height and weight")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Icon(Icons.menu_open_rounded, color: primaryDark),
        title: Text(
          'HEALTH ATELIER',
          style: TextStyle(color: primaryDark, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: primaryDark,
              radius: 15,
              child: const Icon(Icons.person, size: 16, color: Colors.white),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Body Mass\nIndex.",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: primaryDark,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.only(left: 15),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: accentColor, width: 4)),
              ),
              child: Text(
                "Refine your physical equilibrium through architectural precision. Use our tailored diagnostic tools.",
                style: TextStyle(color: primaryDark.withOpacity(0.6), fontSize: 15),
              ),
            ),
            const SizedBox(height: 40),

            // Input Height
            _buildInputBox(
              title: "DIMENSIONS",
              label: "Height (cm)",
              controller: _heightController,
              icon: Icons.height,
            ),
            const SizedBox(height: 20),

            // Input Weight
            _buildInputBox(
              title: "MASS",
              label: "Weight (kg)",
              controller: _weightController,
              icon: Icons.monitor_weight_outlined,
            ),
            const SizedBox(height: 35),

            // Tombol Hitung (Warna Navy)
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _calculateBMI,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.analytics_outlined, color: Colors.white),
                    SizedBox(width: 10),
                    Text("Calculate Result", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 35),

            // Tampilan Hasil (Hanya muncul jika sudah dihitung)
            if (_bmiResult > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(color: primaryDark.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("CURRENT INDEX",
                        style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                    const SizedBox(height: 5),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(_bmiResult.toStringAsFixed(1),
                            style: TextStyle(fontSize: 50, fontWeight: FontWeight.w900, color: primaryDark)),
                        const SizedBox(width: 8),
                        Text("kg/m²", style: TextStyle(color: primaryDark.withOpacity(0.4), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border(left: BorderSide(color: accentColor, width: 5)),
                      ),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("STATUS", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: accentColor)),
                              Text(_status, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDark)),
                            ],
                          ),
                          const Spacer(),
                          Icon(Icons.check_circle_rounded, color: accentColor, size: 30),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk Kotak Input
  Widget _buildInputBox({required String title, required String label, required TextEditingController controller, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: primaryDark.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 11)),
              Icon(icon, color: accentColor, size: 18),
            ],
          ),
          const SizedBox(height: 5),
          Text(label, style: TextStyle(color: primaryDark.withOpacity(0.5), fontSize: 13)),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryDark),
            decoration: const InputDecoration(
              hintText: "0",
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}