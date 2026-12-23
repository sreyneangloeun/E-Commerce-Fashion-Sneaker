import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../services/catalog_store.dart';
import '../../services/settings_store.dart';
import 'product_list_screen.dart';
import '../../core/utils/l10n.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  ProductFilter? _submitted;

  // ==========================================
  // COLORS
  // ==========================================

  Color get primaryRed => AppColors.primary;
  Color get lightBackground => Theme.of(context).scaffoldBackgroundColor;
  Color get whiteSurface => cardColor(context);
  Color get blackText => Theme.of(context).colorScheme.onSurface;
  Color get secondaryText => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get lightBorder => borderColor(context);

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ==========================================
  // SEARCH
  // ==========================================

  void _run(String q) {
    final s = q.trim();

    if (s.isEmpty) return;

    context.read<SettingsStore>().addSearch(s);

    _ctrl.text = s;
    _ctrl.selection = TextSelection.collapsed(offset: s.length);

    _focus.unfocus();

    setState(() {
      _submitted = ProductFilter(query: s);
    });
  }

  // ==========================================
  // SEARCH CHIP
  // ==========================================

  Widget _searchChip(String label, VoidCallback onPressed) {
    return ActionChip(
      label: Text(label),
      onPressed: onPressed,
      backgroundColor: whiteSurface,
      side: BorderSide(color: lightBorder, width: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: TextStyle(
        color: blackText,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: blackText,
        ),
      ),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogStore>();
    final settings = context.watch<SettingsStore>();

    final typing = _ctrl.text.trim().isNotEmpty && _submitted == null;

    final sugg = cat.suggestions(_ctrl.text);

    Widget body;

    // ==========================================
    // SEARCH RESULTS
    // ==========================================

    if (_submitted != null) {
      body = ResultsView(
        filter: _submitted!,
        onChanged: (f) {
          setState(() {
            _submitted = f;
          });
        },
      );
    }
    // ==========================================
    // SEARCH SUGGESTIONS
    // ==========================================
    else if (typing) {
      body = sugg.isEmpty
          ? const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No suggestions',
              message: 'Press search to look through all products.',
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final s in sugg)
                  ListTile(
                    leading: Icon(Icons.search_rounded, color: secondaryText),
                    title: Text(
                      s,
                      style: TextStyle(
                        color: blackText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      Icons.north_west_rounded,
                      size: 18,
                      color: secondaryText,
                    ),
                    onTap: () => _run(s),
                  ),
              ],
            );
    }
    // ==========================================
    // DEFAULT SEARCH PAGE
    // ==========================================
    else {
      body = ListView(
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          // ======================================
          // RECENT SEARCHES
          // ======================================

          if (settings.history.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Recent searches',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: blackText,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: settings.clearHistory,
                    style: TextButton.styleFrom(foregroundColor: primaryRed),
                    child: const Text(
                      'Clear',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),

            for (final h in settings.history)
              ListTile(
                dense: true,
                leading: Icon(Icons.history_rounded, color: secondaryText),
                title: Text(
                  h,
                  style: TextStyle(
                    color: blackText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: IconButton(
                  icon: Icon(Icons.close, size: 18, color: secondaryText),
                  onPressed: () {
                    settings.removeSearch(h);
                  },
                ),
                onTap: () => _run(h),
              ),
          ],

          // ======================================
          // POPULAR SEARCHES
          // ======================================
          _sectionTitle('Popular searches'),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final t in [
                  'Air Max',
                  'Jordan',
                  'New Balance',
                  'Hoodie',
                  "Levi's",
                  'Bomber',
                  'Heels',
                  'Sunglasses',
                ])
                  _searchChip(t, () => _run(t)),
              ],
            ),
          ),

          // ======================================
          // BROWSE CATEGORIES
          // ======================================
          _sectionTitle('Browse categories'),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in cat.categories)
                  ActionChip(
                    avatar: Icon(c.icon, size: 17, color: primaryRed),
                    label: Text(c.name),
                    onPressed: () => _run(c.name),
                    backgroundColor: whiteSurface,
                    side: BorderSide(color: lightBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    labelStyle: TextStyle(
                      color: blackText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }

    // ==========================================
    // SCAFFOLD
    // ==========================================

    final parentTheme = Theme.of(context);
    return Theme(
      data: parentTheme.copyWith(
        scaffoldBackgroundColor: lightBackground,

        colorScheme: parentTheme.colorScheme.copyWith(
          primary: primaryRed,
          onPrimary: Colors.white,
          surface: whiteSurface,
          onSurface: blackText,
          onSurfaceVariant: secondaryText,
        ),

        appBarTheme: parentTheme.appBarTheme.copyWith(
          backgroundColor: whiteSurface,
          foregroundColor: blackText,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),

        dividerColor: lightBorder,

        textTheme: parentTheme.textTheme.apply(
          bodyColor: blackText,
          displayColor: blackText,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: whiteSurface,
          hintStyle: TextStyle(color: secondaryText, fontSize: 14),
          prefixIconColor: primaryRed,
          suffixIconColor: secondaryText,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: lightBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: lightBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primaryRed, width: 1.5),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: lightBorder),
          ),
        ),
      ),

      child: Scaffold(
        backgroundColor: lightBackground,

        appBar: AppBar(
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SizedBox(
              height: 46,
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  color: blackText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),

                onChanged: (_) {
                  setState(() {
                    _submitted = null;
                  });
                },

                onSubmitted: _run,

                decoration: InputDecoration(
                  hintText: trs('Search products, brands…'),
                  contentPadding: EdgeInsets.zero,

                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 21,
                    color: primaryRed,
                  ),

                  suffixIcon: _ctrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: 19,
                            color: secondaryText,
                          ),
                          onPressed: () {
                            setState(() {
                              _ctrl.clear();
                              _submitted = null;
                              _focus.requestFocus();
                            });
                          },
                        ),
                ),
              ),
            ),
          ),
        ),

        body: ResponsiveBody(maxWidth: 1200, child: body),
      ),
    );
  }
}
