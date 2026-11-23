import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_themes.dart';
import '../../../core/widgets/tactile_press.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/user_progress_model.dart';
import '../../providers/app_providers.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<UserModel> _students = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    final db = ref.read(appDatabaseProvider);
    final list = await db.getAllStudents();
    if (mounted) {
      setState(() {
        _students = list;
        _isLoading = false;
      });
    }
  }

  List<UserModel> get _filteredStudents {
    if (_searchQuery.isEmpty) return _students;
    final q = _searchQuery.toLowerCase();
    return _students.where((s) {
      return s.fullName.toLowerCase().contains(q) ||
          s.username.toLowerCase().contains(q);
    }).toList();
  }

  void _showStudentDetail(UserModel student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _StudentDetailSheet(
        student: student,
        onReset: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              backgroundColor: const Color(0xFF102320),
              title: Text('Reset Progress?', style: GoogleFonts.playfairDisplay(color: Colors.white)),
              content: Text(
                'This will clear all completed skills, stars, and trophies for ${student.fullName}.',
                style: GoogleFonts.plusJakartaSans(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(c).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFB4AB)),
                  onPressed: () => Navigator.of(c).pop(true),
                  child: const Text('Reset', style: TextStyle(color: Color(0xFF690005))),
                ),
              ],
            ),
          );

          if (confirmed == true) {
            final db = ref.read(appDatabaseProvider);
            await db.resetStudentProgress(student.id);
            if (ctx.mounted) Navigator.of(ctx).pop();
            if (mounted) {
              _loadStudents();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Progress reset for ${student.fullName}')),
              );
            }
          }
        },
        onDelete: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              backgroundColor: const Color(0xFF102320),
              title: Text('Delete Student?', style: GoogleFonts.playfairDisplay(color: Colors.white)),
              content: Text(
                'Are you sure you want to delete ${student.fullName} (@${student.username})?',
                style: GoogleFonts.plusJakartaSans(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(c).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () => Navigator.of(c).pop(true),
                  child: const Text('Delete', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );

          if (confirmed == true) {
            final db = ref.read(appDatabaseProvider);
            await db.deleteStudent(student.id);
            if (ctx.mounted) Navigator.of(ctx).pop();
            if (mounted) {
              _loadStudents();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Student ${student.fullName} deleted')),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredStudents;

    return Scaffold(
      backgroundColor: LuxuryEmeraldColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF071F1C),
              Color(0xFF041614),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    TactilePress(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF102320),
                          border: Border.all(color: LuxuryEmeraldColors.accentGold.withOpacity(0.5)),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          color: LuxuryEmeraldColors.accentGold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Candidate Registry',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: LuxuryEmeraldColors.accentGold,
                          ),
                        ),
                        Text(
                          '${_students.length} Registered Students',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: LuxuryEmeraldColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF102320),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, size: 20, color: LuxuryEmeraldColors.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (val) => setState(() => _searchQuery = val.trim()),
                          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Search by full name or @username...',
                            hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white38),
                          ),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                          child: const Icon(Icons.clear_rounded, size: 18, color: Colors.white54),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Students List
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: LuxuryEmeraldColors.accentGold),
                      )
                    : filtered.isEmpty
                        ? Center(
                            child: Text(
                              _searchQuery.isEmpty ? 'No registered students yet' : 'No matching students found',
                              style: GoogleFonts.plusJakartaSans(color: Colors.white54),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final student = filtered[idx];
                              return TactilePress(
                                onTap: () => _showStudentDetail(student),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF102320).withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      // Avatar
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: LuxuryEmeraldColors.accentGold, width: 1.5),
                                        ),
                                        child: ClipOval(
                                          child: Image.asset(
                                            student.avatarPath,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const Icon(
                                              Icons.person_rounded,
                                              color: LuxuryEmeraldColors.accentGold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      // Student Info
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              student.fullName,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '@${student.username}',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                color: LuxuryEmeraldColors.secondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Badges: Stars & Trophies
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1B2D2A),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.star_rounded, size: 14, color: LuxuryEmeraldColors.accentGold),
                                                const SizedBox(width: 3),
                                                Text(
                                                  '${student.stars}',
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: LuxuryEmeraldColors.accentGold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentDetailSheet extends ConsumerStatefulWidget {
  final UserModel student;
  final VoidCallback onReset;
  final VoidCallback onDelete;

  const _StudentDetailSheet({
    required this.student,
    required this.onReset,
    required this.onDelete,
  });

  @override
  ConsumerState<_StudentDetailSheet> createState() => _StudentDetailSheetState();
}

class _StudentDetailSheetState extends ConsumerState<_StudentDetailSheet> {
  List<UserProgressModel> _progress = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final db = ref.read(appDatabaseProvider);
    final p = await db.getUserProgress(widget.student.id);
    if (mounted) {
      setState(() {
        _progress = p;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF071F1C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Student Header
          Row(
            children: [
              ClipOval(
                child: Image.asset(
                  widget.student.avatarPath,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 40),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.student.fullName,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '@${widget.student.username} • Enrolled Candidate',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: LuxuryEmeraldColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Quick Metric Badges
          Row(
            children: [
              _metricPill('STARS', '${widget.student.stars}', LuxuryEmeraldColors.accentGold),
              const SizedBox(width: 8),
              _metricPill('TROPHIES', '${widget.student.trophies}', LuxuryEmeraldColors.secondary),
              const SizedBox(width: 8),
              _metricPill('KIDS LVL', '${widget.student.currentKidsLevel}', const Color(0xFF4FA8FF)),
              const SizedBox(width: 8),
              _metricPill('YOUTH LVL', '${widget.student.currentYouthLevel}', const Color(0xFFFF8A00)),
            ],
          ),
          const SizedBox(height: 20),

          Text(
            'Curriculum Progress Breakdown',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 10),

          // Progress List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: LuxuryEmeraldColors.accentGold))
                : _progress.isEmpty
                    ? Center(
                        child: Text(
                          'No exercises recorded yet for this student.',
                          style: GoogleFonts.plusJakartaSans(color: Colors.white38),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _progress.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, idx) {
                          final prog = _progress[idx];
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF102320),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${prog.levelId.toUpperCase()} • ${prog.skill.toUpperCase()}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Updated: ${prog.updatedAt.split('T').first}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        color: Colors.white38,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: prog.completed
                                        ? LuxuryEmeraldColors.accentGold.withOpacity(0.2)
                                        : Colors.white10,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    prog.completed ? 'COMPLETED' : 'IN PROGRESS',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: prog.completed
                                          ? LuxuryEmeraldColors.accentGold
                                          : Colors.white54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              Expanded(
                child: TactilePress(
                  onTap: widget.onReset,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      color: const Color(0xFF1B2D2A),
                      border: Border.all(color: Colors.orangeAccent.withOpacity(0.5)),
                    ),
                    child: Center(
                      child: Text(
                        'RESET PROGRESS',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.orangeAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TactilePress(
                  onTap: widget.onDelete,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      color: const Color(0xFF381010),
                      border: Border.all(color: const Color(0xFFFFB4AB).withOpacity(0.5)),
                    ),
                    child: Center(
                      child: Text(
                        'DELETE STUDENT',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFFB4AB),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricPill(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF102320),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: Colors.white38,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
