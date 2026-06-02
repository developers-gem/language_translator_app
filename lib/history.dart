import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:language_translator_app/service/history_service.dart';
class HistoryScreen extends StatelessWidget {
  final bool isPremium;
  HistoryScreen({required this.isPremium});

  @override
  Widget build(BuildContext context) {
    const primaryNavy = Color(0xFF1565C0);
    return Scaffold(
      appBar:AppBar(
        title: Text("Translation History",style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Color(0xffffffff)),
        backgroundColor: primaryNavy,
        actions: [
          if(isPremium)
             IconButton(icon: Icon(Icons.delete_sweep), onPressed: () => Get.find<HistoryService>().clearAll())
        ],
        centerTitle: true,
      ),
      body:
      SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [

                Container(
                  height: 200, // Adjusted height
                  width: double.infinity,
                  decoration: const BoxDecoration(

                    color: primaryNavy, // Use your primaryNavy


                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                      // Add top curves if you want it to look like a floating box,
                      // otherwise leave top flat to touch the AppBar
                    ),
                  ),
                ),

                // 2. THE CONTENT (History Data)
                Padding(
                  padding: const EdgeInsets.only(top: 100), // Pushes list down to overlap curve
                  child: ValueListenableBuilder(
                    valueListenable: Hive.box(HistoryService.boxName).listenable(),
                    builder: (context, Box box, _) {
                      List items = box.values.toList().reversed.toList();

                      if (items.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 50),
                            child: Text("No history yet.", style: TextStyle(color: Colors.white)),
                          ),
                        );
                      }

                      int displayCount = isPremium ? items.length : (items.length > 5 ? 5 : items.length);

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        shrinkWrap: true, // IMPORTANT: Allows ListView to work inside SingleChildScrollView
                        physics: const NeverScrollableScrollPhysics(), // Let the Parent scroll
                        itemCount: displayCount + (!isPremium && items.length > 5 ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (!isPremium && index == 5) {
                            return _buildPremiumLockCard();
                          }

                          final item = items[index];
                          final originalIndex = box.length - 1 - index;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: Dismissible(
                              key: Key(item['time'].toString()),
                              onDismissed: (dir) => Get.find<HistoryService>().deleteItem(originalIndex),
                              background: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              child: _buildHistoryTile(item,context), // Updated Card Method
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

    );
  }

  Widget _buildHistoryCard(dynamic item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5), // Shadow position
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        title: Text(
          item['source'] ?? "",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(
              item['target'] ?? "",
              style: TextStyle(color: Colors.blue[700], fontSize: 15),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _langBadge(item['sl']),
                const Icon(Icons.arrow_right_alt, size: 16, color: Colors.grey),
                _langBadge(item['tl']),
              ],
            )
          ],
        ),
        trailing: const Icon(Icons.history, color: Colors.grey, size: 18),
      ),
    );
  }

// Small helper for language tags
  Widget _langBadge(String lang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        lang.toUpperCase(),
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
  Widget _buildHistoryTile(dynamic item, BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        // 1. Ensures the Tile can expand vertically if needed
        isThreeLine: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        title: Text(item['source'], style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(item['target'], style: TextStyle(color: Colors.blue.shade900)),
        leading: Icon(Icons.translate, color: Colors.blue),

        trailing: Column(
          // 2. Shrink Column to minimum height
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DateFormat('h:mm a').format(DateTime.parse(item['time'])),
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),

            const SizedBox(height: 8), // Controlled spacing

            // 3. Use InkWell instead of IconButton to remove the 48px height restriction
            InkWell(
              onTap: () => _copyToClipboard(context, item['target']),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(4.0), // Smaller hit area
                child: Icon(Icons.copy, size: 18, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text)).then((_) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text("Copied to clipboard!"),
      //     behavior: SnackBarBehavior.floating,
      //     duration: Duration(seconds: 2),
      //     width: 200, // Optional: makes it smaller
      //   ),
      // );
    });
  }
  Widget _buildPremiumLockCard() {
    return Container(
      margin: EdgeInsets.all(15),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.amber)),
      child: Column(
        children: [
          Icon(Icons.lock_outline, color: Colors.amber.shade900),
          Text("Premium Feature", style: TextStyle(fontWeight: FontWeight.bold)),
          Text("Upgrade to see full history"),
        ],
      ),
    );
  }
}