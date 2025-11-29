# Medicine Inventory Management System

A comprehensive medicine inventory management system with **dosage flexibility**, built with Laravel 12 (backend) and Flutter (frontend).

## 🎯 Key Feature: Dosage Flexibility

The system treats **Medicine Name** and **Dosage** as separate entities:
- One medicine (e.g., "Dolo") can have multiple dosage variants (650mg, 500mg)
- Each variant has its own SKU, price, and inventory batches
- Prevents data duplication and enables better inventory tracking

## 📊 Database Architecture

```
Medicine (Dolo)
├── Variant 1: 650mg Tablet - ₹5.00
│   ├── Batch A: 100 units, Exp: 2025-12-31
│   └── Batch B: 50 units, Exp: 2026-06-30
└── Variant 2: 500mg Tablet - ₹3.50
    └── Batch C: 200 units, Exp: 2025-10-15
```

**3-Tier Schema:**
1. `medicines` - Core medicine info (name, manufacturer, category)
2. `medicine_variants` - Dosage-specific details (strength, form, price)
3. `batches` - Inventory tracking (batch number, quantity, expiry)

## 🚀 Quick Start

### Backend (Laravel)

```bash
cd api

# Install dependencies (if needed)
composer install

# Run migrations
php artisan migrate

# Seed sample data (optional)
php artisan db:seed --class=MedicineSeeder

# Start server
php artisan serve
```

API will be available at `http://localhost:8000`

### Frontend (Flutter)

```bash
cd mobile

# Install dependencies
flutter pub get

# Update API URL in lib/services/api_service.dart (line 8)
# For Android emulator: http://10.0.2.2:8000/api
# For iOS simulator: http://localhost:8000/api
# For physical device: http://YOUR_IP:8000/api

# Run app
flutter run
```

## 📱 Features

### Backend (Laravel)
- ✅ RESTful API with full CRUD operations
- ✅ Transactional medicine + variant creation
- ✅ Auto-generated SKUs (e.g., "DOLO-650MG-TAB")
- ✅ Search and filter capabilities
- ✅ Expiry tracking and alerts
- ✅ Soft deletes for data retention

### Frontend (Flutter)
- ✅ Material 3 design (light + dark mode)
- ✅ Expandable medicine cards showing variants
- ✅ Dynamic form to add multiple dosages
- ✅ Real-time search and filtering
- ✅ Color-coded expiry status indicators
- ✅ Pull-to-refresh support

## 🔌 API Endpoints

```
GET    /api/medicines              - List all medicines
POST   /api/medicines              - Create medicine with variants
GET    /api/medicines/{id}         - Get single medicine
PUT    /api/medicines/{id}         - Update medicine
DELETE /api/medicines/{id}         - Delete medicine
GET    /api/medicines/categories   - Get all categories
GET    /api/medicines/manufacturers - Get all manufacturers

GET    /api/variants/{id}/batches  - Get batches for variant
POST   /api/variants/{id}/batches  - Add batch to variant
PUT    /api/batches/{id}           - Update batch
DELETE /api/batches/{id}           - Delete batch
GET    /api/batches/expiring       - Get expiring batches
```

## 📝 Sample API Request

### Create Medicine with Multiple Variants

```bash
curl -X POST http://localhost:8000/api/medicines \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Dolo",
    "generic_name": "Paracetamol",
    "manufacturer": "Micro Labs",
    "category": "Analgesic",
    "description": "Pain reliever and fever reducer",
    "variants": [
      {
        "strength_amount": 650,
        "strength_unit": "mg",
        "form": "Tablet",
        "price": 5.00,
        "packaging": "15 tablets per strip"
      },
      {
        "strength_amount": 500,
        "strength_unit": "mg",
        "form": "Tablet",
        "price": 3.50,
        "packaging": "10 tablets per strip"
      }
    ]
  }'
```

## 📂 Project Structure

### Laravel (api/)
```
api/
├── app/
│   ├── Http/
│   │   ├── Controllers/Api/
│   │   │   ├── MedicineController.php
│   │   │   └── BatchController.php
│   │   └── Resources/
│   │       ├── MedicineResource.php
│   │       ├── VariantResource.php
│   │       └── BatchResource.php
│   └── Models/
│       ├── Medicine.php
│       ├── MedicineVariant.php
│       └── Batch.php
├── database/
│   ├── migrations/
│   │   ├── 2024_01_01_000001_create_medicines_table.php
│   │   ├── 2024_01_01_000002_create_medicine_variants_table.php
│   │   └── 2024_01_01_000003_create_batches_table.php
│   └── seeders/
│       └── MedicineSeeder.php
└── routes/
    └── api.php
```

### Flutter (mobile/)
```
mobile/
├── lib/
│   ├── controllers/
│   │   └── medicine_controller.dart
│   ├── models/
│   │   ├── medicine.dart
│   │   ├── variant.dart
│   │   └── batch.dart
│   ├── screens/
│   │   ├── medicine_list_screen.dart
│   │   ├── add_medicine_screen.dart
│   │   └── medicine_detail_screen.dart
│   ├── services/
│   │   └── api_service.dart
│   └── main.dart
└── pubspec.yaml
```

## 🎨 UI Screenshots

The Flutter app features:
- **Medicine List**: Expandable cards showing all variants when tapped
- **Add Medicine Form**: Dynamic rows to add multiple dosages for one medicine
- **Medicine Detail**: Complete information with batch tracking and expiry indicators

## 🛠️ Tech Stack

**Backend:**
- Laravel 12
- SQLite (default) / MySQL / PostgreSQL
- Eloquent ORM
- API Resources

**Frontend:**
- Flutter 3.10+
- GetX (State Management)
- Material 3 Design
- HTTP package

## 📚 Documentation

For detailed implementation details, see:
- [Implementation Plan](/.gemini/antigravity/brain/*/implementation_plan.md)
- [Complete Walkthrough](/.gemini/antigravity/brain/*/walkthrough.md)

## 🧪 Sample Data

The seeder creates 5 medicines with various scenarios:
1. **Dolo** - Multiple tablet strengths (650mg, 500mg)
2. **Azithral** - Antibiotic with expiring batch
3. **Cetrizine** - Antihistamine
4. **Crocin** - Multiple forms (Syrup, Tablet)
5. **D-Rise** - Vitamin supplement with IU units

## 🔐 Security Notes

- Add authentication (Laravel Sanctum recommended)
- Validate all user inputs
- Use environment variables for sensitive data
- Enable CORS for Flutter app

## 📄 License

This is a demonstration project for educational purposes.

## 👨‍💻 Author

Built as a Senior Full-Stack Developer demonstration project showcasing Laravel 12 and Flutter integration with complex relational data modeling.
