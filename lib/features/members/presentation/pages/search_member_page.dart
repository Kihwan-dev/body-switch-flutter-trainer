import "dart:async";

import "package:body_switch_flutter_trainer/features/home/di/home_providers.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/branch_notifier.dart";
import "package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart";
import "package:body_switch_flutter_trainer/features/members/presentation/routes/member_detail_route_args.dart";
import "package:body_switch_flutter_trainer/features/members/presentation/widgets/member_card.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";

import "../../../../core/theme/app_colors.dart";

class SearchMemberPage extends ConsumerStatefulWidget {
  final int? branchId;
  final String? classType;

  const SearchMemberPage({
    super.key,
    this.branchId,
    this.classType,
  });

  @override
  ConsumerState<SearchMemberPage> createState() => _SearchMemberPageState();
}

class _SearchMemberPageState extends ConsumerState<SearchMemberPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  Timer? _debounceTimer;

  String _lastQuery = "";
  bool _isLoading = false;
  String? _error;
  List<MemberEntity> _members = <MemberEntity>[];

  int _searchSeq = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _searchFocusNode.requestFocus();
      _performSearch("", force: true);
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});

    final query = _searchController.text.trim();

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query, {bool force = false}) async {
    final normalized = query.trim();

    if (!force && normalized == _lastQuery) return;
    _lastQuery = normalized;

    final int seq = ++_searchSeq;

    final selectedBranch = ref.read(selectedBranchProvider);
    final branchId = widget.branchId ?? selectedBranch?.branchId;
    final classType = (widget.classType ?? "PRIVATE_LESSON").trim();

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = ref.read(homeRepositoryProvider);

      final result = await repo.fetchMembers(
        branchId: branchId,
        classType: classType,
        searchInput: normalized, // 빈 문자열이면 query param 미전송 = 전체 목록
      );

      if (!mounted) return;
      if (seq != _searchSeq) return;

      setState(() {
        _members = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (seq != _searchSeq) return;

      setState(() {
        _members = <MemberEntity>[];
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _searchController.clear();
    _performSearch("", force: true);
  }

  void _onMemberTap(MemberEntity member) {
    final selectedBranch = ref.read(selectedBranchProvider);
    final branchId = widget.branchId ?? selectedBranch?.branchId;

    if (branchId == null) {
      _showInfoDialog("지점을 먼저 선택해주세요.");
      return;
    }

    final classType = (widget.classType ?? "PRIVATE_LESSON").trim();
    final memberId = (member.memberId ?? "").trim();

    if (memberId.isEmpty || classType.isEmpty) {
      _showInfoDialog("회원 상세로 이동할 수 없습니다.");
      return;
    }

    context.pushNamed(
      "member-detail",
      extra: MemberDetailRouteArgs(
        memberId: memberId,
        branchId: branchId,
        classType: classType,
        memberName: member.memberName,
        branchName: member.branchName,
      ),
    );
  }

  void _showInfoDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("확인"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.colorF1,
            width: 1,
          ),
        ),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: SvgPicture.asset(
            "assets/icons/ic_close.svg",
            width: 16,
            height: 16,
          ),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          "회원 검색",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
            child: Row(
              children: [
                const Text(
                  "전지점",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(width: 15),
                SvgPicture.asset(
                  "assets/icons/ic_arrow_drop_down.svg",
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.colorF8,
                borderRadius: BorderRadius.circular(0),
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) => _performSearch(value, force: true),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black,
                ),
                decoration: InputDecoration(
                  hintText: "회원명을 입력하여 주세요",
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.color94,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: SvgPicture.asset(
                            "assets/icons/ic_clear_text.svg",
                            width: 20,
                            height: 20,
                          ),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  )
                : (_error != null)
                    ? ListView(
                        children: [
                          const SizedBox(height: 140),
                          Center(
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      )
                    : _members.isEmpty
                        ? Container()
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                            itemCount: _members.length,
                            itemBuilder: (context, index) {
                              final m = _members[index];
                              final name = (m.memberName ?? "-").trim();
                              final safeName = name.isEmpty ? "-" : name;

                              return MemberCard(
                                name: safeName,
                                imageUrl: m.profileImage,
                                actionLabel: "회원 상세",
                                onTap: () => _onMemberTap(m),
                                onActionTap: () => _onMemberTap(m),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
