// lib/expandable_service_card.dart
import 'package:flutter/material.dart';

class ExpandableServiceCard extends StatefulWidget {
  final String title;
  final String description;
  final String imageUrl;
  final VoidCallback onTap;
  final Color primaryColor; // أزرق داكن
  final Color accentColor; // أخضر فاتح جديد

  const ExpandableServiceCard({
    Key? key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.onTap,
    required this.primaryColor,
    required this.accentColor,
  }) : super(key: key);

  @override
  _ExpandableServiceCardState createState() => _ExpandableServiceCardState();
}

class _ExpandableServiceCardState extends State<ExpandableServiceCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white, // خلفية البطاقة بيضاء
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: widget.accentColor.withOpacity(0.3),
            width: 0.5,
          ), // حد أخضر فاتح خفيف
          boxShadow: [
            BoxShadow(
              color: widget.primaryColor.withOpacity(0.08), // ظل بلون أزرق داكن
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: widget.accentColor.withOpacity(
                    0.1,
                  ), // خلفية الأيقونة/الصورة أخضر فاتح باهتة
                  backgroundImage:
                      (widget.imageUrl).isNotEmpty
                          ? NetworkImage(widget.imageUrl)
                          : null, // لا يوجد AssetImage افتراضي هنا، نعتمد على Icon
                  child:
                      (widget.imageUrl).isEmpty
                          ? Icon(
                            Icons.monetization_on_outlined,
                            color: widget.accentColor,
                            size: 30,
                          ) // أيقونة مالية افتراضية باللون الأخضر الفاتح
                          : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87, // لون نص العنوان
                    ),
                  ),
                ),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: widget.accentColor, // سهم بلون أخضر فاتح
                  size: 24,
                ),
              ],
            ),
            if (_isExpanded) ...[
              const SizedBox(height: 12),
              Text(
                widget.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.5,
                ), // لون نص الوصف
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: widget.onTap,
                  style: TextButton.styleFrom(
                    foregroundColor: widget.accentColor, // لون الزر أخضر فاتح
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerRight,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'عرض الخدمة',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: widget.accentColor,
                        ), // نص أخضر فاتح
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: widget.accentColor,
                      ), // أيقونة أخضر فاتح
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
