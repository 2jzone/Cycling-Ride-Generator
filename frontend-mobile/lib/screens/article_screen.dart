import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/article_model.dart';
import '../services/article_service.dart';
import '../widgets/custom_text.dart';
import '../widgets/article_dialog.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  late Future<void> _loadFuture;
  List<Article> _allArticles = [];
  List<Article> _filteredArticles = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _getAllArticles();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _getAllArticles() async {
    try {
      print('📱 ArticleScreen: Fetching articles...');
      final response = await ArticleService().getAllArticle();
      print('📱 ArticleScreen: Got ${response.length} items from API');
      
      final articles = (response).map((e) {
        try {
          return Article.fromJson(e);
        } catch (parseError) {
          print('❌ Error parsing article: $parseError');
          print('❌ Item data: $e');
          rethrow;
        }
      }).toList();
      
      print('📱 ArticleScreen: Successfully parsed ${articles.length} articles');
      setState(() {
        _allArticles = articles;
        _filteredArticles = articles;
      });
    } catch (e) {
      print('❌ ArticleScreen Error: $e');
      rethrow; // Re-throw to let FutureBuilder handle it
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _filteredArticles = _allArticles;
      } else {
        _filteredArticles = _allArticles.where((article) {
          return article.title.toLowerCase().contains(query) ||
              article.name.toLowerCase().contains(query) ||
              article.content.any((c) => c.toLowerCase().contains(query));
        }).toList();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _filteredArticles = _allArticles;
    });
  }

  Future<void> _refreshArticles() async {
    setState(() {
      _loadFuture = _getAllArticles();
    });
  }

  Future<void> _openAddArticleDialog() async {
    final titleController = TextEditingController();
    final authorController = TextEditingController();
    final contentController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;
    bool isActive = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocalState) {
            List<String> toList(String raw) {
              return raw
                  .split(RegExp(r'[\n,]'))
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
            }

            Future<void> save() async {
              if (isSaving) return;
              if (!(formKey.currentState!.validate())) return;

              setLocalState(() => isSaving = true);
              try {
                final payload = {
                  'title': titleController.text.trim(),
                  'name': authorController.text.trim(),
                  'content': toList(contentController.text),
                  'isActive': isActive,
                };

                await ArticleService().createArticle(payload);

                if (ctx.mounted) Navigator.of(ctx).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Article added successfully!'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  _refreshArticles();
                }
              } catch (e) {
                setLocalState(() => isSaving = false);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            }

            return AlertDialog(
              title: const Text('Add Article'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12.0),
                      TextFormField(
                        controller: authorController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Author / Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12.0),
                      TextFormField(
                        controller: contentController,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText:
                              'Content (one item per line or comma-separated)',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        validator: (v) {
                          if (v == null) return 'At least one content item';
                          final items = v
                              .trim()
                              .split(RegExp(r'[\n,]'))
                              .where((s) => s.trim().isNotEmpty)
                              .toList();
                          return items.isEmpty ? 'At least one content item' : null;
                        },
                      ),
                      const SizedBox(height: 8.0),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Active'),
                        value: isActive,
                        onChanged: (val) => setLocalState(() => isActive = val),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  onPressed: isSaving ? null : save,
                  icon: isSaving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _navigateToDetail(Article article) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleDetailScreen(
          article: article,
          onArticleUpdated: _refreshArticles,
          onArticleDeleted: _refreshArticles,
        ),
      ),
    );

    if (result == true) {
      _refreshArticles();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final onSurfaceColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddArticleDialog,
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Article',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: isDark
                        ? [primaryColor.withOpacity(0.8), primaryColor]
                        : [Colors.green, Colors.teal],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20.r),
                    bottomRight: Radius.circular(20.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.article,
                      color: Colors.white,
                      size: 28.sp,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Equipment Articles',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),

              /// Search bar
              Container(
                margin: EdgeInsets.symmetric(horizontal: 20.w),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).shadowColor.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(color: onSurfaceColor),
                  decoration: InputDecoration(
                    hintText: 'Search articles...',
                    hintStyle: TextStyle(
                      color: onSurfaceColor.withOpacity(0.5),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: primaryColor,
                    ),
                    suffixIcon: _isSearching
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: onSurfaceColor.withOpacity(0.7),
                            ),
                            onPressed: _clearSearch,
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10.h),

              /// Article list
              FutureBuilder<void>(
                future: _loadFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return SizedBox(
                      height: ScreenUtil().screenHeight * 0.6,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48.sp,
                                color: Colors.red,
                              ),
                              SizedBox(height: 16.h),
                              CustomText(
                                text: 'Error loading articles',
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: onSurfaceColor,
                              ),
                              SizedBox(height: 8.h),
                              CustomText(
                                text: '${snapshot.error}',
                                fontSize: 14.sp,
                                color: onSurfaceColor.withOpacity(0.7),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 16.h),
                              ElevatedButton.icon(
                                onPressed: _refreshArticles,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SizedBox(
                      height: ScreenUtil().screenHeight * 0.6,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircularProgressIndicator.adaptive(
                              strokeWidth: 3.sp,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(primaryColor),
                            ),
                            SizedBox(height: 10.h),
                            const CustomText(
                              text:
                                  'Waiting for the equipment articles to display...',
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (_filteredArticles.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.only(top: 20.h),
                      child: const Center(
                        child: CustomText(
                          text: 'No equipment article to display...',
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20.w)
                        .copyWith(bottom: 80.h),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredArticles.length,
                    itemBuilder: (context, index) {
                      final article = _filteredArticles[index];
                      final preview = article.content.isNotEmpty
                          ? article.content.first
                          : '';

                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: Card(
                          elevation: 1,
                          color: surfaceColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12.r),
                            onTap: () {
                              debugPrint('Tapped index: ${article.aid}');
                              _navigateToDetail(article);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 15.w,
                                vertical: 15.h,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: CustomText(
                                                text: article.title.isEmpty
                                                    ? 'Untitled'
                                                    : article.title,
                                                fontSize: 18.sp,
                                                fontWeight: FontWeight.bold,
                                                maxLines: 2,
                                                color: onSurfaceColor,
                                              ),
                                            ),
                                            SizedBox(width: 8.w),
                                            StatusChip(article.isActive),
                                          ],
                                        ),
                                        SizedBox(height: 4.h),
                                        CustomText(
                                          text: article.name,
                                          fontSize: 14.sp,
                                          color:
                                              onSurfaceColor.withOpacity(0.8),
                                        ),
                                        if (preview.isNotEmpty) ...[
                                          SizedBox(height: 6.h),
                                          CustomText(
                                            text: preview,
                                            fontSize: 12.sp,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            color:
                                                onSurfaceColor.withOpacity(0.6),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Status chip widget
class StatusChip extends StatelessWidget {
  final bool isActive;

  const StatusChip(this.isActive, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isActive ? Colors.green : Colors.grey,
          width: 1,
        ),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.green : Colors.grey,
        ),
      ),
    );
  }
}

/// Article Detail Screen with View/Edit Mode Toggle
class ArticleDetailScreen extends StatefulWidget {
  final Article article;
  final Function()? onArticleUpdated;
  final Function()? onArticleDeleted;

  const ArticleDetailScreen({
    super.key,
    required this.article,
    this.onArticleUpdated,
    this.onArticleDeleted,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _isEditMode = false;
  bool _isLoading = false;
  bool _isDeleting = false;
  late TextEditingController _titleController;
  late TextEditingController _nameController;
  late TextEditingController _contentController;
  final _formKey = GlobalKey<FormState>();
  late Article _currentArticle;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _currentArticle = widget.article;
    _titleController = TextEditingController(text: _currentArticle.title);
    _nameController = TextEditingController(text: _currentArticle.name);
    _contentController = TextEditingController(
      text: _currentArticle.content.join('\n'),
    );
    _isActive = _currentArticle.isActive;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _nameController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _toggleEditMode() async {
    if (_isEditMode) {
      // Save changes
      if (_formKey.currentState!.validate()) {
        setState(() {
          _isLoading = true;
        });

        try {
          final contentList = _contentController.text
              .split('\n')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();

          final payload = {
            'title': _titleController.text.trim(),
            'name': _nameController.text.trim(),
            'content': contentList,
            'isActive': _isActive,
          };

          await ArticleService().updateArticle(_currentArticle.aid, payload);

          if (mounted) {
            setState(() {
              _currentArticle = Article(
                aid: _currentArticle.aid,
                title: _titleController.text.trim(),
                name: _nameController.text.trim(),
                content: contentList,
                isActive: _isActive,
              );
              _isEditMode = false;
              _isLoading = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Article updated successfully!'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );

            widget.onArticleUpdated?.call();
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to update article: ${e.toString()}'),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    } else {
      // Enter edit mode
      setState(() {
        _isEditMode = true;
      });
    }
  }

  void _cancelEdit() {
    setState(() {
      _isEditMode = false;
      _titleController.text = _currentArticle.title;
      _nameController.text = _currentArticle.name;
      _contentController.text = _currentArticle.content.join('\n');
      _isActive = _currentArticle.isActive;
    });
  }

  Future<void> _deleteArticle() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Article'),
        content: const Text(
          'Are you sure you want to delete this article? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isDeleting = true;
      });

      try {
        await ArticleService().deleteArticle(_currentArticle.aid);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Article deleted successfully!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );

          widget.onArticleDeleted?.call();
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isDeleting = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete article: ${e.toString()}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final onSurfaceColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: onSurfaceColor,
            size: 20.sp,
          ),
          onPressed: _isLoading || _isDeleting
              ? null
              : () => Navigator.pop(context),
        ),
        actions: [
          if (!_isEditMode)
            IconButton(
              icon: Icon(
                Icons.delete,
                color: Colors.red,
                size: 20.sp,
              ),
              onPressed: _isDeleting ? null : _deleteArticle,
            ),
          if (_isEditMode)
            IconButton(
              icon: Icon(
                Icons.close,
                color: onSurfaceColor,
                size: 20.sp,
              ),
              onPressed: _isLoading ? null : _cancelEdit,
            ),
        ],
      ),
      floatingActionButton: _isDeleting
          ? null
          : FloatingActionButton.extended(
              onPressed: _isLoading ? null : _toggleEditMode,
              backgroundColor: primaryColor,
              icon: _isLoading
                  ? SizedBox(
                      width: 20.w,
                      height: 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Icon(
                      _isEditMode ? Icons.save : Icons.edit,
                      color: Colors.white,
                    ),
              label: Text(
                _isEditMode ? 'Save' : 'Edit',
                style: const TextStyle(color: Colors.white),
              ),
            ),
      body: _isDeleting
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Deleting article...',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: onSurfaceColor,
                    ),
                  ),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Header image placeholder
                    Container(
                      width: double.infinity,
                      height: 200.h,
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [primaryColor.withOpacity(0.8), primaryColor]
                              : [Colors.green, Colors.teal],
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Icon(
                        Icons.article,
                        size: 60.sp,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(height: 24.h),

                    /// Article content
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Title
                          if (_isEditMode)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Title',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: onSurfaceColor,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _titleController,
                                  enabled: !_isLoading,
                                  style: TextStyle(
                                    color: onSurfaceColor,
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter title',
                                    hintStyle: TextStyle(
                                      color: onSurfaceColor.withOpacity(0.4),
                                    ),
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter a title';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            )
                          else
                            CustomText(
                              text: _currentArticle.title,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: onSurfaceColor,
                            ),

                          SizedBox(height: 16.h),

                          /// Author/Name
                          if (_isEditMode)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Author',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: onSurfaceColor,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _nameController,
                                  enabled: !_isLoading,
                                  style: TextStyle(
                                    color: onSurfaceColor,
                                    fontSize: 16.sp,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter author name',
                                    hintStyle: TextStyle(
                                      color: onSurfaceColor.withOpacity(0.4),
                                    ),
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter author name';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            )
                          else
                            Row(
                              children: [
                                Icon(Icons.person, size: 16.sp, color: primaryColor),
                                SizedBox(width: 8.w),
                                CustomText(
                                  text: _currentArticle.name,
                                  fontSize: 16.sp,
                                  color: onSurfaceColor.withOpacity(0.8),
                                ),
                              ],
                            ),

                          SizedBox(height: 16.h),

                          /// Status and ID
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: primaryColor.withOpacity(0.3),
                                  ),
                                ),
                                child: CustomText(
                                  text: 'ID: ${_currentArticle.aid}',
                                  fontSize: 12.sp,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              StatusChip(_isEditMode ? _isActive : _currentArticle.isActive),
                            ],
                          ),

                          if (_isEditMode) ...[
                            SizedBox(height: 16.h),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Article Status',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: onSurfaceColor,
                                ),
                              ),
                              subtitle: Text(
                                _isActive ? 'Active' : 'Inactive',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: onSurfaceColor.withOpacity(0.6),
                                ),
                              ),
                              value: _isActive,
                              onChanged: _isLoading
                                  ? null
                                  : (val) => setState(() => _isActive = val),
                              activeColor: primaryColor,
                            ),
                          ],

                          SizedBox(height: 24.h),

                          /// Content
                          if (_isEditMode)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Content',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: onSurfaceColor,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _contentController,
                                  enabled: !_isLoading,
                                  style: TextStyle(
                                    color: onSurfaceColor,
                                    fontSize: 16.sp,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter content (one item per line)',
                                    hintStyle: TextStyle(
                                      color: onSurfaceColor.withOpacity(0.4),
                                    ),
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                    alignLabelWithHint: true,
                                  ),
                                  maxLines: 10,
                                  minLines: 6,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter at least one content item';
                                    }
                                    final items = value
                                        .split('\n')
                                        .where((s) => s.trim().isNotEmpty)
                                        .toList();
                                    if (items.isEmpty) {
                                      return 'Please enter at least one content item';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Content',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: onSurfaceColor,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                Card(
                                  elevation: 2,
                                  color: surfaceColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(20.w),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: _currentArticle.content
                                          .asMap()
                                          .entries
                                          .map(
                                            (entry) => Padding(
                                              padding: EdgeInsets.only(
                                                bottom: entry.key !=
                                                        _currentArticle.content.length - 1
                                                    ? 12.h
                                                    : 0,
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    margin: EdgeInsets.only(
                                                      top: 4.h,
                                                      right: 12.w,
                                                    ),
                                                    width: 6.w,
                                                    height: 6.h,
                                                    decoration: BoxDecoration(
                                                      color: primaryColor,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: CustomText(
                                                      text: entry.value,
                                                      fontSize: 15.sp,
                                                      height: 1.5,
                                                      color: onSurfaceColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          SizedBox(height: 80.h), // Space for FAB
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}