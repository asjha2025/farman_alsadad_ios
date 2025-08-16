import 'package:farzan_alsadad/clients_financial.dart';
import 'package:farzan_alsadad/employeelist.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farzan_alsadad/expandable_service_card.dart'; // تأكد من المسار الصحيح

class HomeScreen extends StatefulWidget {
  final String clientId;

  const HomeScreen({Key? key, required this.clientId}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String greeting = '';
  String clientName = '';

  // تعريف الألوان الجديدة
  final Color primaryColor = const Color(0xFF2C3E50); // أزرق داكن (Navy Blue)
  final Color accentColor = const Color(0xFF6FD4A5); // **أخضر فاتح جديد**
  final Color softBackgroundColor = const Color(
    0xFFECF0F1,
  ); // رمادي مزرق فاتح (للخلفية السفلية)

  @override
  void initState() {
    super.initState();
    final hour = DateTime.now().hour;
    greeting = hour < 12 ? 'صباح الخير' : 'مساء الخير';
    _refreshData();
  }

  Future<void> _refreshData() async {
    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('clients')
              .doc(widget.clientId)
              .get();
      if (doc.exists) {
        setState(() {
          clientName = doc['name'] ?? '';
        });
      }
    } catch (e) {
      print('Error fetching client data on refresh: $e');
    }
  }

