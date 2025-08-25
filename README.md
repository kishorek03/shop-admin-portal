## Shop Admin Portal (Frontend)

A modern Flutter web frontend for managing your shop’s backend via REST APIs. Admins can review, edit, and delete operational data such as Products, Sales, Orders, Expenses, and Users through a clean, responsive UI.

### Highlights
- Built with Flutter (web + desktop + mobile targets supported)
- Production-ready UI with consistent green theme and responsive layout
- Robust JWT authentication flow and secure token storage
- API-driven data models mapped to your backend DTOs
- Clean separation of concerns with service-layer isolation
- Admin-only edit/delete gating with role-aware UI

---

## Architecture

The app follows a pragmatic “Clean-ish” architecture that balances clarity and velocity:

- Presentation (Screens + Widgets)
  - `lib/screens/*` contains feature screens (Dashboard, Sales, Orders, Expenses, Users, Login)
  - Widgets are kept lean; business logic is pushed to services
  - All screens are responsive and scroll-safe (avoids overflow on small viewports)

- Domain (Models)
  - `lib/models/*` declares pure data models aligned to backend DTOs
  - Parsing is robust to common response wrappers (e.g., `{ status, message, data }`)

- Data (Services)
  - `lib/services/*` encapsulates all HTTP interactions
  - Uses `http` package with Bearer token headers
  - Defensive decoding and graceful error handling/logging
  - No UI-specific assumptions inside services

State management is provided by Provider:
- `AuthService` is a `ChangeNotifier` that exposes `isLoggedIn`, `username`, and `role`
- Feature services are provided via `ProxyProvider` to receive the current `AuthService`
- Widgets subscribe using `Consumer` or `Provider.of<T>(context)` when needed

This structure keeps rendering, business logic, and transport concerns clearly separated and easy to test.

---

## Features

### Authentication
- JWT login (`/api/auth/login`) with secure storage of tokens
- Role is derived from response/JWT claims and exposed to the UI
- Admin-only actions (edit/delete) are gated based on login/role

### Sales
- Displays sales using the exact Sale DTO from backend
- Fields supported: `productId, flavourId, addOnId, quantity, amount, salePrice, parcel, orderId, createdAt`
- Product name mapping example: `1 → Sugarcane Juice`, `2 → Buttermilk`
- Robust response parsing (handles direct lists or `{ data: [...] }`)

### Orders
- Displays Orders and nested sales items
- Order model: `id, paymentMethodId, totalAmount, sales`
- Item model mirrors Sale DTO for consistency
- Clean UI for item line rendering with INR currency

### Expenses
- DTO-aligned model: `id, item, quantity, amount, unitId, unitName, categoryId, categoryName, paymentMethodId, paymentMethodName, remarks, createdAt`
- Service always passes `start` and `end` query params; defaults to current month
- App can be configured to a fixed window (e.g., June 2025) when needed

### Users
- Users list with edit/delete for admins only

### UI/UX
- Green-based theme aligned with the login screen color palette
- Subtle shadows, rounded corners, consistent spacing
- Scroll-safe, overflow-proof layouts

---

## Project Structure

```
lib/
  main.dart                  # App root, Provider wiring
  models/                    # DTO-aligned data models
    sale.dart
    order.dart
    expense.dart
    user.dart
    auth_response.dart
  services/                  # HTTP services per feature
    auth_service.dart
    sale_service.dart
    order_service.dart
    expense_service.dart
    user_service.dart
  screens/                   # Presentation layer
    login_screen.dart
    dashboard_screen.dart
    sales_screen.dart
    orders_screen.dart
    expenses_screen.dart
    users_screen.dart
  widgets/
    loading_indicator.dart
```

---

## Setup & Run

Prerequisites:
- Flutter 3.x+
- A running backend on `http://localhost:8080`

Install dependencies:
```
flutter pub get
```

Run for web (example port used in development):
```
flutter run -d chrome --web-port=8081
```

Run for desktop/mobile as needed (set up platform tooling first):
```
flutter run -d windows
flutter run -d macos
flutter run -d linux
flutter run -d android
```

---

## Configuration

- API base URLs are defined in services (e.g., `SaleService`, `OrderService`, `ExpenseService`, `UserService`).
- `AuthService` expects `/api/auth/login` and stores tokens using `flutter_secure_storage`.
- If your backend wraps lists in `{ data: [...] }`, services already handle that transparently.

---

## Error Handling & Resilience

- Services log failures with context and rethrow typed exceptions for the UI to display
- Expense service includes fallbacks for common endpoint variations and always sends `start`/`end` query params
- Sales service has robust JSON parsing to cope with stray characters or BOM in responses

---

## Theming & Accessibility

- Consistent green palette, accessible contrast, and clear visual hierarchy
- Icons with label text; large hit targets for mobile
- Scroll views guard against overflow on small screens

---

## Roadmap Ideas

- Date range pickers for Orders/Sales/Expenses
- Search and filters (product, payment method, parcel, etc.)
- Export to CSV/PDF
- Role management UI
- E2E tests and golden tests for critical screens

---

## Contributing

PRs and issues are welcome. Please keep PRs focused and include screenshots for UI changes.

---

## License

This project is licensed under the MIT License.
