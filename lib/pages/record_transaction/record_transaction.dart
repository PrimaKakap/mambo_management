//lib/pages/record_transaction/record_transaction.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/cards/transaction_input_card.dart';
import '../../data/models/transaction_category.dart';
import 'bloc/record_transaction_bloc.dart';
import 'bloc/record_transaction_event.dart';
import 'bloc/record_transaction_state.dart';

class RecordTransactionPage extends StatelessWidget {
  final TransactionCategoryItem category;

  const RecordTransactionPage({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecordTransactionBloc(category: category),
      child: const _RecordTransactionView(),
    );
  }
}

class _RecordTransactionView extends StatefulWidget {
  const _RecordTransactionView();

  @override
  State<_RecordTransactionView> createState() => _RecordTransactionViewState();
}

class _RecordTransactionViewState extends State<_RecordTransactionView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const headerBg = AppColors.brownPrimary;
    final bottomBarBg =
        isDark ? const Color(0xFF26170D) : AppColors.brownDarkBase;
    final addMoreBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final addMoreFg = isDark ? Colors.white : AppColors.brownPrimary;

    return BlocConsumer<RecordTransactionBloc, RecordTransactionState>(
      listener: (context, state) {
        if (state.submittedResult != null) {
          Navigator.pop(context, state.submittedResult);
          return;
        }

        if (state.warningMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.warningMessage!),
                backgroundColor: const Color(0xFFD93025),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ),
            );
        }

        if (state.shouldScrollToBottom) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOut,
              );
            }
            state.targetFocus?.requestFocus();
          });
        } else {
          state.targetFocus?.requestFocus();
        }
      },
      builder: (context, state) {
        final bloc = context.read<RecordTransactionBloc>();
        final isExpense = state.category.type == TransactionType.expense;
        final submitLabel = isExpense ? 'Catat pengeluaran' : 'Catat pemasukan';

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: headerBg,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: bottomBarBg,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: Scaffold(
            appBar: _buildHeader(context, state.category.name, headerBg),
            body: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
              child: Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return TransactionInputCard(
                        index: index,
                        entry: state.entries[index],
                        type: state.category.type,
                        canDelete: state.entries.length > 1,
                        onDelete: () => bloc.add(RemoveTransactionEntry(index)),
                        onChanged: () => bloc.add(EntryInputUpdated()),
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  Material(
                    color: addMoreBg,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => bloc.add(AddTransactionEntry()),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, color: addMoreFg, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Tambahkan banyak',
                              style: TextStyle(
                                color: addMoreFg,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: _buildStickyBottomBar(
              context: context,
              bottomBarBg: bottomBarBg,
              submitLabel: submitLabel,
              onSubmit: () => bloc.add(SubmitTransactionEntries()),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildHeader(
    BuildContext context,
    String rawTitle,
    Color headerBg,
  ) {
    final title = rawTitle
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Container(
        color: headerBg,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Transform.scale(
                      scaleX: -1,
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStickyBottomBar({
    required BuildContext context,
    required Color bottomBarBg,
    required String submitLabel,
    required VoidCallback onSubmit,
  }) {
    return Container(
      color: bottomBarBg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(
                      color: AppColors.creamSurface,
                      width: 1.3,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Batalkan',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ElevatedButton(
                  onPressed: onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.creamSurface,
                    foregroundColor: AppColors.brownPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    submitLabel,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}