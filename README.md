# Expense Tracker App 🚀

A modern, beautifully designed Flutter application for tracking expenses and managing personal finances.

## ✨ Features

### Authentication
- **Landing Screen**: Animated welcome screen with smooth transitions
- **Login/Register**: Beautiful forms with validation and social login options
- **Password Management**: Secure password input with visibility toggle

### Dashboard
- **Total Balance Card**: Gradient card with balance overview
- **Income & Expense Tracking**: Visual cards showing financial summary
- **Recent Transactions**: List of latest transactions with icons
- **Quick Actions**: Add money and send functionality

### Transaction History
- **Search Functionality**: Find transactions quickly
- **Filter Options**: Filter by category (All, Income, Expense, etc.)
- **Date Grouping**: Transactions organized by date (Today, Yesterday, Earlier)
- **Visual Categories**: Color-coded category icons

### Add Transaction
- **Expense/Income Toggle**: Switch between expense and income
- **Amount Input**: Large, clear amount display
- **Category Selection**: Grid of 8 categories with icons
- **Date Picker**: Select transaction date
- **Notes**: Optional notes field

### Analytics
- **Monthly Overview**: Budget usage progress bar
- **Spending Distribution**: Category breakdown with percentages
- **Top Categories**: Visual list of spending categories
- **Weekly Trend**: 7-day spending visualization

## 🎨 UI/UX Enhancements

### Design System
- **Modern Color Palette**: Purple primary with vibrant accent colors
- **Gradient Effects**: Beautiful gradients on cards and buttons
- **Shadows & Depth**: Subtle shadows for depth perception
- **Rounded Corners**: Consistent 12-16px border radius
- **Material 3**: Latest Material Design components

### Custom Widgets
- `CustomButton`: Gradient buttons with loading states and icons
- `CustomTextField`: Enhanced text fields with validation and icons
- `StatCard`: Gradient stat cards for income/expense
- `TransactionCard`: Beautiful transaction list items
- `GradientIcon`: Icons with gradient fills

### Animations
- **Landing Page**: Fade, slide, and scale animations
- **Page Transitions**: Smooth navigation transitions
- **Button Feedback**: Press states and loading indicators
- **Hero Animations**: Coordinated element transitions

## 📁 Project Structure

```
lib/
├── core/
│   └── theme/
│       └── app_theme.dart      # Theme configuration & colors
├── navigation/
│   └── bottom_nav.dart         # Bottom navigation bar
├── screens/
│   ├── analytics/
│   │   └── analytics_screen.dart
│   ├── auth/
│   │   ├── landing_screen.dart
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── dashboard/
│   │   └── dashboard_screen.dart
│   └── expense/
│       ├── add_expense_screen.dart
│       └── expense_history_screen.dart
└── widgets/
    ├── custom_button.dart
    ├── custom_textfield.dart
    ├── gradient_icon.dart
    ├── stat_card.dart
    └── transaction_card.dart
```

## 🛠️ Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Xcode (for iOS development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd expense_tracker
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## 🎯 Key Technologies

- **Flutter**: Cross-platform mobile development
- **Material Design 3**: Modern UI components
- **Custom Theming**: Comprehensive design system
- **State Management**: StatefulWidget for local state
- **Form Validation**: Built-in form validation

## 📱 Screenshots

The app features:
- Clean, modern interface
- Intuitive navigation
- Vibrant color scheme
- Smooth animations
- Responsive design

## 🔮 Future Enhancements

- [ ] Charts and graphs (fl_chart integration)
- [ ] Database integration(SQLite/Hive)
- [ ] Export to CSV/PDF
- [ ] Budget planning
- [ ] Recurring transactions
- [ ] Multi-currency support
- [ ] Dark mode
- [ ] Biometric authentication

## 📄 License

This project is open source and available under the MIT License.

## 👨‍💻 Development

To contribute to this project:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

**Made with ❤️ using Flutter**
