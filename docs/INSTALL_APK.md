# Cài APK trực tiếp (không CH Play/Google Play)

1. Mở GitHub Actions của repo, chọn workflow **Android CI** chạy thành công.
2. Tải artifact `muse-ai-control-debug-apk`, giải nén để lấy `app-debug.apk`.
3. Chuyển APK vào điện thoại Android, mở file và cho phép cài ứng dụng từ nguồn này khi Android hỏi.
4. Mở **MUSE AI CONTROL**, nhập API URL (emulator `http://10.0.2.2:8000`; điện thoại thật dùng IP LAN của máy chạy backend hoặc HTTPS production) và API key nếu backend đã bật.
5. Bấm Connect. App là bảng điều khiển; chưa tự kết nối/tự động hoá tài khoản Muse khi chưa có tích hợp chính thức được phép.

APK debug cài trực tiếp được nhưng không dùng phát hành CH Play. Bản release ký riêng sẽ bổ sung khi chốt keystore; không đưa keystore/mật khẩu vào Git.
