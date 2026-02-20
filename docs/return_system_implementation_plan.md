# Return Product System - Implementation Plan

## 📋 Overview

This plan implements a complete return product system following the existing purchase screen patterns, with navigation integration and proper permissions.

## 🎯 Implementation Goals

- Create customer return functionality (customers returning products to store)
- Create supplier return functionality (store returning products to suppliers)
- Support both product-specific returns and note-only returns
- Follow existing app architecture and patterns
- Integrate with navigation system
- Add proper permissions

## 📂 Task Breakdown

### **Phase 1: Foundation Setup**

- [Task 1.1: Create Return Models](./tasks/task_1_1_create_return_models.md)
- [Task 1.2: Update App Permissions](./tasks/task_1_2_update_app_permissions.md)
- [Task 1.3: Update Router Configuration](./tasks/task_1_3_update_router.md)

### **Phase 2: Provider Development**

- [Task 2.1: Create Return Provider](./tasks/task_2_1_create_return_provider.md)

### **Phase 3: UI Components Development**

- [Task 3.1: Create Return Type Selector Widget](./tasks/task_3_1_return_type_selector.md)
- [Task 3.2: Create Return Method Selector Widget](./tasks/task_3_2_return_method_selector.md)
- [Task 3.3: Create Return Product Card Widget](./tasks/task_3_3_return_product_card.md)
- [Task 3.4: Create Return Summary Card Widget](./tasks/task_3_4_return_summary_card.md)

### **Phase 4: Main Screens Development**

- [Task 4.1: Create Main Return Screen](./tasks/task_4_1_main_return_screen.md)
- [Task 4.2: Create Return List Screen](./tasks/task_4_2_return_list_screen.md)

### **Phase 5: API Integration**

- [Task 5.1: Create Return API Service](./tasks/task_5_1_return_api_service.md)

### **Phase 6: Navigation Integration**

- [Task 6.1: Update Navigation Items](./tasks/task_6_1_update_navigation.md)

### **Phase 7: Contact Integration**

- [Task 7.1: Update Contact Provider](./tasks/task_7_1_update_contact_provider.md)
- [Task 7.2: Update Contact Details Screens](./tasks/task_7_2_update_contact_details.md)

### **Phase 8: Localization**

- [Task 8.1: Add Return Translations](./tasks/task_8_1_add_translations.md)

### **Phase 9: Testing & Final Integration**

- [Task 9.1: Integration Testing & Final Setup](./tasks/task_9_1_integration_testing.md)

## 🗂️ New Files Structure

```
lib/
├── models/
│   └── return/
│       ├── return_model.dart
│       └── return_product_model.dart
├── providers/
│   └── return_provider.dart
├── screens/
│   └── return/
│       ├── return_screen.dart
│       ├── return_list_screen.dart
│       └── widgets/
│           ├── return_type_selector.dart
│           ├── return_method_selector.dart
│           ├── return_product_card.dart
│           └── return_summary_card.dart
└── services/
    └── return_api_service.dart
```

## 🔄 Existing Files to Update

- `lib/const/app_permissions.dart`
- `lib/const/router.dart`
- `lib/controllers/contact_provider.dart`
- `lib/widgets/navigation/navigation_items.dart`
- `assets/translations/ar-SA.json`
- `assets/translations/en-US.json`
- `lib/main.dart` (provider registration)

## 📋 Implementation Checklist

- [x] Phase 1: Foundation Setup (3 tasks)
  - [x] Task 1.1: Create Return Models ✅
  - [x] Task 1.2: Update App Permissions ✅
  - [x] Task 1.3: Update Router Configuration ✅
- [x] Phase 2: Provider Development (1 task)
  - [x] Task 2.1: Create Return Provider ✅
- [x] Phase 3: UI Components Development (4 tasks)
  - [x] Task 3.1: Create Return Type Selector Widget ✅
  - [x] Task 3.2: Create Return Method Selector Widget ✅
  - [x] Task 3.3: Create Return Product Card Widget ✅
  - [x] Task 3.4: Create Return Summary Card Widget ✅
- [x] Phase 4: Main Screens Development (2 tasks)
  - [x] Task 4.1: Create Main Return Screen ✅
  - [x] Task 4.2: Create Return List Screen ✅
- [x] Phase 5: API Integration (1 task)
  - [x] Task 5.1: Create Return API Service ✅
- [x] Phase 6: Navigation Integration (1 task)
  - [x] Task 6.1: Update Navigation Items ✅
- [x] Phase 7: Contact Integration (2 tasks)
  - [x] Task 7.1: Update Contact Provider ✅
  - [x] Task 7.2: Update Contact Details Screens ✅
- [x] Phase 8: Localization (1 task)
  - [x] Task 8.1: Add Return Translations ✅
- [x] Phase 9: Testing & Final Integration (1 task)
  - [x] Task 9.1: Integration Testing & Final Setup ✅

## ⚙️ Key Features

### Return Types Supported

- **Customer Return**: Customer returns products to store
  - Decreases customer balance
  - Increases inventory quantities
- **Supplier Return**: Store returns products to supplier  
  - Increases supplier balance
  - Decreases inventory quantities

### Processing Methods

- **Product-Specific Return**: Select actual products with quantities
- **Note-Only Return**: Just enter total amount and notes

### Integration Points

- Navigation drawer access
- Contact statements integration
- Dedicated returns list screen
- Proper permissions system
- Responsive design (mobile + desktop)

## 🚀 Getting Started

1. Start with Phase 1 tasks to set up the foundation
2. Implement the provider in Phase 2
3. Build UI components in Phase 3
4. Create main screens in Phase 4
5. Integrate with API in Phase 5
6. Complete navigation and contact integration
7. Add localization support
8. Test and finalize integration

Each task file contains detailed implementation instructions, code examples, and specific requirements.
