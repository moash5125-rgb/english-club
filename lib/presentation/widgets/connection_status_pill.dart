import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_themes.dart';
import '../providers/app_providers.dart';
import '../../data/sync/sync_engine.dart';

class ConnectionStatusPill extends ConsumerWidget {
  const ConnectionStatusPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncStateAsync = ref.watch(syncStateProvider);
    final syncState = syncStateAsync.value ?? SyncConnectionState.offline;

    Color dotColor;
    String statusText;

    switch (syncState) {
      case SyncConnectionState.synced:
        dotColor = const Color(0xFF43FFBB); // Radiant Mint
        statusText = 'Cloud Synced';
        break;
      case SyncConnectionState.syncing:
        dotColor = LuxuryEmeraldColors.primary;
        statusText = 'Syncing...';
        break;
      case SyncConnectionState.online:
        dotColor = const Color(0xFF00E5FF); // Neon Cyan
        statusText = 'Online';
        break;
      case SyncConnectionState.error:
        dotColor = LuxuryEmeraldColors.error;
        statusText = 'Sync Error';
        break;
      case SyncConnectionState.offline:
        dotColor = LuxuryEmeraldColors.outline;
        statusText = 'Offline Vault';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: LuxuryEmeraldColors.surfaceContainerLowest.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.3),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withOpacity(0.6),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            statusText.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: LuxuryEmeraldColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
