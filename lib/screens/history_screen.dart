import 'package:flutter/material.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/services/demo_scanner_service.dart';
import 'package:trulink/theme/app_colors.dart';
import 'package:trulink/widgets/recent_scan_tile.dart';

enum _HistoryFilter {
  all,
  safe,
  malicious,
}

/// Displays the session scan history with All / Safe / Malicious filtering.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.scannerService,
    required this.onOpenResult,
    required this.onGoToScanner,
  });

  final DemoScannerService scannerService;
  final ValueChanged<ScanResult> onOpenResult;
  final VoidCallback onGoToScanner;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryFilter _selectedFilter = _HistoryFilter.all;

  List<ScanResult> _applyFilter(List<ScanResult> items) {
    return switch (_selectedFilter) {
      _HistoryFilter.all => items,
      _HistoryFilter.safe => items.where((e) => e.status.isSafe).toList(),
      _HistoryFilter.malicious =>
        items.where((e) => e.status.isMalicious).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.scannerService,
      builder: (context, _) {
        final allItems = widget.scannerService.history;
        final filteredItems = _applyFilter(allItems);

        return Scaffold(
          backgroundColor: AppColors.secondaryBackground,
          appBar: AppBar(
            title: const Text('Scan History'),
            actions: [
              if (allItems.isNotEmpty)
                IconButton(
                  tooltip: 'Clear history',
                  onPressed: widget.scannerService.clearHistory,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Filter Bar
                Container(
                  color: AppColors.background,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: Row(
                    children: [
                      _FilterChipButton(
                        label: 'All (${allItems.length})',
                        selected: _selectedFilter == _HistoryFilter.all,
                        onSelected: () =>
                            setState(() => _selectedFilter = _HistoryFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Safe (${widget.scannerService.safeCount})',
                        selected: _selectedFilter == _HistoryFilter.safe,
                        onSelected: () => setState(
                          () => _selectedFilter = _HistoryFilter.safe,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label:
                            'Malicious (${widget.scannerService.maliciousCount})',
                        selected: _selectedFilter == _HistoryFilter.malicious,
                        onSelected: () => setState(
                          () => _selectedFilter = _HistoryFilter.malicious,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),

                // History List or Empty State
                Expanded(
                  child: filteredItems.isEmpty
                      ? _EmptyHistoryState(
                          isFiltered: allItems.isNotEmpty,
                          onGoToScanner: widget.onGoToScanner,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          itemCount: filteredItems.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return RecentScanTile(
                              result: item,
                              showFullUrl: true,
                              showRiskLevel: true,
                              onTap: () => widget.onOpenResult(item),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.secondaryBackground,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({
    required this.isFiltered,
    required this.onGoToScanner,
  });

  final bool isFiltered;
  final VoidCallback onGoToScanner;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.history_rounded,
                size: 28,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isFiltered ? 'No Matching Scans' : 'No Scan History Yet',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isFiltered
                  ? 'Try switching filters to view other scanned URLs.'
                  : 'Scanned URLs from this session will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            if (!isFiltered) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: 180,
                child: ElevatedButton(
                  onPressed: onGoToScanner,
                  child: const Text('Scan a URL'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
