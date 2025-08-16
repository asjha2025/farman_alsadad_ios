import 'package:farzan_alsadad/funding_calculation_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClientFinancialInfoScreen extends StatefulWidget {
  final String clientId;
  final String title;

  const ClientFinancialInfoScreen({
    Key? key,
    required this.clientId,
    required this.title,
  }) : super(key: key);

  @override
  _ClientFinancialInfoScreenState createState() =>
      _ClientFinancialInfoScreenState();
}

class _ClientFinancialInfoScreenState extends State<ClientFinancialInfoScreen> {
  final List<String> saudiBanks = [
    'البنك الأهلي السعودي (SNB)',
    'مصرف الراجحي',
    'بنك الرياض',
    'البنك السعودي الفرنسي',
    'بنك الجزيرة',
    'البنك العربي الوطني',
    'بنك البلاد',
    'بنك الإنماء',
    'البنك السعودي للاستثمار',
    'مجموعة سيتي بنك السعودية',
    'دويتشه بنك السعودية',
    'جي بي مورغان تشيس بنك (فرع الرياض)',
    'بنك عمان العربي (فرع الرياض)',
    'BNP باريبا السعودية',
    // Add any other banks you need
  ];

  String? selectedBank;
  final _formKey = GlobalKey<FormState>();

  String selectedJobType = 'قطاع خاص';
  final salaryController = TextEditingController();
  final obligationsController = TextEditingController();
  final lastSalaryController = TextEditingController();
  final bankController =
      TextEditingController(); // This controller is not used with DropdownButtonFormField

  final primaryColor = Color(0xFF814CAF);
  final accentColor = Color(0xFF6FD4A5);

  bool _isLoading = false; // Added state variable for loading indicator

  Future<void> saveClientData() async {
    await FirebaseFirestore.instance.collection('clients_financial').add({
      'client_id': widget.clientId,
      'title': widget.title,
      'job_type': selectedJobType,
      'salary': salaryController.text.trim(),
      'obligations': obligationsController.text.trim(),
      'last_salary': lastSalaryController.text.trim(),
      'bank': selectedBank, // Use selectedBank directly from Dropdown
      'created_at': Timestamp.now(),
    });
  }

  void handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Set loading to true when starting the process
      });

      try {
        await saveClientData();

        final salary = double.parse(salaryController.text.trim());
        final obligations = double.parse(obligationsController.text.trim());

        // Optional: Add a small delay for better visual feedback if needed
        // await Future.delayed(Duration(milliseconds: 500));

        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => FundingCalculationScreen(
                  clientId: widget.clientId,
                  title: widget.title,
                  jobType: selectedJobType,
                  salary: salary,
                  obligations: obligations,
                ),
          ),
        );
      } catch (e) {
        // Handle potential errors during Firestore save
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء حفظ البيانات: $e')),
        );
      } finally {
        setState(() {
          _isLoading =
              false; // Set loading to false when the process is complete (success or error)
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F4FA),
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: primaryColor,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedJobType,
                      decoration: InputDecoration(
                        labelText: 'جهة العمل',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items:
                          ['قطاع خاص', 'موظف حكومي', 'عسكري']
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => setState(() => selectedJobType = value!),
                    ),
                    SizedBox(height: 15),
                    TextFormField(
                      controller: salaryController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'الراتب الكامل',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'أدخل الراتب';
                        if (double.tryParse(value) == null)
                          return 'الرجاء إدخال أرقام فقط';
                        return null;
                      },
                    ),
                    SizedBox(height: 15),
                    TextFormField(
                      controller: obligationsController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'مبلغ سداد الالتزامات',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'أدخل مبلغ الالتزامات';
                        if (double.tryParse(value) == null)
                          return 'الرجاء إدخال أرقام فقط';
                        return null;
                      },
                    ),
                    SizedBox(height: 15),
                    TextFormField(
                      controller: lastSalaryController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'آخر راتب تم نزوله',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'أدخل آخر راتب';
                        if (double.tryParse(value) == null)
                          return 'الرجاء إدخال أرقام فقط';
                        return null;
                      },
                    ),
                    SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: selectedBank,
                      decoration: InputDecoration(
                        labelText: 'البنك الذي ينزل عليه الراتب',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      hint: const Text('اختر البنك'),
                      isExpanded: true,
                      items:
                          saudiBanks.map((String bank) {
                            return DropdownMenuItem<String>(
                              value: bank,
                              child: Text(bank),
                            );
                          }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedBank = newValue;
                        });
                      },
                      validator:
                          (value) =>
                              value == null || value.isEmpty
                                  ? 'الرجاء اختيار البنك'
                                  : null,
                    ),
                    const SizedBox(height: 20),

                    SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            _isLoading
                                ? null
                                : handleSubmit, // Disable button if loading
                        style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.resolveWith<Color>((
                                states,
                              ) {
                                if (states.contains(MaterialState.pressed) ||
                                    states.contains(MaterialState.disabled)) {
                                  return primaryColor.withOpacity(
                                    0.7,
                                  ); // Adjust color when pressed or disabled
                                }
                                return accentColor; // Default color
                              }),
                          padding: MaterialStateProperty.all<EdgeInsets>(
                            EdgeInsets.symmetric(vertical: 14),
                          ),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                          foregroundColor: MaterialStateProperty.all<Color>(
                            Colors.white,
                          ),
                        ),
                        child:
                            _isLoading
                                ? const CircularProgressIndicator(
                                  color: Colors.white,
                                ) // Show loading indicator
                                : const Text(
                                  'التالي',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
