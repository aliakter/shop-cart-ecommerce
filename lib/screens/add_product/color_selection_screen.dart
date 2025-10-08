import 'package:flutter/material.dart';

class ColorSelectionScreen extends StatefulWidget {
  final String? selectedColor;
  final List<String> colors;

  const ColorSelectionScreen({
    Key? key,
    this.selectedColor,
    required this.colors,
  }) : super(key: key);

  @override
  _ColorSelectionScreenState createState() => _ColorSelectionScreenState();
}

class _ColorSelectionScreenState extends State<ColorSelectionScreen> {
  late String? _selectedColor;
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredColors = [];

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.selectedColor;
    _filteredColors = widget.colors;
    _searchController.addListener(_filterColors);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterColors() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredColors = widget.colors
          .where((color) => color.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: Text('Select Color'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
            child: SizedBox(
              height: 40, // Smaller height for the search field
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search, size: 20),
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20), // Rounded corners
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredColors.length,
              itemBuilder: (context, index) {
                final color = _filteredColors[index];
                return ListTile(
                  title: Text(color),
                  trailing: _selectedColor == color
                      ? Icon(Icons.radio_button_checked,)
                      : Icon(Icons.radio_button_unchecked),
                  onTap: () {
                    setState(() {
                      _selectedColor = color;
                    });
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _selectedColor != null
                  ? () {
                      Navigator.pop(context, _selectedColor);
                    }
                  : null,
              child: Text('Confirm'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 40),
                backgroundColor: _selectedColor != null 
                    ? Colors.black // Black when color selected
                    : Colors.grey, // Grey when no color selected
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}