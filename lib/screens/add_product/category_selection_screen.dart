
import 'package:flutter/material.dart';
import 'package:shop_cart/models/category.dart';

class CategorySelectionScreen extends StatefulWidget {
  final List<Category> initialCategories;
  final List<Category>? selectedPath;

  const CategorySelectionScreen({
    Key? key,
    required this.initialCategories,
    this.selectedPath,
  }) : super(key: key);

  @override
  _CategorySelectionScreenState createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  late List<Category> currentCategories;
  late List<Category> selectedPath;

  @override
  void initState() {
    super.initState();
    selectedPath = widget.selectedPath ?? [];
    currentCategories = selectedPath.isEmpty
        ? widget.initialCategories
        : _getLastCategory().subcategories;
  }

  Category _getLastCategory() => selectedPath.last;

  Widget _buildCategoryTile(Category category) {
    return Column(
      children: [
        ListTile(
          leading: CategoryImage(
            imageUrl: category.imageUrl,
            name: category.name,
            size: 40,
          ),
          title: Text(category.name),
          trailing: category.subcategories.isNotEmpty 
              ? Icon(Icons.chevron_right, color: Colors.grey[600])
              : null,
          contentPadding: EdgeInsets.symmetric(horizontal: 16),
          onTap: () => _onCategorySelected(category),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Divider(height: 1, thickness: 1))
      ],
    );
  }

  Widget _buildPathHeader() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
               padding: selectedPath.isEmpty? EdgeInsets.all(0): EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color:selectedPath.isEmpty? Colors.transparent: Colors.black12,
                child: Text(
                  selectedPath.isEmpty 
                      ? ''
                      : selectedPath.map((c) => c.name).join(' > '),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
     selectedPath.isEmpty? Divider(height: 1, thickness: 1): SizedBox(),
      ],
    );
  }

  void _onCategorySelected(Category category) {
    if (category.subcategories.isEmpty) {
      Navigator.pop(context, [...selectedPath, category]);
    } else {
      setState(() {
        selectedPath.add(category);
        currentCategories = category.subcategories;
      });
    }
  }

  void _onBackPressed() {
    if (selectedPath.isEmpty) {
      Navigator.pop(context);
    } else {
      setState(() {
        selectedPath.removeLast();
        currentCategories = selectedPath.isEmpty
            ? widget.initialCategories
            : _getLastCategory().subcategories;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Category Path'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: _onBackPressed,
        ),
      ),
      body: Column(
        children: [
          _buildPathHeader(),
         Expanded(
  child: ListView.builder(
    itemCount: currentCategories.length,
    itemBuilder: (context, index) => _buildCategoryTile(currentCategories[index]),
  ),
)
        ],
      ),
    );
  }
  
}
class CategoryImage extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double size;

  const CategoryImage({
    Key? key,
    this.imageUrl,
    required this.name,
    this.size = 40,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey[200],
      ),
      child: imageUrl != null
          ? ClipOval(
              child: Image.asset(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              ),
            )
          : _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}