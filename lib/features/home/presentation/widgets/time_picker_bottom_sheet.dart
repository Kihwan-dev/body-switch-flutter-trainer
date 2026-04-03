import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class TimePickerBottomSheet extends StatefulWidget {
  final String title;
  final String? initialTime; // "HH:mm" 형식
  final Function(String) onTimeSelected; // 선택된 시간 콜백

  const TimePickerBottomSheet({
    super.key,
    required this.title,
    this.initialTime,
    required this.onTimeSelected,
  });

  @override
  State<TimePickerBottomSheet> createState() => _TimePickerBottomSheetState();
}

class _TimePickerBottomSheetState extends State<TimePickerBottomSheet> {
  late FixedExtentScrollController _periodController;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  int _selectedPeriod = 0; // 0: 오전, 1: 오후
  int _selectedHour = 12; // 1-12
  int _selectedMinute = 0; // 0-59

  final List<String> _periods = ['오전', '오후'];

  @override
  void initState() {
    super.initState();
    
    // 초기 시간 파싱
    if (widget.initialTime != null) {
      final parts = widget.initialTime!.split(':');
      if (parts.length == 2) {
        final hour24 = int.tryParse(parts[0]) ?? 12;
        final minute = int.tryParse(parts[1]) ?? 0;
        
        // 24시간 형식을 12시간 형식으로 변환
        if (hour24 == 0) {
          _selectedPeriod = 0; // 오전
          _selectedHour = 12;
        } else if (hour24 < 12) {
          _selectedPeriod = 0; // 오전
          _selectedHour = hour24;
        } else if (hour24 == 12) {
          _selectedPeriod = 1; // 오후
          _selectedHour = 12;
        } else {
          _selectedPeriod = 1; // 오후
          _selectedHour = hour24 - 12;
        }
        
        _selectedMinute = minute;
      }
    }

    _periodController = FixedExtentScrollController(initialItem: _selectedPeriod);
    _hourController = FixedExtentScrollController(initialItem: _selectedHour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _selectedMinute);
  }

  @override
  void dispose() {
    _periodController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  String _convertTo24HourFormat() {
    final isPM = _selectedPeriod == 1;
    
    int hour24;
    if (isPM && _selectedHour != 12) {
      hour24 = _selectedHour + 12;
    } else if (!isPM && _selectedHour == 12) {
      hour24 = 0;
    } else {
      hour24 = _selectedHour;
    }
    
    final hourStr = hour24.toString().padLeft(2, '0');
    final minuteStr = _selectedMinute.toString().padLeft(2, '0');
    
    return '$hourStr:$minuteStr';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 30, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 제목
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // 피커 영역
              SizedBox(
                height: 200,
                child: Stack(
                  children: [
                    // 선택 영역 배경
                    Center(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.colorF8,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    
                    // 피커들
                    Row(
                      children: [
                        // 오전/오후
                        Expanded(
                          child: _buildPicker(
                            controller: _periodController,
                            itemCount: _periods.length,
                            onSelectedItemChanged: (index) {
                              setState(() {
                                _selectedPeriod = index;
                              });
                            },
                            itemBuilder: (index) => _periods[index],
                          ),
                        ),
                        
                        // 시간 (1-12)
                        Expanded(
                          child: _buildPicker(
                            controller: _hourController,
                            itemCount: 12,
                            onSelectedItemChanged: (index) {
                              setState(() {
                                _selectedHour = index + 1;
                              });
                            },
                            itemBuilder: (index) => (index + 1).toString().padLeft(2, '0'),
                          ),
                        ),
                        
                        // 분 (0-59)
                        Expanded(
                          child: _buildPicker(
                            controller: _minuteController,
                            itemCount: 60,
                            onSelectedItemChanged: (index) {
                              setState(() {
                                _selectedMinute = index;
                              });
                            },
                            itemBuilder: (index) => index.toString().padLeft(2, '0'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 8),
              
              // 확인 버튼
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    final time24 = _convertTo24HourFormat();
                    widget.onTimeSelected(time24);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    '확인',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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

  Widget _buildPicker({
    required FixedExtentScrollController controller,
    required int itemCount,
    required Function(int) onSelectedItemChanged,
    required String Function(int) itemBuilder,
  }) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 40,
      diameterRatio: 1.5,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (index) {
        onSelectedItemChanged(index);
        // 상태 업데이트를 위해 setState 트리거
        if (mounted) {
          setState(() {});
        }
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: itemCount,
        builder: (context, index) {
          bool isSelected = false;
          if (controller.hasClients) {
            isSelected = controller.selectedItem == index;
          }
          
          return Center(
            child: Text(
              itemBuilder(index),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.black,
              ),
            ),
          );
        },
      ),
    );
  }
}

// Helper 함수
void showTimePickerBottomSheet({
  required BuildContext context,
  required String title,
  String? initialTime,
  required Function(String) onTimeSelected,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => TimePickerBottomSheet(
      title: title,
      initialTime: initialTime,
      onTimeSelected: onTimeSelected,
    ),
  );
}
