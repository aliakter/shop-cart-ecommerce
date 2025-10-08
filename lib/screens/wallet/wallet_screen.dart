import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Wallet",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Section (Top Row)
            Container(
              color: Colors.grey.shade300,
              child: Container(
                margin: EdgeInsets.only(left: 14, right: 14, top: 10, bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.4),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _amountBox("Wallet Balance", "₹ 0"),
                    Container(
                      height: 40,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                    _amountBox("Rewards Coins", "₹ 0"),
                  ],
                ),
              ),
            ),
            // Add Money Section
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Add Money",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "₹ 2000",
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _amountChip("+ ₹2000"),
                      SizedBox(width: 8),
                      _amountChip("+ ₹3500"),
                      SizedBox(width: 8),
                      _amountChip("+ ₹5000"),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("ADD MONEY", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(thickness: 8, color: Color(0xfff4f4f4)),
            // Active MynCash Header
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                "ACTIVE HISTORY",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1, thickness: 1),
            // Table Header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: const Row(
                children: [
                  Expanded(flex: 3, child: Text("DESCRIPTON", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  Expanded(child: Text("CREDIT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  Expanded(child: Text("DEBIT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  Expanded(child: Text("BALANCE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                ],
              ),
            ),
            // Active MynCash List
            _mynCashRow("Referel Credited", "+7", "0", "+107", "Expiry: 11 Oct 2025 | 05:45:45 PM"),
            _mynCashRow("Order: ORD-002", "0", "-1500", "+100", "Expiry: 25 Sep 2025 | 02:08:14 AM"),
            const Divider(thickness: 8, color: Color(0xfff4f4f4)),
            // Expansion Sections with Real Data
            _expansionTileWithCustomContent("TRANSACTION LOGS", _transactionLogList(), context),
            _expansionTile(
              "ELIGIBILITY, MEMBERSHIP, ACCRUAL",
              '''
• These terms and conditions are operational only in India and open to participation of all the registered members, resident of India of Myntra, over and above the age of 18 years.

• My Privilege program has been converted into MynCash Program. The same denomination is applicable for MynCash.
''',
              context,
            ),
            _expansionTile(
              "GENERAL TERMS AND CONDITIONS",
              '''
General terms and conditions will appear here...
(You can add real T&C content as needed.)
''',
              context,
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget for wallet and reserved amount box
  Widget _amountBox(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 16)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ],
    );
  }

  // Amount chip button
  Widget _amountChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14)),
    );
  }

  // Row Builder
  Widget _mynCashRow(String desc, String credit, String debit, String balance, String expiry) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: Colors.grey.shade300),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text(desc, style: const TextStyle(fontSize: 13))),
                Expanded(child: Text(credit, style: const TextStyle(fontSize: 13))),
                Expanded(child: Text(debit, style: const TextStyle(fontSize: 13))),
                Expanded(child: Text(balance, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 14, top: 6, bottom: 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              expiry,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _expansionTileWithCustomContent(String title, Widget child, BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 14),
            child: child,
          ),
        ],
      ),
    );
  }

  // Expansion Tile with content
  Widget _expansionTile(String title, String content, BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              content,
              textAlign: TextAlign.start,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12, height: 1.4),
            ),
          )
        ],
      ),
    );
  }

  Widget _transactionLogList() {
    final logs = [
      {"title": "Referral Credit", "desc": "Credited To MynCash", "date": "04 Oct 2025", "amount": "+7"},
      {"title": "Referral Credit", "desc": "Credited To MynCash", "date": "22 Sep 2025", "amount": "+57"},
      {"title": "Referral Credit", "desc": "Credited To MynCash", "date": "12 Jun 2025", "amount": "+10"},
      {"title": "Referral Credit", "desc": "Credited To MynCash", "date": "03 Jun 2025", "amount": "+10"},
    ];

    return Column(
      children: logs.map((log) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(log["title"]!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(log["date"]!, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(log["desc"]!, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                  Text(log["amount"]!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
