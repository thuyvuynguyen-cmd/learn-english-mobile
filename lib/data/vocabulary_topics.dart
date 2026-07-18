import 'package:flutter/material.dart';

import '../models/vocab_topic.dart';

/// Port of `src/data/vocabulary-topics.js` from the web app.
final List<VocabTopic> vocabularyTopics = [
  VocabTopic(id: 1, title: 'Daily Life', titleVi: 'Cuộc sống hằng ngày', emoji: '🏠', iconBg: Colors.blue.shade100),
  VocabTopic(id: 2, title: 'Food & Drink', titleVi: 'Ẩm thực', emoji: '🍜', iconBg: Colors.orange.shade100),
  VocabTopic(id: 3, title: 'Travel', titleVi: 'Du lịch', emoji: '✈️', iconBg: Colors.lightBlue.shade100),
  VocabTopic(id: 4, title: 'Business', titleVi: 'Kinh doanh', emoji: '💼', iconBg: Colors.deepPurple.shade100),
  VocabTopic(id: 5, title: 'Technology', titleVi: 'Công nghệ', emoji: '💻', iconBg: Colors.green.shade100),
  VocabTopic(id: 6, title: 'Health & Body', titleVi: 'Sức khỏe', emoji: '🏃', iconBg: Colors.pink.shade100),
  VocabTopic(id: 7, title: 'Nature', titleVi: 'Thiên nhiên', emoji: '🌿', iconBg: Colors.lightGreen.shade100),
  VocabTopic(id: 8, title: 'Sports', titleVi: 'Thể thao', emoji: '⚽', iconBg: Colors.yellow.shade100),
  VocabTopic(id: 9, title: 'Education', titleVi: 'Giáo dục', emoji: '📚', iconBg: Colors.indigo.shade100),
  VocabTopic(id: 10, title: 'Shopping', titleVi: 'Mua sắm', emoji: '🛍️', iconBg: Colors.pink.shade100),
  VocabTopic(id: 11, title: 'Music', titleVi: 'Âm nhạc', emoji: '🎵', iconBg: Colors.purple.shade100),
  VocabTopic(id: 12, title: 'Movies & TV', titleVi: 'Phim & Truyền hình', emoji: '🎬', iconBg: Colors.blueGrey.shade100),
  VocabTopic(id: 13, title: 'Fashion & Style', titleVi: 'Thời trang', emoji: '👗', iconBg: Colors.pink.shade100),
  VocabTopic(id: 14, title: 'Home & Interior', titleVi: 'Nhà cửa & Nội thất', emoji: '🛋️', iconBg: Colors.amber.shade100),
  VocabTopic(id: 15, title: 'Finance & Money', titleVi: 'Tài chính', emoji: '💰', iconBg: Colors.lime.shade100),
  VocabTopic(id: 16, title: 'Art & Design', titleVi: 'Nghệ thuật & Thiết kế', emoji: '🎨', iconBg: Colors.purple.shade100),
  VocabTopic(id: 17, title: 'Science', titleVi: 'Khoa học', emoji: '🔬', iconBg: Colors.cyan.shade100),
  VocabTopic(id: 18, title: 'Social Media', titleVi: 'Mạng xã hội', emoji: '📱', iconBg: Colors.blue.shade100),
  VocabTopic(id: 19, title: 'Cooking', titleVi: 'Nấu ăn', emoji: '👨‍🍳', iconBg: Colors.orange.shade100),
  VocabTopic(id: 20, title: 'Relationships', titleVi: 'Các mối quan hệ', emoji: '❤️', iconBg: Colors.pink.shade100),
  VocabTopic(id: 21, title: 'Psychology', titleVi: 'Tâm lý học', emoji: '🧠', iconBg: Colors.deepPurple.shade100),
  VocabTopic(id: 22, title: 'Environment', titleVi: 'Môi trường', emoji: '🌍', iconBg: Colors.lightGreen.shade100),
  VocabTopic(id: 23, title: 'Career & Work', titleVi: 'Nghề nghiệp', emoji: '🧑‍💻', iconBg: Colors.teal.shade100),
  VocabTopic(id: 24, title: 'Coffee Culture', titleVi: 'Văn hóa cà phê', emoji: '☕', iconBg: Colors.amber.shade100),
  VocabTopic(id: 25, title: 'Gaming', titleVi: 'Trò chơi điện tử', emoji: '🎮', iconBg: Colors.indigo.shade100),
  VocabTopic(id: 26, title: 'Fitness & Gym', titleVi: 'Tập gym', emoji: '💪', iconBg: Colors.red.shade100),
  VocabTopic(id: 27, title: 'Pets & Animals', titleVi: 'Thú cưng & Động vật', emoji: '🐶', iconBg: Colors.yellow.shade100),
  VocabTopic(id: 28, title: 'Photography', titleVi: 'Nhiếp ảnh', emoji: '📷', iconBg: Colors.grey.shade100),
  VocabTopic(id: 29, title: 'Space & Universe', titleVi: 'Vũ trụ', emoji: '🚀', iconBg: Colors.blueGrey.shade100),
  VocabTopic(id: 30, title: 'History', titleVi: 'Lịch sử', emoji: '🏛️', iconBg: Colors.brown.shade100),
];

const vocabLevels = [
  ('Beginner', 'Cơ bản', '🌱'),
  ('Intermediate', 'Trung cấp', '📈'),
  ('Advanced', 'Nâng cao', '🎯'),
  ('Expert', 'Chuyên gia', '🏆'),
];
