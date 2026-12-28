import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Article {
  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.topic,
    required this.minutes,
  });

  final String id;
  final String title;
  final String summary;
  final String topic;
  final int minutes;

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: json['id'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        topic: json['topic'] as String,
        minutes: json['minutes'] as int,
      );

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return title.toLowerCase().contains(q) || summary.toLowerCase().contains(q);
  }
}

/// Articles ship inside the app, so they can be read offline.
Future<List<Article>> loadArticles(AssetBundle bundle) async {
  final raw = await bundle.loadString('assets/articles/index.json');
  return [
    for (final item in jsonDecode(raw) as List)
      Article.fromJson(item as Map<String, dynamic>),
  ];
}

Future<String> loadArticleBody(AssetBundle bundle, String id) =>
    bundle.loadString('assets/articles/$id.md');

/// Ids of saved articles, kept on this device.
class SavedStore {
  static const _key = 'saved';
  final _prefs = SharedPreferencesAsync();

  Future<Set<String>> load() async =>
      (await _prefs.getStringList(_key) ?? const []).toSet();

  Future<void> write(Set<String> ids) =>
      _prefs.setStringList(_key, ids.toList());
}

class Project {
  const Project(this.title, this.summary, this.group, this.url);

  final String title;
  final String summary;
  final String group;
  final String url;
}

const _github = 'https://github.com/vaibhavhariramani';

const projects = [
  Project('Local Bazaar', 'Multi-store shopping: customer, admin and rider apps on one Firebase backend.', 'Apps', '$_github/local-bazaar'),
  Project('Fitness Buddy', 'Workouts, nutrition and weight tracking in Flutter.', 'Apps', '$_github/fitness_buddy'),
  Project('Travel Buddy', 'A travel companion app.', 'Apps', '$_github/Travel-Buddy-App'),
  Project('Text Scanner', 'Copy text out of photos with on-device recognition.', 'Apps', '$_github/Text-Scanner-App-using-OCR-Flutter'),
  Project('flutter_dashboard', 'A Flutter package for widgets and UI components.', 'Apps', '$_github/flutter_dashboard'),
  Project('Eye blink detection', 'Real-time blink detection with OpenCV, Python and dlib.', 'Computer vision', 'https://www.youtube.com/watch?v=YpYyPmpBJNU'),
  Project('Gesture control mouse', 'Move the mouse with your hand and a webcam.', 'Computer vision', 'https://www.youtube.com/watch?v=g4MkbI6Xy3g'),
  Project('Age, gender and emotion detection', 'Facial attribute analysis on live webcam video.', 'Computer vision', 'https://www.youtube.com/watch?v=iCygIdHNRTA'),
  Project('Vehicle detection', 'SVM with HOG features in OpenCV.', 'Computer vision', 'https://www.youtube.com/watch?v=rV89KM6izi8'),
  Project('Face mask detector', 'Spots masks on live video with Keras.', 'Computer vision', '$_github/Face-Mask-Detection'),
  Project('Breast cancer prediction', 'A machine learning model deployed end to end with Flask.', 'Machine learning', '$_github/Breast_Cancer_Detection_ML-with-Web-End-Deployment'),
  Project('Car price prediction', 'Regression on used car listings.', 'Machine learning', '$_github/Car-price-prediction'),
  Project('House price prediction', 'Regression with a web front end.', 'Machine learning', '$_github/House-Price-Prediction-with-frontend-Application'),
  Project('Azure DevOps pipeline', 'Build and release pipelines, step by step.', 'Cloud', '$_github/Azure-DevOps-Build-and-Release-Pipeline'),
  Project('Terraform on AKS', 'Kubernetes on Azure as code.', 'Cloud', '$_github/Terraform_AKS'),
];

const links = [
  ('Website', 'https://vaibhavhariramani.com'),
  ('GitHub', _github),
  ('LinkedIn', 'https://www.linkedin.com/in/vaibhav-hariramani-087488186/'),
  ('YouTube: Geeky Bawa', 'https://www.youtube.com/channel/UCy7amUpLnsRLEMIaJGGBYog'),
  ('YouTube: Ghummakkad Bawa', 'https://www.youtube.com/channel/UCXxjFKZ8-25Qn3DzvMJ_arA'),
  ('Email', 'mailto:vaibhav.hariramani01@gmail.com'),
];

const privacyPolicyUrl = '$_github/The-Vaibhav-Hariramani-App/blob/master/PRIVACY.md';
