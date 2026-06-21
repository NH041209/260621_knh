/*
 * [기말고사 과제: 어플리케이션 제작 - 하루의 한 장, 기록 노트]
 * 주제: 실제 달력 기반, 갤러리 사진 업로드 기능을 포함한 포토 다이어리 앱
 * 출처: Gemini AI 작성, Flutter 공식 문서 (DateTime, image_picker 활용)
 */

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const PicLogApp());
}

class PicLogApp extends StatelessWidget {
  const PicLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '하루의 한 장, 기록 노트',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(
          0xFF161618,
        ), // 스크린샷과 유사한 고급스러운 다크 네이비/블랙
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF161618),
          elevation: 0,
        ),
      ),
      home: const CalendarJournalScreen(),
    );
  }
}

class CalendarJournalScreen extends StatefulWidget {
  const CalendarJournalScreen({super.key});

  @override
  State<CalendarJournalScreen> createState() => _CalendarJournalScreenState();
}

class _CalendarJournalScreenState extends State<CalendarJournalScreen> {
  // 실제 달력 구현을 위한 기준 날짜 (2026년 1월로 시작)
  DateTime _currentMonth = DateTime(2026, 1, 1);
  DateTime _selectedDate = DateTime(2026, 1, 1);

  // 일기 데이터 저장소 (Key: "YYYY-MM-DD", Value: {imagePath, memo})
  final Map<String, Map<String, String>> _journalData = {};
  final ImagePicker _picker = ImagePicker();

  // 날짜 형식 변환기 (Map의 Key로 사용)
  String _getDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  // 달력 이동 함수
  void _changeMonth(int offset) {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + offset,
        1,
      );
      _selectedDate = _currentMonth; // 달을 바꾸면 1일로 선택 초기화
    });
  }

  // 일기 작성 팝업창
  void _showWriteDialog(DateTime date) {
    final TextEditingController memoController = TextEditingController();
    String? selectedImagePath;
    String dateKey = _getDateKey(date);

    // 기존 데이터 불러오기
    if (_journalData.containsKey(dateKey)) {
      memoController.text = _journalData[dateKey]!['memo']!;
      selectedImagePath = _journalData[dateKey]!['imagePath'];
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF222225),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Text(
                '${date.month}월 ${date.day}일의 기록',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 갤러리 업로드 버튼
                    GestureDetector(
                      onTap: () async {
                        final XFile? image = await _picker.pickImage(
                          source: ImageSource.gallery,
                        );
                        if (image != null) {
                          setDialogState(() {
                            selectedImagePath = image.path;
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          color: const Color(0xFF333338),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.3),
                          ),
                        ),
                        child: selectedImagePath == null
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_rounded,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    '여기를 눌러 갤러리에서 사진 업로드',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  File(selectedImagePath!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // 메모 입력칸
                    TextField(
                      controller: memoController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: '오늘을 기록해 보세요.',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: const Color(0xFF333338),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    if (selectedImagePath != null ||
                        memoController.text.isNotEmpty) {
                      setState(() {
                        _journalData[dateKey] = {
                          'imagePath': selectedImagePath ?? '',
                          'memo': memoController.text,
                        };
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    '저장',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 해당 월의 1일의 요일 (1:월요일 ~ 7:일요일) 및 총 일수 계산 로직
    int daysInMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + 1,
      0,
    ).day;
    int firstWeekday = DateTime(
      _currentMonth.year,
      _currentMonth.month,
      1,
    ).weekday;

    // 일요일을 맨 앞으로 오게 하기 위한 요일 오프셋 조정 (일요일이 1칸, 월요일이 2칸...)
    int emptyCells = firstWeekday == 7 ? 0 : firstWeekday;

    String selectedKey = _getDateKey(_selectedDate);
    bool hasData = _journalData.containsKey(selectedKey);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '하루의 한 장, 기록 노트',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 월 이동 컨트롤러
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  onPressed: () => _changeMonth(-1),
                ),
                Text(
                  '${_currentMonth.year}년 ${_currentMonth.month.toString().padLeft(2, '0')}월',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
          ),

          // 요일 헤더 (스크린샷 참고)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['일', '월', '화', '수', '목', '금', '토'].map((day) {
                return SizedBox(
                  width: 40,
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        color: day == '일' ? Colors.redAccent : Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // 달력 그리드 영역
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.7, // ★ 직사각형(세로로 긴) 캘린더 셀 비율 설정
                ),
                itemCount: daysInMonth + emptyCells,
                itemBuilder: (context, index) {
                  if (index < emptyCells) return const SizedBox(); // 1일 이전의 빈 칸

                  int day = index - emptyCells + 1;
                  DateTime cellDate = DateTime(
                    _currentMonth.year,
                    _currentMonth.month,
                    day,
                  );
                  String cellKey = _getDateKey(cellDate);

                  bool isSelected =
                      _selectedDate.year == cellDate.year &&
                      _selectedDate.month == cellDate.month &&
                      _selectedDate.day == cellDate.day;
                  bool dayHasData = _journalData.containsKey(cellKey);
                  String? cellImagePath = dayHasData
                      ? _journalData[cellKey]!['imagePath']
                      : null;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDate = cellDate;
                      });
                    },
                    onDoubleTap: () => _showWriteDialog(cellDate),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 업로드된 사진이 있으면 셀 가득 채우기 (스크린샷 연출)
                          if (dayHasData &&
                              cellImagePath != null &&
                              cellImagePath.isNotEmpty)
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: Image.file(
                                  File(cellImagePath),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          // 사진이 없으면 숫자만, 있으면 배경때문에 숫자를 숨기거나 반투명 처리
                          if (!dayHasData ||
                              cellImagePath == null ||
                              cellImagePath.isEmpty)
                            Text(
                              '$day',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const Divider(color: Colors.white12, thickness: 1, height: 1),

          // 하단 상세보기 구역
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: const Color(0xFF1E1E20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.month}월 ${_selectedDate.day}일의 노트',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            hasData
                                ? Icons.edit_note_rounded
                                : Icons.post_add_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => _showWriteDialog(_selectedDate),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (hasData) ...[
                      if (_journalData[selectedKey]!['imagePath']!.isNotEmpty)
                        Container(
                          width: double.infinity,
                          height: 200,
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(_journalData[selectedKey]!['imagePath']!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      Text(
                        _journalData[selectedKey]!['memo']!,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: Colors.white70,
                        ),
                      ),
                    ] else ...[
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 30),
                          child: Text(
                            '기록된 사진과 메모가 없습니다.',
                            style: TextStyle(color: Colors.white38),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
