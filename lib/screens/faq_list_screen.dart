import 'package:flutter/material.dart';

class FAQ {
  final String question;
  final String answer;

  FAQ({required this.question, required this.answer});
}

class FAQListScreen extends StatefulWidget {
  const FAQListScreen({super.key});

  @override
  State<FAQListScreen> createState() => _FAQListScreenState();
}

class _FAQListScreenState extends State<FAQListScreen> {
  final List<FAQ> faqs = [
    FAQ(
      question: "How can I place an order via SOLD!?",
      answer:
          "To place an order, simply join a live shopping event or browse our catalog, click the Buy Now button on any product you like, add it to your cart, and complete the checkout process. You’ll be prompted to enter your shipping details and choose a payment method before confirming your purchase.",
    ),
    FAQ(
      question: "What payment methods do you accept?",
      answer:
          "We accept credit cards, debit cards, bank transfers, and digital wallets. Payment methods may vary based on your region.",
    ),
    FAQ(
      question: "How long does it take to receive my order?",
      answer:
          "Delivery times vary by location, but typically orders are delivered within 3–7 business days.",
    ),
    // Add the rest of the questions here...
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "FAQ's",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        itemCount: faqs.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(
              "${index + 1}. ${faqs[index].question}",
             style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16,color: Colors.black,),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FAQDetailScreen(faq: faqs[index]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class FAQDetailScreen extends StatelessWidget {
  final FAQ faq;

  const FAQDetailScreen({super.key, required this.faq});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "FAQ's",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            width: double.infinity,
            color: Colors.grey,
            child: Text(
              faq.question,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              faq.answer,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
