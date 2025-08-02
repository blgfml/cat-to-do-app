# 🐱 Purrfect Tasks - Cat-Themed To-Do List App

A delightful and user-friendly to-do list application built with Flutter, featuring a beautiful cat theme and following MVVM architecture. Perfect for cat lovers who want to stay organized in style!

## ✨ Features

### 📋 Task Management
- ✅ **Create, Edit, and Delete Tasks** - Full CRUD operations for task management
- 🏷️ **Task Categories** - Organize tasks with predefined categories (Personal, Work, Health, Shopping, Learning, Fun)
- ⚡ **Priority Levels** - Set High, Medium, or Low priority for your tasks
- 📅 **Due Dates & Times** - Schedule tasks with specific deadlines
- 🔔 **Reminders** - Set reminders to never miss important tasks
- 🏷️ **Tags** - Add custom tags to categorize and filter tasks
- 📊 **Task Status Tracking** - Pending, In Progress, and Completed states

### 🎨 User Experience
- 🐱 **Cat-Themed Design** - Beautiful, cozy color palette inspired by cats
- 📱 **Cross-Platform** - Works on Web, Android, and iOS
- 🔍 **Search & Filter** - Find tasks quickly with search and filter options
- 👆 **Swipe Actions** - Swipe right to complete, swipe left to delete
- 🎯 **Intuitive UI** - Clean, modern interface following Material Design principles
- 📊 **Task Statistics** - View your productivity stats at a glance

### 🏗️ Architecture
- 🏛️ **MVVM Pattern** - Model-View-ViewModel architecture for clean code separation
- 🔄 **State Management** - Using Provider for reactive state management
- 💾 **Local Storage** - Tasks persist locally using SharedPreferences
- 🧩 **Modular Design** - Well-organized code structure for maintainability

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (^3.8.1)
- Dart SDK
- IDE (VS Code, Android Studio, or IntelliJ)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd cat_todo_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   
   For Web:
   ```bash
   flutter run -d chrome
   ```
   
   For Android:
   ```bash
   flutter run -d android
   ```
   
   For iOS:
   ```bash
   flutter run -d ios
   ```

## 📱 Screenshots

*Screenshots will be added showing the beautiful cat-themed interface*

## 🎯 How to Use

### Adding a New Task
1. Tap the cute cat floating action button 🐱
2. Fill in the task details:
   - **Title** (required)
   - **Description** (optional)
   - **Category** (Personal, Work, Health, etc.)
   - **Priority** (High, Medium, Low)
   - **Due Date & Time** (optional)
   - **Reminder** (optional)
   - **Tags** (optional, comma-separated)
3. Tap "Add Task" to save

### Managing Tasks
- **Complete Task**: Tap the status circle or swipe right
- **Edit Task**: Tap on the task card
- **Delete Task**: Swipe left and confirm
- **Filter Tasks**: Use the filter chips (All, Pending, In Progress, Completed, Overdue, Due Today)
- **Search Tasks**: Use the search bar to find specific tasks

### Categories
The app comes with pre-defined categories:
- 🧑 **Personal** - Personal tasks and reminders
- 💼 **Work** - Work-related tasks
- ❤️ **Health** - Health and wellness tasks
- 🛒 **Shopping** - Shopping lists and errands
- 📚 **Learning** - Educational and learning tasks
- 🎉 **Fun** - Entertainment and leisure activities

## 🛠️ Dependencies

```yaml
dependencies:
  flutter: sdk: flutter
  provider: ^6.1.2          # State management
  shared_preferences: ^2.2.3 # Local storage
  intl: ^0.19.0             # Date formatting
  uuid: ^4.4.0              # Unique ID generation
  google_fonts: ^6.2.1     # Typography
  animations: ^2.0.11      # Smooth animations
  cupertino_icons: ^1.0.8  # iOS-style icons
```

## 🏗️ Project Structure

```
lib/
├── constants/           # App constants (colors, theme)
│   ├── app_colors.dart
│   └── app_theme.dart
├── models/             # Data models
│   ├── task.dart
│   └── category.dart
├── services/           # Data services
│   └── task_service.dart
├── viewmodels/        # Business logic (MVVM)
│   └── task_viewmodel.dart
├── views/             # UI screens and widgets
│   ├── home_screen.dart
│   ├── add_task_screen.dart
│   └── widgets/
│       ├── task_card.dart
│       ├── floating_cat_button.dart
│       └── app_drawer.dart
└── main.dart          # App entry point
```

## 🎨 Design System

### Color Palette
The app uses a carefully crafted cat-inspired color palette:

- **Primary Colors**: Cream (`#FAF7F0`), Light Gray (`#E8E8E8`), Soft Blue (`#B8D4E3`)
- **Accent Colors**: Cat Orange (`#FF8C42`), Bright Blue (`#4A90E2`)
- **Cat-Inspired**: Tabby Gray (`#8B8680`), Tuxedo Black (`#2C2C2C`)
- **Status Colors**: Completed Green (`#51CF66`), Warning Red (`#FF6B6B`)

### Typography
- **Font Family**: Poppins (via Google Fonts)
- **Weights**: Regular (400), Medium (500), Semi-Bold (600), Bold (700)

## 🚀 Features Roadmap

### Planned Features
- [ ] **Cloud Sync** - Sync tasks across devices
- [ ] **Collaboration** - Share tasks with team members
- [ ] **Subtasks** - Break down complex tasks
- [ ] **Time Tracking** - Track time spent on tasks
- [ ] **Dark Mode** - Cat-themed dark mode option
- [ ] **Custom Categories** - Create your own categories
- [ ] **Export/Import** - Backup and restore tasks
- [ ] **Productivity Analytics** - Detailed productivity insights
- [ ] **Widget Support** - Home screen widgets
- [ ] **Push Notifications** - Native push notifications

## 🧪 Testing

Run tests with:
```bash
flutter test
```

For user rule compliance:
```bash
fvm flutter test <test_file_path> --no-sound-null-safety
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🐾 About

Purrfect Tasks was created with love for cat enthusiasts who want to stay productive while enjoying a delightful, themed experience. The app combines beautiful design with powerful functionality, proving that productivity tools can be both useful and enjoyable.

Made with ❤️ for cat lovers everywhere! 🐱

---

*"The ideal app is like a cat: independent, reliable, and brings joy to your daily routine."* 🐾
