# Task Manager App

A production-grade Flutter application built with Clean Architecture, implementing a complete task management system with authentication, CRUD operations, pagination, and offline support.

## 🏗️ Architecture

This project follows **Clean Architecture** principles, organized into three main layers:

### 1. **Domain Layer** (`lib/domain/`)
- **Entities**: Core business objects (`User`, `Todo`, `PaginatedResult`)
- **Repositories**: Abstract interfaces defining data contracts
- **Use Cases**: Business logic operations (Login, Logout, CRUD operations)

### 2. **Data Layer** (`lib/data/`)
- **Models/DTOs**: Data Transfer Objects for API communication
- **Data Sources**: 
  - Remote: API communication via Dio
  - Local: SQLite database (Drift) for caching
  - Secure Storage: Flutter Secure Storage for auth tokens
- **Repository Implementations**: Concrete implementations of domain repositories

### 3. **Presentation Layer** (`lib/presentation/`)
- **Bloc/Cubit**: State management using Bloc pattern
- **Screens**: UI screens (Login, Todos List, Todo Form)
- **Widgets**: Reusable UI components
- **Routes**: GoRouter configuration with auth guards

### 4. **Core Layer** (`lib/core/`)
- **Errors**: Failure and Exception classes
- **Network**: Dio client with error handling
- **Theme**: App-wide theming (Light/Dark mode support)
- **Validators**: Input validation logic
- **Constants**: API endpoints, app constants
- **DI**: Dependency injection setup (get_it)

## 🚀 Features

- ✅ **User Authentication**
  - Login with username/password via DummyJSON Auth API
  - Secure token storage using Flutter Secure Storage
  - Session persistence across app restarts
  - Route protection (unauthorized users redirected to login)

- ✅ **Task Management (CRUD)**
  - View paginated list of tasks
  - Add new tasks
  - Edit existing tasks
  - Delete tasks
  - Toggle task completion status

- ✅ **Pagination**
  - Infinite scroll with "Load More" functionality
  - Prevents duplicate loads
  - Preserves scroll state
  - Pull-to-refresh support

- ✅ **Offline Support**
  - SQLite caching with Drift
  - Load cached tasks immediately on app start
  - Sync with remote API when online
  - Optimistic updates for better UX

- ✅ **State Management**
  - Bloc/Cubit for predictable state updates
  - Clear separation of concerns
  - Proper loading/success/error states

- ✅ **Theming**
  - Light/Dark theme support
  - Centralized theme management
  - Consistent typography and colors

## 📦 Dependencies

### Core Dependencies
- `flutter_bloc` & `bloc`: State management
- `go_router`: Declarative routing with guards
- `dio`: HTTP client with interceptors
- `drift`: Type-safe SQLite database
- `flutter_secure_storage`: Secure storage for sensitive data
- `get_it`: Dependency injection
- `equatable`: Value equality for entities
- `dartz`: Functional programming (Either type)

### Dev Dependencies
- `bloc_test`: Testing Bloc/Cubit
- `mocktail`: Mocking for tests
- `http_mock_adapter`: Mocking HTTP requests
- `flutter_lints`: Linting rules

## 🛠️ Setup & Installation

