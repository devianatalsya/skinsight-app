import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/scan_record.dart';
import '../../domain/entities/analysis_result.dart';
import '../controllers/history_controller.dart';
import 'result_page.dart';

class HistoryPageContent extends StatefulWidget {
  final bool isActive;
  final HistoryController? controller;

  const HistoryPageContent({
    super.key,
    this.isActive = true,
    this.controller,
  });

  @override
  State<HistoryPageContent> createState() => _HistoryPageContentState();
}

class _HistoryPageContentState extends State<HistoryPageContent> {
  late final HistoryController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HistoryController();
    _controller.load();
  }

  @override
  void didUpdateWidget(covariant HistoryPageContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller.load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus semua riwayat?',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        content: Text(
          'Semua riwayat pemindaian produk di perangkat ini akan dihapus.',
          style: GoogleFonts.outfit(
            fontSize: 14,
            color: AppColors.mutedText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Batal',
              style: GoogleFonts.outfit(color: AppColors.mutedText),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Hapus',
              style: GoogleFonts.outfit(
                color: AppColors.statusWarningText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _controller.clearAll();
    }
  }

  void _openRecord(ScanRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultPage(
          result: record.result,
          skinType: record.skinType,
          rawIngredients:
              record.result.detectedIngredients.map((e) => e.name).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final records = _controller.records;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.historyTitle,
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                          letterSpacing: -1.0,
                        ),
                      ),
                    ),
                    if (records.isNotEmpty)
                      TextButton(
                        onPressed: _confirmClearAll,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.mutedText,
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: Text(
                          'Hapus semua',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(child: _buildBody(records)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(List<ScanRecord> records) {
    if (_controller.isLoading && records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Memuat riwayat...',
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: AppColors.mutedText,
              ),
            ),
          ],
        ),
      );
    }

    if (_controller.errorMessage != null && records.isEmpty) {
      return _ErrorState(
        message: _controller.errorMessage!,
        onRetry: _controller.load,
      );
    }

    if (records.isEmpty) {
      return const _EmptyState();
    }

    return RefreshIndicator(
      color: AppColors.darkText,
      backgroundColor: AppColors.white,
      onRefresh: _controller.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: records.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final record = records[index];
          return _HistoryCard(
            record: record,
            onTap: () => _openRecord(record),
            onDelete: () => _controller.delete(record.id),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ScanRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryCard({
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  Color get _statusBg => switch (record.result.overallStatus) {
        OverallStatus.safe => AppColors.statusGoodBg,
        OverallStatus.warning => AppColors.statusWarningBg,
        OverallStatus.caution => AppColors.statusCautionBg,
      };

  Color get _statusText => switch (record.result.overallStatus) {
        OverallStatus.safe => AppColors.statusGoodText,
        OverallStatus.warning => AppColors.statusWarningText,
        OverallStatus.caution => AppColors.statusCautionText,
      };

  IconData get _statusIcon => switch (record.result.overallStatus) {
        OverallStatus.safe => Icons.check_circle_outline_rounded,
        OverallStatus.warning => Icons.warning_amber_rounded,
        OverallStatus.caution => Icons.info_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final flaggedCount = record.result.flaggedIngredients.length;
    final summary = record.result.summary.trim();

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.stone200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _statusBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_statusIcon, size: 14, color: _statusText),
                        const SizedBox(width: 5),
                        Text(
                          record.result.overallStatus.label,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _statusText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    record.relativeDate,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.mutedText,
                    ),
                    tooltip: 'Hapus riwayat',
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                record.productLabel,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
              ),
              if (summary.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppColors.mutedText,
                    height: 1.45,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.lavender,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Kulit ${record.skinType.label.toLowerCase()}',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.darkText,
                      ),
                    ),
                  ),
                  if (flaggedCount > 0) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$flaggedCount bahan perlu diperhatikan',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.mutedText,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.stone100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.history_rounded,
              size: 28,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada riwayat pemindaian produk',
            style: GoogleFonts.outfit(fontSize: 15, color: AppColors.mutedText),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.historyEmptyHint,
            style: GoogleFonts.outfit(fontSize: 13, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 14, color: AppColors.mutedText),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: Text(
              AppStrings.retry,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
