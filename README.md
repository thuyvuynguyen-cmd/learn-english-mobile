# learn_english_mobile

Ứng dụng học tiếng Anh trên di động (Flutter)
## 1. Công nghệ sử dụng

| Thành phần | Công nghệ | Vai trò |
|---|---|---|
| UI framework | **Flutter** (Dart) | Xây giao diện đa nền tảng (Android/iOS) |
| State management | **flutter_riverpod** | Quản lý trạng thái ứng dụng (đăng nhập, dữ liệu từng màn hình) theo mô hình Provider/Controller |
| Backend | **Supabase** | Database (PostgreSQL), Authentication, Edge Functions (serverless) |
| Gọi AI sinh nội dung | **Google Gemini API** (qua Edge Function) | Sinh từ vựng, bài tập ngữ pháp, chấm bài luận |
| Phát âm | **Google Text-to-Speech API** (qua Edge Function) + **audioplayers** | Phát âm từ vựng/câu ví dụ |
| Biến môi trường | **flutter_dotenv** | Đọc file `.env` chứa URL/API key Supabase |

Ứng dụng **không tự viết backend** — toàn bộ logic AI, database, xác thực đều nằm ở Supabase project có sẵn (dùng chung với bản web). App Flutter chỉ đóng vai trò client gọi API.

## 2. Kiến trúc tổng quan

```
Flutter App  ──HTTPS──▶  Supabase
  (client)                ├─ Auth (đăng nhập/đăng ký email-password)
                           ├─ PostgreSQL (bảng users, account_types, word_progress...)
                           └─ Edge Functions (Deno, serverless)
                                ├─ generate-vocab          → gọi Gemini sinh từ vựng
                                ├─ generate-grammar-exercise → gọi Gemini sinh bài tập
                                ├─ analyze-writing         → gọi Gemini chấm bài luận
                                ├─ text-to-speech          → gọi Google TTS
                                └─ create-word-progress    → lưu từ vào deck học
```

Mỗi request tới Edge Function đều đính kèm JWT token của người dùng (do Supabase Auth cấp) để xác thực và kiểm tra hạn mức sử dụng (quota).

## 3. Cấu trúc thư mục `lib/`

```
lib/
  main.dart                 # Điểm khởi động: load .env, khởi tạo Supabase, hiển thị màn hình theo trạng thái đăng nhập
  core/
    supabase_client.dart    # Helper lấy Supabase client dùng chung + đọc message lỗi từ Edge Function
  data/                     # Dữ liệu tĩnh (hard-code), port từ bản web
    vocabulary_topics.dart  # 30 chủ đề từ vựng
    grammar_topics.dart     # 11 chủ điểm ngữ pháp + 3 dạng bài tập
    writing_prompts.dart    # 20 đề bài luyện viết
  models/                   # Các class dữ liệu (parse JSON từ Supabase/Edge Function)
  providers/                # StateNotifier quản lý logic + trạng thái từng tính năng
    auth_provider.dart       # Phiên đăng nhập, thông tin tài khoản, hạn mức sử dụng
    vocab_provider.dart       # Sinh từ vựng, lưu từ
    grammar_provider.dart     # Sinh & chấm bài tập ngữ pháp
    writing_provider.dart     # Gửi bài luận, nhận kết quả chấm điểm
    tts_provider.dart         # Phát âm (text-to-speech)
  screens/                  # Giao diện từng màn hình, chia theo tính năng
    login_screen.dart
    home_screen.dart
    vocab/ grammar/ writing/
  widgets/                  # Widget dùng lại nhiều nơi (thẻ từ vựng, nút, banner lỗi...)
```

Kiến trúc theo mô hình **Provider (State) → Screen (UI)**: mỗi tính năng có 1 provider giữ trạng thái + gọi API, các screen chỉ `watch` provider để vẽ giao diện và gọi hàm của provider khi người dùng thao tác. Cách tổ chức này tương đương với các custom hook (`useAuth`, `useVocab`...) trong bản web React.

## 4. Cách hoạt động của từng chức năng

### 4.1 Đăng nhập (`auth_provider.dart`, `login_screen.dart`)
1. Người dùng nhập email/mật khẩu, chọn chế độ Đăng nhập hoặc Đăng ký.
2. Gọi `supabase.auth.signInWithPassword()` hoặc `signUp()`.
3. `AuthController` lắng nghe stream `onAuthStateChange` — khi có phiên đăng nhập, tự động fetch thêm thông tin ở bảng `users` (điểm streak, số lượt đã dùng) và `account_types` (hạn mức tối đa).
4. `AuthGate` trong `main.dart` theo dõi trạng thái này để quyết định hiển thị `LoginScreen` hay `HomeScreen`.

### 4.2 Từ vựng (`vocab_provider.dart`, `screens/vocab/`)
1. Người dùng chọn cấp độ (Beginner → Expert) và 1 trong 30 chủ đề (hoặc tự nhập chủ đề riêng).
2. App lấy danh sách từ đã lưu trước đó (bảng `word_progress`) để gửi kèm request, tránh AI sinh trùng từ.
3. Gọi Edge Function `generate-vocab` → Gemini sinh ra 5 từ mới (kèm phiên âm, nghĩa, ví dụ).
4. Người dùng có thể bấm nghe phát âm (gọi `text-to-speech`) hoặc bấm **Lưu** để thêm từ vào deck học (gọi `create-word-progress`, ghi vào bảng `word_progress`).

### 4.3 Ngữ pháp (`grammar_provider.dart`, `screens/grammar/`)
1. Người dùng chọn dạng bài (Điền chỗ trống / Sửa lỗi câu / Biến đổi câu) và chủ điểm ngữ pháp.
2. Gọi Edge Function `generate-grammar-exercise` để lấy 1 phiên gồm 5 câu hỏi (lấy theo batch để giảm số lần gọi API).
3. Mỗi câu hỏi được chấm ngay trên client:
   - Điền chỗ trống: so khớp đáp án đã chọn.
   - Sửa lỗi câu / Biến đổi câu: chuẩn hoá chuỗi nhập vào (bỏ hoa/thường, dấu câu thừa, khoảng trắng) rồi so sánh với đáp án đúng.
4. Sau 5 câu, hiển thị màn hình tổng kết điểm số.

### 4.4 Luyện viết (`writing_provider.dart`, `screens/writing/`)
1. App chọn ngẫu nhiên 1 trong 20 đề bài có sẵn, hoặc người dùng tự nhập chủ đề muốn viết.
2. Người dùng viết đoạn văn (tối thiểu 20 ký tự) rồi bấm **Phân tích bài viết**.
3. Gọi Edge Function `analyze-writing` → Gemini phân tích và trả về: điểm số (1–10), danh sách lỗi ngữ pháp (kèm câu sửa + giải thích), bản viết lại hay hơn, và nhận xét tổng quan.
4. Kết quả hiển thị trực quan bằng thẻ điểm, danh sách lỗi, và bản gợi ý cải thiện.

## 5. Cách chạy project

1. Tạo file `.env` ở thư mục gốc (theo mẫu `.env.example`) với `SUPABASE_URL` và `SUPABASE_ANON_KEY`.
2. Cài dependency: `flutter pub get`
3. Chạy ứng dụng: `flutter run` (chọn thiết bị/simulator ở bước chọn device).
