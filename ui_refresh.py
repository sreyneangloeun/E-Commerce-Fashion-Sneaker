from pathlib import Path
import re

root = Path(__file__).parent
def edit(name, changes):
    p = root / name
    s = p.read_text(encoding='utf-8')
    for old, new in changes:
        if old not in s:
            raise ValueError(f'Missing match in {name}: {old[:80]}')
        s = s.replace(old, new)
    p.write_text(s, encoding='utf-8')

edit('lib/core/widgets/tr_text.dart', [
    ("import '../utils/l10n.dart';", "import '../utils/l10n.dart';\nimport '../theme/app_theme.dart';"),
    ('var st = style;', '''var st = style;
    if (st?.color case final color?) {
      st = st!.copyWith(
        color: AppColors.foreground(color, m.Theme.of(context).brightness),
      );
    }'''),
])

edit('lib/core/widgets/widgets.dart', [
    ('isDarkCtx(c) ? AppColors.darkCard : AppColors.gray50;', 'isDarkCtx(c) ? AppColors.darkCard : AppColors.white;'),
    ('/// Network image', '''/// Centers content without losing the available height for scroll views.
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 840});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// Network image'''),
    ('Icon(widget.icon, size: 20, color: AppColors.gray400)', 'Icon(widget.icon, size: 20)'),
    ('? IconButton(\n                    icon:', "? IconButton(\n                    tooltip: trs(_hide ? 'Show password' : 'Hide password'),\n                    icon:"),
    ('''          GestureDetector(
            onTap: onAction,''', '''          TextButton(
            onPressed: onAction,'''),
    ('''    Widget btn(IconData i, VoidCallback f) => InkWell(
      onTap: f,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: EdgeInsets.all(compact ? 6 : 8),
        child: Icon(i, size: compact ? 16 : 18),
      ),
    );''', '''    Widget btn(IconData i, VoidCallback f) => IconButton(
      tooltip: trs(i == Icons.remove ? 'Decrease quantity' : 'Increase quantity'),
      onPressed: f,
      constraints: BoxConstraints.tightFor(width: compact ? 40 : 48, height: 48),
      padding: EdgeInsets.zero,
      icon: Icon(i, size: 18),
    );'''),
    ('''child: Padding(
      padding: const EdgeInsets.all(32),''', '''child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),'''),
])

p = root / 'lib/core/widgets/widgets.dart'
s = p.read_text(encoding='utf-8')
start, end = s.index('class StatusChip'), s.index('class Pill')
s = s[:start] + '''class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip(this.label, this.color, {super.key});
  @override
  Widget build(BuildContext context) {
    final foreground = AppColors.foreground(color, Theme.of(context).brightness);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: isDarkCtx(context) ? 0.12 : 0.08),
        border: Border.all(color: foreground.withValues(alpha: 0.24)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(
        color: foreground, fontSize: 12, fontWeight: FontWeight.w700,
      )),
    );
  }
}

''' + s[end:]
# Paint the surface on Material so ink/focus feedback remains visible.
start, end = s.index('class AppCard'), s.index('class SettingsTile')
s = s[:start] + '''class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const AppCard({super.key, required this.child,
    this.padding = const EdgeInsets.all(16), this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: cardColor(context),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: borderColor(context)),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
  );
}

''' + s[end:]
p.write_text(s, encoding='utf-8')

# Keep order/payment status colors consistent with the application palette.
edit('lib/models/order.dart', [
    ('0xFF6B6B73', '0xFF475569'), ('0xFF3B82F6', '0xFF2563EB'),
    ('0xFF8B5CF6', '0xFF6D28D9'), ('0xFFF5A524', '0xFF92400E'),
    ('0xFFFF5A1F', '0xFF2563EB'), ('0xFF1FA463', '0xFF15803D'),
    ('0xFFE5484D', '0xFFB91C1C'),
])

edit('lib/services/invoice_service.dart', [
    ('_orange', '_primary'),
    ('0xFF0B0B0C', '0xFF0F172A'), ('0xFFFF5A1F', '0xFF2563EB'),
    ('0xFF6B6B73', '0xFF475569'), ('0xFFF3F3F5', '0xFFF8FAFC'),
    ('0xFFE2E2E6', '0xFFE2E8F0'), ('0xFF1FA463', '0xFF15803D'),
    ('0xFFF5A524', '0xFF92400E'), ('0xFF3B82F6', '0xFF2563EB'),
    ('''color: _primary,
                              fontSize: 13,''', '''color: const PdfColor.fromInt(0xFFBFDBFE),
                              fontSize: 13,'''),
])

# Wrap screen bodies at deliberate reading widths. The scanner skips Dart
# strings and comments and stops at the comma closing the body expression.
def expression_end(s, start):
    depth = 0
    i = start
    while i < len(s):
        if s.startswith('//', i):
            i = s.find('\n', i)
            continue
        if s.startswith('/*', i):
            i = s.index('*/', i + 2) + 2
            continue
        ch = s[i]
        if ch in "\"'":
            quote = ch * 3 if s.startswith(ch * 3, i) else ch
            i += len(quote)
            while i < len(s):
                if s[i] == '\\': i += 2
                elif s.startswith(quote, i):
                    i += len(quote)
                    break
                else: i += 1
            continue
        if ch in '([{': depth += 1
        elif ch in ')]}':
            if depth == 0: return i
            depth -= 1
        elif ch == ',' and depth == 0: return i
        i += 1
    raise ValueError('Unterminated expression')

wrapped = []
for p in (root / 'lib/features').rglob('*.dart'):
    if p.name.endswith('shell.dart'): continue
    s = p.read_text(encoding='utf-8')
    if "widgets/widgets.dart'" not in s: continue
    matches = list(re.finditer(r'\bbody:\s*', s))
    width = 840
    if 'auth' in p.parts: width = 560
    elif 'admin' in p.parts: width = 1280 if 'dashboard' in p.name else 1040
    elif p.name in ('home_screen.dart', 'shop_screen.dart', 'product_list_screen.dart', 'search_screen.dart', 'wishlist_screen.dart'): width = 1200
    elif p.name == 'invoice_screen.dart': width = 1040
    for m in reversed(matches):
        start = m.end()
        end = expression_end(s, start)
        s = s[:start] + f'ResponsiveBody(maxWidth: {width}, child: ' + s[start:end] + ')' + s[end:]
    if matches:
        p.write_text(s, encoding='utf-8')
        wrapped.append(p.name)
print('Responsive screens:', ', '.join(wrapped))

# Horizontal filters must leave room for minimum touch targets and text scaling.
for p in (root / 'lib/features').rglob('*.dart'):
    s = p.read_text(encoding='utf-8')
    s = re.sub(r'height: (40|42|54),\s*(?=child: ListView\()',
        'height: 56 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),\n          ', s)
    p.write_text(s, encoding='utf-8')
