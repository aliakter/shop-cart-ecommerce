import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class ReadMoreText extends StatefulWidget {
  final String text;
  final int trimLength;

  const ReadMoreText({
    super.key,
    required this.text,
    this.trimLength = 100,
  });

  @override
  State<ReadMoreText> createState() => _ReadMoreTextState();
}

class _ReadMoreTextState extends State<ReadMoreText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final showMore = widget.text.length > widget.trimLength;

    final displayText = _isExpanded || !showMore
        ? widget.text
        : "${widget.text.substring(0, widget.trimLength)}... ";

    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 12, color: Colors.black, fontWeight: FontWeight.w400),
        children: [
          TextSpan(text: displayText),
          if (showMore)
            TextSpan(
              text: _isExpanded ? "Read less" : "Read more",
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
            ),
        ],
      ),
    );
  }
}
