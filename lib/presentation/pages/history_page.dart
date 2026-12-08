import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

class HistoryPageContent extends StatelessWidget {
  const HistoryPageContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Text(
              AppStrings.historyTitle,
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
                letterSpacing: -1.0,
              ),
            ),
            const SizedBox(height: 20),
            const Expanded(child: _EmptyState()),
          ],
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