### Prerequisites
- Flutter SDK (3.6.1 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd tabassum_task
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (for Drift, JSON serialization)**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 🧪 Testing

### Run all tests
```bash
flutter test
```

### Run specific test file
```bash
flutter test test/presentation/bloc/auth/auth_cubit_test.dart
```

### Test Coverage
The project includes unit tests for:
- ✅ Validators (input validation)
- ✅ Use Cases (business logic)
- ✅ Repository implementations
- ✅ Bloc/Cubit state management
- ✅ Error handling

## 📱 User Flows

### 1. App Launch
- Checks for existing session in secure storage
- If authenticated → Navigate to Tasks List
- If not authenticated → Navigate to Login

### 2. Login Flow
- User enters username and password
- Input validation (username min 3 chars, password min 6 chars)
- Shows loading state during API call
- On success: Store token securely, navigate to Tasks
- On error: Display error message

### 3. Tasks List Flow
- Load cached tasks immediately (if available)
- Fetch from API with pagination (limit: 10, skip: 0)
- Display tasks in scrollable list
- Pull-to-refresh to reload
- Infinite scroll: Load more when near bottom
- Add/Edit/Delete operations update UI optimistically

### 4. Logout Flow
- Clear secure storage (token, user ID)
- Navigate to Login screen

## 🏛️ Architectural Decisions

### Why Clean Architecture?
- **Separation of Concerns**: Each layer has a single responsibility
- **Testability**: Easy to mock dependencies and test business logic
- **Maintainability**: Changes in one layer don't affect others
- **Scalability**: Easy to add new features without breaking existing code

### Why Bloc/Cubit?
- **Predictable State**: State changes are explicit and traceable
- **Testability**: Easy to test state transitions
- **Separation**: Business logic separated from UI
- **Reactive**: UI automatically updates on state changes

### Why GoRouter?
- **Type-safe**: Compile-time route checking
- **Declarative**: Routes defined in one place
- **Guards**: Built-in redirect/guard support for auth
- **Deep Linking**: Native support for deep links

### Why Drift (SQLite)?
- **Type-safe**: Compile-time query checking
- **Performance**: Fast local database operations
- **Offline-first**: Tasks available without network
- **Migration Support**: Easy schema migrations

### Why Dio?
- **Interceptors**: Easy to add logging, auth headers
- **Error Handling**: Comprehensive error types
- **Cancelable**: Request cancellation support
- **Type-safe**: Works well with Retrofit (if needed)

## 🔒 Security

- **Secure Storage**: Auth tokens stored in Flutter Secure Storage (encrypted)
- **Input Validation**: Client-side validation before API calls
- **Error Handling**: Sensitive error messages not exposed to users

## 🎨 UI/UX Features

- **Modern Design**: Material Design 3 components
- **Dark Mode**: Automatic theme switching based on system preference
- **Loading States**: Clear loading indicators
- **Error Handling**: User-friendly error messages with retry options
- **Optimistic Updates**: Immediate UI feedback for better UX
- **Empty States**: Helpful messages when no data available

## 📂 Project Structure

```
lib/
├── core/
│   ├── constants/       # API endpoints, app constants
│   ├── di/              # Dependency injection
│   ├── errors/          # Failures and exceptions
│   ├── network/         # Dio client setup
│   ├── theme/           # App theming
│   └── validators/      # Input validation
├── data/
│   ├── datasources/     # Remote & local data sources
│   ├── database/        # Drift database setup
│   ├── models/          # DTOs
│   └── repositories/    # Repository implementations
├── domain/
│   ├── entities/        # Business entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/        # Business logic use cases
└── presentation/
    ├── bloc/            # State management
    ├── routes/          # GoRouter configuration
    ├── screens/         # UI screens
    └── widgets/         # Reusable widgets
```

## 🔄 Challenges & Tradeoffs

### Challenges Faced

1. **Pagination with Caching**
   - **Challenge**: Syncing paginated data with local cache
   - **Solution**: Load cached data first, then sync with API. Use skip/limit for pagination.

2. **Optimistic Updates**
   - **Challenge**: Handling failures after optimistic UI updates
   - **Solution**: Revert optimistic changes on API failure, show error message.

3. **Route Guards**
   - **Challenge**: Checking auth state before navigation
   - **Solution**: Use GoRouter redirect with Bloc state checking.

4. **Code Generation**
   - **Challenge**: Drift and JSON serialization require code generation
   - **Solution**: Document build_runner command, ensure generated files are gitignored.

### Tradeoffs

- **Drift vs SharedPreferences**: Chose Drift for type-safety and better query capabilities, though it requires code generation.
- **Bloc vs Provider**: Chose Bloc for better testability and state management patterns.
- **Dio vs http**: Chose Dio for interceptors and better error handling.

## 🚧 Future Enhancements

- [ ] Search/filter functionality
- [ ] Task categories/tags
- [ ] Due dates and reminders
- [ ] Task sharing
- [ ] Biometric authentication
- [ ] Push notifications
- [ ] Analytics integration
- [ ] Performance monitoring

## 📝 API Documentation

This app uses the DummyJSON API:
- **Auth API**: https://dummyjson.com/docs/auth
- **Todos API**: https://dummyjson.com/docs/todos

### Example Credentials
- Username: `kminchelle`
- Password: `0lelplR`

## 🤝 Contributing

This is a technical assessment project. For production use, consider:
- Adding more comprehensive error handling
- Implementing retry mechanisms
- Adding analytics
- Performance optimization
- Accessibility improvements

## 📄 License

This project is created for technical assessment purposes.

---

**Built with ❤️ using Flutter and Clean Architecture**
