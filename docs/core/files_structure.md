# for screens

General screen module pattern
lib/screens/<feature>/
├── <feature>_screen.dart
├── layouts/
│   ├── <feature>_mobile_layout.dart
│   ├── <feature>_desktop_layout.dart
└── widgets/
    ├── ...

Unified contact list (clean structure)
lib/screens/contact/list/
├── unified_contact_list_screen.dart
├── layouts/
│   ├── unified_contact_mobile_layout.dart
│   ├── unified_contact_desktop_layout.dart
└── widgets/
    ├── contact_type_selector.dart
