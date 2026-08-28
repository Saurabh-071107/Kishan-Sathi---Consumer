# Kishan-Sathi---Consumer

🌾 **Kisan Sathi Consumer App** is a modern Flutter quick-commerce mobile application that connects consumers directly with local farmers for fresh, organic agricultural produce and dairy delivery in 5 minutes.

---

## 🌟 Key Features

- ⚡ **5-Minute Express Farm Delivery**: Location auto-detection with real-time GPS & Pincode hub matching.
- 🛒 **Dynamic Cart & Checkout Workflow**:
  - Live quantity adjustment with custom pack sizes.
  - Transparent bill breakdown (Item subtotal, express delivery, farmer support fee).
  - Empty cart discovery with 1-tap **"Recommended for You"** produce grid.
  - Integrated checkout button with safe bottom navigation bar clearance.
- 📍 **Address & Slot Selection**: Multi-address management with home/work tagging and delivery time slot picker.
- 💳 **Seamless Payments & Tracking**: UPI, Card, and Net Banking options with live stepper delivery tracking and delivery partner contact.
- 👨‍🌾 **Direct Farmer Profiles**: Discover verified local growers, soil quality, crop origins, and customer ratings.
- 👤 **Interactive Profile & Wallet**: Theme-matched profile management, Kisan Green Wallet, language preferences, and notification controls.
- 🔐 **Persistent Login Sessions**: Automatic session preservation using `shared_preferences` across app restarts.
- 🌐 **Unified Navigation**: Floating modern bottom navigation bar (`Home`, `Categories`, `Cart`, `My Profile`) with synced dynamic cart badges.

---

## 📱 Tech Stack & Dependencies

- **Framework**: [Flutter](https://flutter.dev) (Dart SDK `^3.11.0`)
- **Typography**: [Google Fonts](https://pub.dev/packages/google_fonts) (Poppins)
- **State Management**: Reactive Singleton `ChangeNotifier` (`CartManager`, `AuthManager`)
- **Animations**: [Lottie](https://pub.dev/packages/lottie)
- **Geolocation**: [Geolocator](https://pub.dev/packages/geolocator)
- **Local Persistence**: [SharedPreferences](https://pub.dev/packages/shared_preferences)

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK installed and configured (`flutter doctor`)
- Android Studio / VS Code with Flutter extension
- Connected Android/iOS device or emulator

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/Saurabh-071107/Kishan-Sathi---Consumer.git

# 2. Navigate to project folder
cd Kishan-Sathi---Consumer

# 3. Fetch dependencies
flutter pub get

# 4. Run automated tests
flutter test

# 5. Launch the application
flutter run
```
