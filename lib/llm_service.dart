import 'package:flutter/material.dart';
import 'package:llm_toolkit/llm_toolkit.dart';

class LlmService {
  final ValueNotifier<bool> isModelLoaded = ValueNotifier(false);

  void initialize() {
    LLMToolkit.instance.initialize();
  }

  Future<void> loadModel(String modelPath) async {
    try {
      await LLMToolkit.instance.loadModel(
        modelPath,
        config: InferenceConfig.mobile(),
      );
      isModelLoaded.value = true;
    } catch (e) {
      print('Error loading model: $e');
    }
  }

  Stream<String> generateResponse(String prompt) {
    if (!isModelLoaded.value) {
      return Stream.value('Please download a model first.');
    }
    return LLMToolkit.instance.generateText(
      prompt,
      params: GenerationParams.balanced(),
    );
  }
}
