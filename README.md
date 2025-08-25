# Shop Admin Portal (Flutter)

A beginner-friendly Flutter frontend for managing a shop backend via REST APIs. It provides an admin interface to view, filter, edit, and delete entities like Sales, Orders, Expenses, and Users. The UI is responsive and themed consistently with a modern, green look.

---

## Table of Contents
- What you’ll build
- Tech stack
- Project structure
- Clean architecture overview
- State management
- API integration
- Getting started
- Running the app
- Configuration
- Troubleshooting
- Roadmap
- License

---

## What you’ll build
- A Flutter web app (also works on desktop/mobile) that connects to your shop backend
- Admin features for:
  - Sales: list and edit entries based on your Sale DTO
  - Orders: view orders with nested sales items
  - Expenses: list/filter by date range and edit entries
  - Users: list and edit users (admin-only actions)
- Authentication using JWT (login) with secure token storage
- INR currency display and simple productId → name mapping (e.g., 1 = Sugarcane Juice, 2 = Buttermilk)

---

## Tech stack
- Flutter 3+
- Provider for lightweight state management
- http package for REST calls
- flutter_secure_storage for token persistence

---


## Project structure
```
lib/
  main.dart                  # App root, Provider wiring
  models/                    # DTO-aligned data models
    auth_response.dart
    expense.dart
    order.dart
    sale.dart
    user.dart
  services/                  # HTTP services per feature
    auth_service.dart
    expense_service.dart
    order_service.dart
    sale_service.dart
    user_service.dart
  screens/                   # Presentation layer
    dashboard_screen.dart
    expenses_screen.dart
    login_screen.dart
    orders_screen.dart
    sales_screen.dart
    users_screen.dart
  widgets/
    loading_indicator.dart
```

---

## Clean architecture overview
This project follows a practical, beginner-friendly “clean-ish” separation:
- Presentation (screens/widgets): UI only. Calls services for data.
- Domain (models): Plain data classes aligned to backend DTOs.
- Data (services): Networking and auth. Converts JSON → models and back.

Why this helps:
- Keeps widgets readable and testable
- Updates to an API affect the model/service layers, not the UI
- Easy to add new features without breaking existing ones

---

## State management
- Provider + ChangeNotifier
  - `AuthService` exposes `isLoggedIn`, `username`, `role`
  - Feature services are `ProxyProvider`s receiving `AuthService` for tokens
  - Widgets obtain data via `Provider.of<T>(context)` or `Consumer<T>`

Benefits:
- No global singletons
- Automatic rebuilds on auth changes
- Simple and easy to learn

---

## API integration
- All HTTP calls live in `lib/services/*.dart`
- Tokens are added as `Authorization: Bearer <token>`
- Decoders handle both direct lists/objects and wrapped responses `{ status, message, data }`
- Error handling:
  - Services log failures and throw meaningful exceptions
  - UI shows friendly SnackBars and retry buttons

DTO alignment examples:
- Sale item: `productId, flavourId, addOnId, quantity, amount, salePrice, parcel, orderId, createdAt`
- Order: `id, paymentMethodId, totalAmount, sales: [Sale items]`
- Expense: `id, item, quantity, amount, unitId, unitName, categoryId, categoryName, paymentMethodId, paymentMethodName, remarks, createdAt`

---

## Getting started
Prerequisites:
- Flutter 3.x+
- A running backend at `http://localhost:8080`

Install dependencies:
```
flutter pub get
```

(Optional) Format and analyze:
```
flutter format .
flutter analyze
```

---

## Running the app
Run for web (example dev port):
```
flutter run -d chrome --web-port=8081
```

Run for desktop/mobile (set up platform tooling first):
```
flutter run -d windows
flutter run -d macos
flutter run -d linux
flutter run -d android
```

---

## Configuration
- Base URLs are defined per service file (e.g., `SaleService`, `OrderService`, `ExpenseService`, `UserService`)
- `AuthService` uses `/api/auth/login` and persists tokens via `flutter_secure_storage`
- Expenses can be fetched with explicit date range params `start` and `end` (ISO 8601). A sensible default (current month) is used when none provided.

### Product mapping
For a nicer UI without fetching product names:
- `productId == 1` → `Sugarcane Juice`
- `productId == 2` → `Buttermilk`
You can extend this easily in the UI helper methods.

---

## Troubleshooting
- RenderFlex overflow in small viewports
  - The app uses scroll-safe layouts (`SingleChildScrollView` / constrained grids). If you add new content, keep it scrollable.
- 500s from Expenses endpoint
  - Ensure `start`/`end` query params are present
  - Service includes Accept header and retries alternative common paths
- JSON decode errors for Sales
  - Sales service includes robust parsing that can tolerate BOM/stray characters and wrappers

---

## Roadmap
- Date range pickers for Sales/Orders/Expenses
- Filter/search by product, payment method, parcel, etc.
- Export (CSV/PDF)
- Role management UI
- E2E and golden tests

---

## License
MIT
