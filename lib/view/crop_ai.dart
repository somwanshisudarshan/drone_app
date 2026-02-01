import 'dart:typed_data';
import 'package:drone_app/model/gemini_ai_service.dart';
import 'package:drone_app/theme/colors.dart';
import 'package:drone_app/theme/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CropDetectionChatScreen extends StatefulWidget {
  final Uint8List? cropImageBytes;

  const CropDetectionChatScreen({Key? key, this.cropImageBytes})
      : super(key: key);

  @override
  State<CropDetectionChatScreen> createState() =>
      _CropDetectionChatScreenState();
}

class _CropDetectionChatScreenState extends State<CropDetectionChatScreen> {
  final GeminiService _geminiService = GeminiService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    if (widget.cropImageBytes != null) {
      _messages.add({
        'isUser': false,
        'message': 'Analyzing crop image...'
      });
      _analyzeCrop(widget.cropImageBytes!);
    }
  }

  Future<void> _analyzeCrop(Uint8List bytes) async {
    setState(() => _loading = true);

    final result =
        await _geminiService.analyzeCropImage(imageBytes: bytes);

    setState(() {
      _loading = false;
      _messages.add({'isUser': false, 'message': result});
    });

    _scrollToBottom();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({'isUser': true, 'message': text});
      _loading = true;
    });

    _controller.clear();

    final response = await _geminiService.chat(message: text);

    setState(() {
      _loading = false;
      _messages.add({'isUser': false, 'message': response});
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          'Crop Disease Detection',
          style: AppText.heading1,
        ),
        leading: IconButton(
          icon:  Icon(Icons.arrow_back, color: AppColors.icon),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          if (widget.cropImageBytes != null)
            Padding(
              padding: EdgeInsets.all(12.w),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.memory(
                  widget.cropImageBytes!,
                  height: 180.h,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              itemCount: _messages.length + (_loading ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length && _loading) {
                  return const _TypingIndicator();
                }
                final msg = _messages[i];
                return _chatBubble(msg['isUser'], msg['message']);
              },
            ),
          ),
          _chatInput(),
        ],
      ),
    );
  }

  Widget _chatInput() {
    return Container(
      margin: EdgeInsets.all(12.w),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: AppText.inputText,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Ask about your crop...',
                hintStyle: AppText.bodySecondary,
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.primaryAccent,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: () => _sendMessage(_controller.text),
            ),
          )
        ],
      ),
    );
  }

  Widget _chatBubble(bool isUser, String text) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primaryAccent : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            topRight: Radius.circular(16.r),
            bottomLeft: Radius.circular(isUser ? 16.r : 0),
            bottomRight: Radius.circular(isUser ? 0 : 16.r),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: isUser
              ? AppText.buttonPrimary.copyWith(fontSize: 14.sp)
              : AppText.body.copyWith(fontSize: 14.sp),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.w),
      child: Text(
        'AI is analyzing...',
        style: AppText.bodySecondary,
      ),
    );
  }
}