  void navigateToPageStories(String page, String title) async {
    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('clients')
              .doc(widget.clientId)
              .get();
      final clientName = doc['name'] ?? '';
      final clientPhone = doc['phone'] ?? '';

      if (page == 'استشارة') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => EmployeesListScreen(
                  clientName: clientName,
                  clientPhone: clientPhone,
                  serviceType: title,
                ),
          ),
        );
      } else if (page == 'حاسبة التمويل') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => ClientFinancialInfoScreen(
                  clientId: widget.clientId,
                  title: title,
                ),
          ),
        );
      }
    } catch (e) {
      print('Error navigating from story: $e');
    }
  }

  void navigateToServicePage(String page, String title) async {
    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('clients')
              .doc(widget.clientId)
              .get();
      final clientName = doc['name'] ?? '';
      final clientPhone = doc['phone'] ?? '';

      if (page == 'استشارة') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => EmployeesListScreen(
                  clientName: clientName,
                  clientPhone: clientPhone,
                  serviceType: title,
                ),
          ),
        );
      } else if (page == 'حاسبة التمويل') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => ClientFinancialInfoScreen(
                  clientId: widget.clientId,
                  title: title,
                ),
          ),
        );
      }
    } catch (e) {
      print('Error navigating to service page: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true, // توسيط الشعار
        title: Image.asset(
          'assets/logo.png', // شعار التطبيق في المنتصف
          height: 40,
          colorBlendMode: BlendMode.srcATop,
        ),
      ),
      body: Stack(
        // Using Stack to layer elements
        children: [
          // **خلفية الصفحة المقسمة بلونين مع العلامة المائية**
          Column(
            children: [
              Expanded(
                flex: 2, // الجزء العلوي الأزرق الداكن
                child: Container(color: primaryColor),
              ),
              Expanded(
                flex: 3, // الجزء السفلي باللون الفاتح
                child: Container(color: softBackgroundColor),
              ),
            ],
          ),
          // **شعار التطبيق كعلامة مائية في الخلفية السفلية**
          Positioned(
            bottom: -50, // ضبط الموضع
            right: -50, // ضبط الموضع
            child: Opacity(
              opacity: 0.03, // شفافية منخفضة جداً
              child: Transform.scale(
                scale: 1.5, // حجم الشعار
                child: Image.asset(
                  'assets/logo.png', // شعار التطبيق
                  width: 250, // تحديد حجم ثابت
                  height: 250, // تحديد حجم ثابت
                  fit: BoxFit.contain,
                  color:
                      accentColor, // تلوين الشعار باللون الأخضر الفاتح الباهت
                  colorBlendMode: BlendMode.srcATop,
                ),
              ),
            ),
          ),
          // **المحتوى الأساسي فوق الخلفية والعلامة المائية**
          RefreshIndicator(
            onRefresh: _refreshData,
            color: accentColor, // مؤشر التحميل باللون الأخضر الفاتح
            backgroundColor: primaryColor.withOpacity(0.1),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(
                top: kToolbarHeight + 40,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              children: [
                // Greeting Section (على الخلفية الداكنة)
                Text(
                  '👋 $greeting، $clientName',
                  style: TextStyle(
                    color: accentColor, // نص الترحيب باللون الأخضر الفاتح
                    fontSize: 28, // حجم أكبر
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // Stories Section (على الخلفية الداكنة)
                SizedBox(
                  height: 110,
                  child: StreamBuilder<QuerySnapshot>(
                    stream:
                        FirebaseFirestore.instance
                            .collection('stories')
                            .orderBy('created_at', descending: true)
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: CircularProgressIndicator(color: accentColor),
                        );
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'حدث خطأ: ${snapshot.error}',
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text(
                            'لا توجد قصص لعرضها حالياً.',
                            style: TextStyle(
                              color: Colors.white70,
                            ), // نص القصص بلون فاتح
                          ),
                        );
                      }

                      final stories = snapshot.data!.docs;
                      return ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: stories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 15),
                        itemBuilder: (context, index) {
                          final story = stories[index];

                          Widget avatarContent;
                          // يمكن إضافة أيقونات مالية هنا
                          if (story['targetPage'] == 'حاسبة التمويل' &&
                              (story['imageUrl'] ?? '').isEmpty) {
                            avatarContent = Icon(
                              Icons.account_balance_wallet_outlined,
                              color: accentColor,
                              size: 30,
                            ); // أيقونة مالية باللون الأخضر الفاتح
                          } else {
                            avatarContent =
                                (story['imageUrl'] ?? '').isNotEmpty
                                    ? Image.network(
                                      story['imageUrl'],
                                      fit: BoxFit.cover,
                                    )
                                    : Image.asset(
                                      'assets/logo.png',
                                      fit: BoxFit.cover,
                                    ); // استخدام AssetImage أو NetworkImage هنا
                          }

                          return Column(
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(30),
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder:
                                          (_) => AlertDialog(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if ((story['imageUrl'] ?? '')
                                                    .isNotEmpty)
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                    child: Image.network(
                                                      story['imageUrl'],
                                                      height: 150,
                                                      fit: BoxFit.cover,
                                                      loadingBuilder: (
                                                        context,
                                                        child,
                                                        loadingProgress,
                                                      ) {
                                                        if (loadingProgress ==
                                                            null)
                                                          return child;
                                                        return Center(
                                                          child: CircularProgressIndicator(
                                                            value:
                                                                loadingProgress
                                                                            .expectedTotalBytes !=
                                                                        null
                                                                    ? loadingProgress
                                                                            .cumulativeBytesLoaded /
                                                                        loadingProgress
                                                                            .expectedTotalBytes!
                                                                    : null,
                                                            color:
                                                                accentColor, // لون أخضر فاتح للتحميل
                                                          ),
                                                        );
                                                      },
                                                      errorBuilder:
                                                          (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) => Image.asset(
                                                            'assets/logo.png',
                                                            height: 150,
                                                            fit: BoxFit.contain,
                                                          ),
                                                    ),
                                                  ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  story['name'] ?? '',
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  story['details'] ?? '',
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    height: 1.5,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                                const SizedBox(height: 20),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    navigateToPageStories(
                                                      story['targetPage'] ?? '',
                                                      story['name'] ?? '',
                                                    );
                                                  },
                                                  style: ButtonStyle(
                                                    backgroundColor:
                                                        MaterialStateProperty.resolveWith<
                                                          Color
                                                        >((states) {
                                                          if (states.contains(
                                                            MaterialState
                                                                .pressed,
                                                          )) {
                                                            return accentColor
                                                                .withOpacity(
                                                                  0.8,
                                                                );
                                                          }
                                                          return accentColor; // زر أخضر فاتح
                                                        }),
                                                    foregroundColor:
                                                        MaterialStateProperty.all<
                                                          Color
                                                        >(Colors.white),
                                                    padding:
                                                        MaterialStateProperty.all<
                                                          EdgeInsets
                                                        >(
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 28,
                                                            vertical: 12,
                                                          ),
                                                        ),
                                                    shape: MaterialStateProperty.all<
                                                      RoundedRectangleBorder
                                                    >(
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              10,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'التالي',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                    );
                                  },
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: accentColor.withOpacity(
                                          0.7,
                                        ), // إطار أخضر فاتح للقصص
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: ClipOval(
                                      child: Center(child: avatarContent),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: 65,
                                child: Text(
                                  story['name'] ?? '',
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white70, // نص القصص بلون فاتح
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30),

                // Services Title (على الخلفية الفاتحة)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'خدماتنا',
                    style: TextStyle(
                      color: primaryColor, // عنوان الخدمات باللون الأزرق الداكن
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Main Services Cards Section
                StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection('settings_home')
                          .orderBy('created_at', descending: true)
                          .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(color: primaryColor),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'حدث خطأ: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'لا توجد خدمات لعرضها حالياً.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      );
                    }

                    final cards = snapshot.data!.docs;
                    return Column(
                      children:
                          cards.map((doc) {
                            return ExpandableServiceCard(
                              title: doc['title'] ?? '',
                              description: doc['description'] ?? '',
                              imageUrl: doc['imageUrl'] ?? '',
                              onTap:
                                  () => navigateToServicePage(
                                    doc['targetPage'] ?? '',
                                    doc['title'] ?? '',
                                  ),
                              primaryColor: primaryColor,
                              accentColor:
                                  accentColor, // تمرير اللون الأخضر الفاتح كـ accentColor
                            );
                          }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
