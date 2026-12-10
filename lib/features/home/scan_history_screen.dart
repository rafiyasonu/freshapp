import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import '../../core/localization/t.dart';
import '../../utils/auth_user.dart';

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  final TextEditingController searchController = TextEditingController();

  List<dynamic> scanHistory = [];
  List<dynamic> filteredHistory = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchScanHistory();
  }

  Future<void> fetchScanHistory() async {
    setState(() => isLoading = true);

    final response = await AuthUser().callApi(
      method: "GET",
      api: "/scan-history",
    );

    if (response != null && response["status"] == 1) {
      setState(() {
        scanHistory = response["data"];
        filteredHistory = scanHistory;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void filterSearch(String query) {
    if (query.isEmpty) {
      setState(() => filteredHistory = scanHistory);
    } else {
      setState(() {
        filteredHistory = scanHistory.where((item) {
          final name = item["product_name"].toString().toLowerCase();
          return name.contains(query.toLowerCase());
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      body: SafeArea(
        child: Column(
          children: [
            /// ================= HEADER =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.secondary,
                        size: 22,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t("Scan History"),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        t("Your recent product scans"),
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /// ================= SEARCH BAR =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppColors.borderColor),
                ),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: t("Search by product name..."),
                    hintStyle: TextStyle(color: AppColors.secondary),
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppColors.secondary,
                      size: 22,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                  ),
                  onChanged: filterSearch,
                ),
              ),
            ),

            /// ================= HISTORY LIST =================
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredHistory.isEmpty
                  ? Center(child: Text(t("No scan history found")))
                  : RefreshIndicator(
                onRefresh: fetchScanHistory,
                child: ListView.builder(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredHistory.length,
                  itemBuilder: (context, index) {
                    final item = filteredHistory[index];

                    return Padding(
                      padding:
                      const EdgeInsets.only(bottom: 15),
                      child: _buildHistoryCard(
                        productName:
                        item["product_name"] ?? "",
                        batchNumber:
                        item["batch_number"] ?? "",
                        quantity:
                        "${item["quantity"] ?? ""} ${item["unit"] ?? ""}",
                        date: item["scan_date"] ?? "",
                        time: item["scan_time"] ?? "",
                        imageUrl: item["image"] ?? "",
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard({
    required String productName,
    required String batchNumber,
    required String quantity,
    required String date,
    required String time,
    required String imageUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: imageUrl.isNotEmpty
                ? Image.network(
              imageUrl,
              height: 70,
              width: 70,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Image.asset(
                "assets/images/tomato.jpg",
                height: 70,
                width: 70,
                fit: BoxFit.cover,
              ),
            )
                : Image.asset(
              "assets/images/tomato.jpg",
              height: 70,
              width: 70,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),

                /// Batch • Quantity
                Row(
                  children: [
                    Text(batchNumber,
                        style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 8),
                    const Text("•",
                        style: TextStyle(
                            fontSize: 16, color: Colors.black54)),
                    const SizedBox(width: 8),
                    Text(quantity,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),

                const SizedBox(height: 6),

                /// Date & Time
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 14, color: Colors.black54),
                    const SizedBox(width: 6),
                    Text(date,
                        style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time,
                        size: 14, color: Colors.black54),
                    const SizedBox(width: 6),
                    Text(time,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
