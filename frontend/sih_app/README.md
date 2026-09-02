# Viraasat AI

Viraasat AI is a Flutter-based platform built for the Smart India Hackathon (SIH) to help traditional artisans showcase and manage their products while preserving India's rich cultural heritage.

The current development focuses on the **Artisan/Seller experience**, with the architecture designed to support future buyer-side functionality.

---

## 🚀 Current Status

The project is currently in the **Artisan/Seller MVP development phase**.

### Implemented

- User authentication
- Artisan profile
- Profile editing
- Seller dashboard
- Add Product interface
- Product image selection
- Product image upload
- Voice recording
- Audio upload
- Regional language selection
- Supabase integration
- Riverpod state management
- GoRouter navigation
- Repository-based architecture

### In Progress

- Product database
- Product draft and publishing flow
- Product-image database relationship
- AI-assisted product features
- Final database and storage security policies

---

## 🛠️ Tech Stack

### Frontend

- Flutter
- Dart

### State Management

- Riverpod

### Navigation

- GoRouter

### Backend

- Supabase
  - Authentication
  - PostgreSQL Database
  - Storage

### Networking

- Dio
- HTTP

### Media

- Image Picker
- Audio Recording

---

## 🏗️ Architecture

The application follows a layered architecture to keep the UI independent from backend implementation.

```text
Flutter UI
    ↓
Riverpod
    ↓
Models
    ↓
Repository Interfaces
    ↓
Repository Implementations
    ↓
Supabase / External Services