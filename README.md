# 📅 Days Counter

A minimalist Flutter app for counting days to upcoming events or since past dates. Track birthdays, anniversaries, deadlines, and more with a beautiful, privacy-focused experience.

**Offline • Ad-free • Privacy-first**

## ✨ Features

### Core
- 📆 **Count days** to future events or since past dates
- 🎨 **Color-coded events** with customizable colors
- 📊 **Flexible display units** - toggle years, months, weeks, and days
- 🔄 **Sort events** by date, name, or creation time

### Customization
- 🌙 **Dark mode** support with system theme option
- 📅 **Multiple date formats** (DD/MM/YYYY, MM/DD/YYYY, etc.)
- 🎯 **Custom time units** per event
- 🇮🇳 **Dynamic app icons** for Republic Day & Independence Day

### Data Management
- 💾 **JSON backup/export** - save all events to a file
- 📥 **Restore from backup** - import events from JSON
- 📤 **Share functionality** - share event backups easily
- 🔒 **Local storage** - all data stays on your device (Hive)

### Premium
- ♾️ **Unlimited events** (free version has a limit)
- 🔓 **One-time purchase** - no subscriptions

## 🛠️ Tech Stack

- **Framework:** Flutter 3.x
- **State Management:** Provider
- **Local Database:** Hive
- **Date Handling:** intl
- **Architecture:** Feature-based structure

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `hive` / `hive_flutter` | Local NoSQL storage |
| `intl` | Date formatting & internationalization |
| `uuid` | Unique ID generation |
| `file_picker` | Backup/restore file selection |
| `path_provider` | File system paths |
| `share_plus` | Share functionality |
| `url_launcher` | Rate app & external links |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ^3.10.4
- Dart SDK ^3.10.4

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/days-counter.git
   cd days-counter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # MaterialApp configuration
├── core/
│   ├── theme/               # App theming (light/dark)
│   └── utils/               # Date calculations, helpers
├── data/
│   ├── models/              # EventModel (Hive)
│   └── services/            # Event, Settings, Purchase, Icon services
├── features/
│   ├── home/                # Home screen with event list
│   ├── event/               # Add/View event screens
│   ├── settings/            # Settings & preferences
│   └── upgrade/             # Premium upgrade dialog
└── widgets/
    ├── event_card.dart      # Event list item
    └── color_picker_dialog.dart
```

## 🎯 Usage

1. **Add an event** - Tap the + button, enter title, date, and optional color
2. **View details** - Tap any event to see full countdown breakdown
3. **Edit/Delete** - Long press or use the detail screen options
4. **Backup data** - Settings → Upload all events to a file
5. **Change theme** - Settings → Dark Theme / System Theme

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Hive for lightweight local storage
- Material Design 3 for the beautiful UI guidelines
