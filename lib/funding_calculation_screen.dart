import 'package:farzan_alsadad/employeelist.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FundingCalculationScreen extends StatefulWidget {
  final String clientId;
  final String title;
  final String jobType;
  final double salary;
  final double obligations;

  const FundingCalculationScreen({
    Key? key,
    required this.clientId,
    required this.title,
    required this.jobType,
    required this.salary,
    required this.obligations,
  }) : super(key: key);

  @override
  State<FundingCalculationScreen> createState() =>
      _FundingCalculationScreenState();
}

class _FundingCalculationScreenState extends State<FundingCalculationScreen> {
  final Set<String> selectedSources = {};
  final primaryColor = Color(0xFF814CAF);
  final accentColor = Color(0xFF6FD4A5);

  double getFundingAmount(double multiplier) => widget.salary * multiplier;
  double getInstallment(double percent) => (widget.salary * percent) / 100;

  Future<void> saveOrUpdateFundingResults(
    double totalFunding,
    double totalInstallment,
    double netFunding,
  ) async {
    if (selectedSources.isEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor:
                Colors.transparent, // Make the background transparent
            insetPadding: EdgeInsets.all(
              10,
            ), // Reduce padding around the dialog
            child: Align(
              alignment: Alignment.topCenter, // Position at the top
              child: Container(
                width:
                    MediaQuery.of(context).size.width *
                    0.9, // 90% of screen width
                margin: EdgeInsets.only(top: 20), // Margin from the top
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(
                    0.85,
                  ), // Gentle warning color
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'يرجى اختيار جهة تمويل واحدة على الأقل',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      return;
      return;
    }

    // --- Start of modification ---

    // --- Start of modification ---
    if (netFunding <= 0) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor:
                Colors.transparent, // Make the background transparent
            insetPadding: EdgeInsets.all(
              10,
            ), // Reduce padding around the dialog
            child: Align(
              alignment: Alignment.topCenter, // Position at the top
              child: Container(
                width:
                    MediaQuery.of(context).size.width *
                    0.9, // 90% of screen width
                margin: EdgeInsets.only(top: 20), // Margin from the top
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(
                    0.85,
                  ), // Gentle warning color
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'صافي التمويل أقل من أو يساوي الالتزامات. يرجى اختيار أكثر من جهة للتمويل.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      return;
    }
    // --- End of modification ---

    // --- End of modification ---

    final fundingRef = FirebaseFirestore.instance.collection('funding_results');
    final query =
        await fundingRef
            .where('client_id', isEqualTo: widget.clientId)
            .where('title', isEqualTo: widget.title)
            .get();

    String documentId;

    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update({
        'selected_sources': selectedSources.toList(),
        'total_funding': totalFunding,
        'total_installment': totalInstallment,
        'net_funding': netFunding,
        'updated_at': Timestamp.now(),
      });
      documentId = query.docs.first.id;
    } else {
      final newDoc = await fundingRef.add({
        'client_id': widget.clientId,
        'title': widget.title,
        'job_type': widget.jobType,
        'salary': widget.salary,
        'obligations': widget.obligations,
        'selected_sources': selectedSources.toList(),
        'total_funding': totalFunding,
        'total_installment': totalInstallment,
        'net_funding': netFunding,
        'created_at': Timestamp.now(),
      });
      documentId = newDoc.id;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmployeesListScreen(documentId: documentId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F4FA),
      appBar: AppBar(
        title: Text('حساب التمويل'),
        backgroundColor: primaryColor,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: accentColor.withOpacity(0.15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  'جهات التمويل المتاحة',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: primaryColor,
                  ),
                ),
                subtitle: Text('اختر الجهات لحساب مبلغ التمويل والقسط الشهري'),
              ),
            ),
            SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('funding_sources')
                      .orderBy('created_at', descending: true)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final id = doc.id;
                    final name = doc['name'];
                    final type = doc['type'];
                    final multiplier = doc['multiplier'] + 0.0;
                    final installmentPercent = doc['installment_percent'] + 0.0;
                    final logoUrl =
                        type == 'بنك'
                            ? 'https://cdn-icons-png.flaticon.com/512/4488/4488426.png'
                            : 'https://cdn-icons-png.flaticon.com/512/4299/4299051.png';

                    final isSelected = selectedSources.contains(id);
                    final amount = getFundingAmount(multiplier);
                    final installment = getInstallment(installmentPercent);

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CheckboxListTile(
                        value: isSelected,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              selectedSources.add(id);
                            } else {
                              selectedSources.remove(id);
                            }
                          });
                        },
                        title: Text(
                          name,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('النوع: $type'),
                            Text('التمويل: ${amount.toStringAsFixed(0)} ر.س'),
                            Text(
                              'القسط: ${installment.toStringAsFixed(0)} ر.س',
                            ),
                          ],
                        ),
                        secondary: CircleAvatar(
                          backgroundColor: Colors.white,
                          backgroundImage: NetworkImage(logoUrl),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            FutureBuilder<QuerySnapshot>(
              future:
                  FirebaseFirestore.instance
                      .collection('funding_sources')
                      .get(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return SizedBox();

                final docs = snapshot.data!.docs;
                double totalFunding = 0;
                double totalInstallment = 0;

                for (var doc in docs) {
                  if (selectedSources.contains(doc.id)) {
                    final multiplier = doc['multiplier'] + 0.0;
                    final installmentPercent = doc['installment_percent'] + 0.0;
                    totalFunding += getFundingAmount(multiplier);
                    totalInstallment += getInstallment(installmentPercent);
                  }
                }

                double netFunding = totalFunding - widget.obligations;

                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'البيانات المالية',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: primaryColor,
                            ),
                          ),
                          SizedBox(height: 10),
                          Divider(),
                          SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'إجمالي مبلغ التمويل:',
                                style: TextStyle(fontSize: 16),
                              ),
                              Text(
                                '${totalFunding.toStringAsFixed(2)} ر.س',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'إجمالي القسط الشهري:',
                                style: TextStyle(fontSize: 16),
                              ),
                              Text(
                                '${totalInstallment.toStringAsFixed(2)} ر.س',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Divider(),
                          SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'صافي التمويل بعد الالتزامات:',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                '${netFunding.toStringAsFixed(2)} ر.س',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await saveOrUpdateFundingResults(
                            totalFunding,
                            totalInstallment,
                            netFunding,
                          );
                        },
                        style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.resolveWith<Color>(
                                (states) =>
                                    states.contains(MaterialState.pressed)
                                        ? primaryColor
                                        : accentColor,
                              ),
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
                        child: Text(
                          'التالي',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
