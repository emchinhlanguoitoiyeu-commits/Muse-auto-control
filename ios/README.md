# MUSE AI CONTROL — iOS

Bản iOS riêng (SwiftUI, iOS 16+), tương đương bản Android: dashboard CEO,
danh sách 8 agent, tasks (tạo + đổi trạng thái), nhật ký sự kiện, cài đặt kết nối.

- API URL cấu hình trong tab **Kết nối** (lưu bằng UserDefaults).
- API key nhập tay, chỉ giữ trong bộ nhớ — không hardcode, không lưu xuống máy.
- Chưa kết nối backend thì app chạy chế độ demo với 8 agent mẫu.

## Build bằng Xcode (cần macOS)

1. Mở `ios/MuseControl.xcodeproj` bằng Xcode 15+.
2. Chọn target **MuseControl** → Signing & Capabilities → chọn Team của bạn
   (Apple ID miễn phí cũng cài được lên iPhone của mình, chứng chỉ hết hạn sau 7 ngày;
   Apple Developer Program $99/năm thì 1 năm + TestFlight).
3. Cắm iPhone, chọn thiết bị, nhấn **Run** (⌘R) để cài trực tiếp.
   Lần đầu vào iPhone: Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị → Tin cậy chứng chỉ.
4. Chạy test: ⌘U.

## TestFlight

1. Cần Apple Developer Program.
2. Xcode → Product → Archive → Distribute App → App Store Connect → Upload.
3. App Store Connect → TestFlight → thêm người test → gửi link mời.
   Không cần đưa lên App Store công khai.

## IPA cài trực tiếp

- Archive → Distribute App → **Ad Hoc** (cần đăng ký UDID thiết bị) hoặc
  **Development** để xuất `.ipa`, cài qua Xcode Devices / Apple Configurator.
- **Giới hạn:** build IPA bắt buộc macOS + Xcode + chứng chỉ ký của Apple.
  Máy Linux/Windows không build/ký IPA được; mã nguồn ở đây đã sẵn sàng mở bằng Xcode.

## Kết nối backend

- Simulator: `http://localhost:8000`
- iPhone thật cùng Wi-Fi: `http://IP-máy-chạy-backend:8000` (đã bật quyền mạng nội bộ)
- Production: chỉ dùng HTTPS.
