# Expense Tracker App

A comprehensive Flutter expense tracking application built with MobX state management, featuring category-wise spending analysis, visual analytics, and budget management.

## Features

### Core Functionality
- **Add, Edit, and Delete Expenses** with categories (Food, Transport, Entertainment, Shopping, Bills, etc.)
- **Monthly Expense Summary** with category-wise breakdown
- **Filter Expenses** by date range and category
- **Visual Analytics** with charts and graphs showing spending patterns
- **Budget Management** with monthly budget limits and alerts
- **User Authentication** with email/password login and registration

### Technical Features
- **MobX State Management** for reactive data handling
- **Data Persistence** using SharedPreferences for local storage
- **Material Design 3** theming with consistent UI/UX
- **Comprehensive Testing** with widget tests and unit tests
- **Reusable Components** for maintainable code architecture

## Screenshots

The app includes the following main screens:
- **Splash Screen** - App loading and authentication check
- **Login/Signup** - User authentication with form validation
- **Home Screen** - Main navigation with bottom tabs
- **Expenses Screen** - List of expenses with filtering and swipe actions
- **Add/Edit Expense** - Form for creating and updating expenses
- **Analytics Screen** - Charts and visual representation of spending data
- **Categories Screen** - Manage expense categories (default and custom)
- **Profile Screen** - User information and app settings

## Architecture

### Project Structure
```
lib/
├── models/           # Data models (Expense, Category, User, Budget)
├── stores/           # MobX stores for state management
├── widgets/          # Reusable UI components
├── screens/          # App screens organized by feature
├── services/         # Business logic and data services
├── theme/           # App theming and styling
└── utils/           # Utility functions and helpers
```

### State Management
- **ExpenseStore** - Manages expense data, filtering, and analytics
- **CategoryStore** - Handles expense categories and custom categories
- **AuthStore** - User authentication and session management
- **BudgetStore** - Budget tracking and alert management

### Key Components
- **CustomTextField** - Reusable text input with validation
- **ExpenseCard** - Expense display with swipe-to-delete functionality
- **CategoryChip** - Category selection and display component
- **DateRangePicker** - Date selection for filtering expenses

## Getting Started

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd expense_tracker_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate MobX code**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Dependencies

#### Main Dependencies
- `flutter` - Flutter SDK
- `mobx` - State management
- `flutter_mobx` - MobX Flutter integration
- `provider` - Dependency injection
- `shared_preferences` - Local data persistence
- `fl_chart` - Charts and graphs
- `intl` - Internationalization and formatting
- `flutter_slidable` - Swipe actions
- `email_validator` - Email validation

#### Dev Dependencies
- `flutter_test` - Testing framework
- `build_runner` - Code generation
- `mobx_codegen` - MobX code generation
- `flutter_lints` - Linting rules

## Testing

The project includes comprehensive testing:

### Widget Tests
- `CustomTextField` - Form input validation and styling
- `ExpenseCard` - Expense display and interaction
- `CategoryChip` - Category selection and display

### Unit Tests
- `ExpenseStore` - Expense management logic
- `AuthStore` - Authentication state management
- `CategoryStore` - Category management logic

### Running Tests
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widgets/custom_text_field_test.dart

# Run tests with coverage
flutter test --coverage
```

## Usage

### Adding Expenses
1. Navigate to the Expenses tab
2. Tap the floating action button (+)
3. Fill in expense details (title, amount, category, date)
4. Save the expense

### Viewing Analytics
1. Go to the Analytics tab
2. View spending summaries and charts
3. Use the time range selector to filter data
4. Analyze category-wise spending patterns

### Managing Categories
1. Navigate to the Categories tab
2. View default categories and their statistics
3. Add custom categories with custom colors and icons
4. Edit or delete custom categories

### Setting Budgets
1. Go to Categories tab
2. Select a category to set budget limits
3. Receive alerts when approaching or exceeding budgets

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Code Style

The project follows Flutter/Dart best practices:
- **Dart Style Guide** - Consistent code formatting
- **Material Design Guidelines** - UI/UX consistency
- **Clean Architecture** - Separation of concerns
- **SOLID Principles** - Maintainable and extensible code

## Future Enhancements

- [ ] Cloud synchronization
- [ ] Multiple currency support
- [ ] Export functionality (PDF, CSV)
- [ ] Receipt photo capture
- [ ] Recurring expenses
- [ ] Investment tracking
- [ ] Dark mode optimization
- [ ] Offline-first architecture

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Flutter team for the amazing framework
- MobX for reactive state management
- Material Design for UI guidelines
- Flutter community for packages and support

