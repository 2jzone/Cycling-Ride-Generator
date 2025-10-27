# Application Architecture & Flow Diagram

## 📐 Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                     Flutter Application                      │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                        UI Layer                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Article    │  │   Article    │  │   Article    │      │
│  │   Screen     │◄─┤    Detail    │◄─┤   Dialog     │      │
│  │   (List)     │  │   Screen     │  │  (Widget)    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     Service Layer                            │
│                  ┌──────────────────┐                        │
│                  │ ArticleService   │                        │
│                  │  - getAllArticle │                        │
│                  │  - createArticle │                        │
│                  │  - updateArticle │                        │
│                  │  - deleteArticle │                        │
│                  └──────────────────┘                        │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      Model Layer                             │
│                  ┌──────────────────┐                        │
│                  │  Article Model   │                        │
│                  │  - fromJson()    │                        │
│                  │  - toJson()      │                        │
│                  │  - copyWith()    │                        │
│                  └──────────────────┘                        │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                       Network Layer                          │
│                      HTTP Package                            │
│               (GET, POST, PUT, DELETE)                       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Backend API                               │
│         https://advweb-backend.vercel.app                    │
│                    /posts endpoints                          │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 User Flow Diagrams

### Flow 1: Add Article

```
┌──────────┐
│  User    │
└────┬─────┘
     │ Taps "Add Article" FAB
     ▼
┌──────────────────┐
│  ArticleScreen   │
└────┬─────────────┘
     │ showDialog()
     ▼
┌──────────────────┐
│  ArticleDialog   │
│  ┌────────────┐  │
│  │Title Field │  │
│  │Body Field  │  │
│  └────────────┘  │
└────┬─────────────┘
     │ User fills form & submits
     │ (Validation runs)
     ▼
┌──────────────────┐
│  Loading State   │
│  ⏳ Indicator    │
└────┬─────────────┘
     │ onSubmit callback
     ▼
┌──────────────────────┐
│  ArticleService      │
│  createArticle()     │
└────┬─────────────────┘
     │ HTTP POST
     ▼
┌──────────────────────┐
│  Backend API         │
│  POST /posts         │
└────┬─────────────────┘
     │ Response 201
     ▼
┌──────────────────────┐
│  Success Handling    │
│  - Close dialog      │
│  - Show SnackBar ✅  │
│  - Refresh list      │
└────┬─────────────────┘
     │
     ▼
┌──────────────────────┐
│  Updated List        │
│  (New article shown) │
└──────────────────────┘
```

### Flow 2: Edit Article

```
┌──────────┐
│  User    │
└────┬─────┘
     │ Taps article card
     ▼
┌────────────────────────┐
│  ArticleDetailScreen   │
│  (VIEW MODE)           │
│  - Display title       │
│  - Display body        │
│  - Show Edit FAB       │
└────┬───────────────────┘
     │ Taps "Edit" FAB
     ▼
┌────────────────────────┐
│  ArticleDetailScreen   │
│  (EDIT MODE)           │
│  ┌──────────────────┐  │
│  │ TextField: Title │  │
│  │ TextField: Body  │  │
│  └──────────────────┘  │
│  Show Save FAB         │
└────┬───────────────────┘
     │ User edits & taps "Save"
     │ (Validation runs)
     ▼
┌──────────────────────┐
│  Loading State       │
│  ⏳ FAB shows spinner│
└────┬─────────────────┘
     │ _toggleEditMode()
     ▼
┌──────────────────────┐
│  ArticleService      │
│  updateArticle()     │
└────┬─────────────────┘
     │ HTTP PUT
     ▼
┌──────────────────────┐
│  Backend API         │
│  PUT /posts/:id      │
└────┬─────────────────┘
     │ Response 200
     ▼
┌──────────────────────┐
│  Success Handling    │
│  - Switch to VIEW    │
│  - Show SnackBar ✅  │
│  - Update display    │
└────┬─────────────────┘
     │
     ▼
┌────────────────────────┐
│  ArticleDetailScreen   │
│  (VIEW MODE)           │
│  (Updated content)     │
└────────────────────────┘
```

### Flow 3: Delete Article

```
┌──────────┐
│  User    │
└────┬─────┘
     │ Taps article card
     ▼
┌────────────────────────┐
│  ArticleDetailScreen   │
│  Shows Delete icon     │
└────┬───────────────────┘
     │ Taps Delete icon
     ▼
┌────────────────────────┐
│  Confirmation Dialog   │
│  "Are you sure?"       │
│  [Cancel] [Delete]     │
└────┬───────────────────┘
     │ User confirms
     ▼
┌──────────────────────┐
│  Full-Screen Loading │
│  ⏳ "Deleting..."    │
└────┬─────────────────┘
     │ _deleteArticle()
     ▼
┌──────────────────────┐
│  ArticleService      │
│  deleteArticle()     │
└────┬─────────────────┘
     │ HTTP DELETE
     ▼
┌──────────────────────┐
│  Backend API         │
│  DELETE /posts/:id   │
└────┬─────────────────┘
     │ Response 200
     ▼
┌──────────────────────┐
│  Success Handling    │
│  - Pop to list       │
│  - Show SnackBar ✅  │
│  - Refresh list      │
└────┬─────────────────┘
     │
     ▼
┌──────────────────────┐
│  Updated List        │
│  (Article removed)   │
└──────────────────────┘
```

---

## 📦 Component Hierarchy

```
ArticleScreen (StatefulWidget)
├─── AppBar
├─── SafeArea
│    ├─── Header (Gradient Container)
│    ├─── Search Bar (TextField)
│    └─── Article List (FutureBuilder + ListView)
│         └─── Article Cards (Clickable)
│              └─── Navigation → ArticleDetailScreen
└─── FloatingActionButton ("Add Article")
     └─── Opens → ArticleDialog

ArticleDetailScreen (StatefulWidget)
├─── AppBar
│    ├─── Back Button
│    ├─── Delete Button (View Mode)
│    └─── Cancel Button (Edit Mode)
├─── Body (SingleChildScrollView)
│    ├─── Header Image (Gradient)
│    ├─── Title (Text or TextField)
│    ├─── Article ID Badge
│    └─── Body (Text or TextField)
└─── FloatingActionButton
     ├─── "Edit" (View Mode)
     └─── "Save" (Edit Mode)

ArticleDialog (StatefulWidget)
└─── Dialog
     ├─── Header (Icon + Title + Close)
     ├─── Form
     │    ├─── Title Field (TextFormField)
     │    └─── Body Field (TextFormField)
     └─── Action Buttons
          ├─── Cancel Button
          └─── Submit Button (with loading)
```

---

## 🔀 State Management

### ArticleScreen States
```dart
_futureArticles: Future<List<Article>>  // API call state
_allArticles: List<Article>             // Complete dataset
_filteredArticles: List<Article>        // Search filtered
_isSearching: bool                      // Search active flag
```

### ArticleDetailScreen States
```dart
_isEditMode: bool              // View/Edit toggle
_isLoading: bool               // Save operation
_isDeleting: bool              // Delete operation
_currentArticle: Article       // Current article data
_titleController: TextEditingController
_bodyController: TextEditingController
```

### ArticleDialog States
```dart
_isLoading: bool               // Submit operation
_titleController: TextEditingController
_bodyController: TextEditingController
_formKey: GlobalKey<FormState> // Form validation
```

---

## 🎯 Data Flow

### Read Operation (GET)
```
UI Request
    ↓
ArticleService.getAllArticle()
    ↓
HTTP GET /posts
    ↓
JSON Response
    ↓
Article.fromJson()
    ↓
List<Article>
    ↓
setState() → UI Update
```

### Create Operation (POST)
```
User Input (Dialog)
    ↓
Form Validation
    ↓
ArticleService.createArticle(title, body)
    ↓
HTTP POST /posts + JSON body
    ↓
Response 201
    ↓
Article.fromJson()
    ↓
Success Callback
    ↓
Refresh List → UI Update
```

### Update Operation (PUT)
```
User Input (Edit Mode)
    ↓
Form Validation
    ↓
ArticleService.updateArticle(id, title, body)
    ↓
HTTP PUT /posts/:id + JSON body
    ↓
Response 200
    ↓
Article.fromJson()
    ↓
setState() → View Mode → UI Update
```

### Delete Operation (DELETE)
```
User Confirmation
    ↓
ArticleService.deleteArticle(id)
    ↓
HTTP DELETE /posts/:id
    ↓
Response 200
    ↓
Pop Navigation
    ↓
Refresh List → UI Update
```

---

## 🛡️ Error Handling Flow

```
API Call
    ↓
Try-Catch Block
    ↓
┌──────────────────┬──────────────────┐
│    Success       │      Error       │
└────────┬─────────┴─────────┬────────┘
         │                   │
         ▼                   ▼
    Return Data    Throw Exception
         │                   │
         ▼                   ▼
    Process Result    Catch in UI
         │                   │
         ▼                   ▼
   Update State      Show SnackBar
         │              (Red, Error)
         ▼
   Show SnackBar
  (Green, Success)
```

---

## 📱 Screen Navigation Map

```
┌─────────────────────────────────────────────────┐
│              Home Screen                        │
│           (Not shown - assumed)                 │
└────────────────────┬────────────────────────────┘
                     │
                     ▼
        ┌────────────────────────┐
        │   ArticleScreen        │
        │   (Main List)          │
        └────┬──────────────┬────┘
             │              │
    Tap FAB  │              │  Tap Article
             │              │
             ▼              ▼
    ┌────────────┐  ┌──────────────────┐
    │  Article   │  │ ArticleDetail    │
    │  Dialog    │  │ Screen           │
    │            │  │                  │
    │ [Add New]  │  │ [View/Edit/Del]  │
    └────┬───────┘  └────┬─────────────┘
         │               │
         │ Submit        │ Save/Delete
         │               │
         ▼               ▼
    ┌────────────────────────────┐
    │   Back to ArticleScreen    │
    │   (List Refreshed)         │
    └────────────────────────────┘
```

---

## 🔧 Dependency Injection

```
ArticleScreen
    └─── Creates ArticleService instance
              (on each operation)

ArticleDetailScreen
    ├─── Receives Article via constructor
    ├─── Creates ArticleService instance
    └─── Receives callbacks (onUpdate, onDelete)

ArticleDialog
    ├─── Receives onSubmit callback
    └─── Callback creates ArticleService
```

---

## 📊 Performance Optimizations

1. **Lazy Loading**: FutureBuilder loads data on demand
2. **State Management**: Local state for UI, no global state
3. **Form Validation**: Client-side validation before API calls
4. **Loading States**: Prevent duplicate submissions
5. **Error Boundaries**: Try-catch on all async operations
6. **Mounted Checks**: Prevent setState on unmounted widgets

---

## 🎨 Theme Integration

```
MaterialApp Theme
    ↓
Theme.of(context)
    ↓
Extract Colors:
├─── colorScheme.primary
├─── colorScheme.surface
├─── colorScheme.onSurface
└─── brightness (dark/light)
    ↓
Apply to Widgets
├─── Headers (Gradient)
├─── Cards (Surface)
├─── Text (OnSurface)
└─── Buttons (Primary)
```

---

## 🔐 Validation Rules

```
Title Field
├─── Required: ✓
├─── Min Length: 3 chars
└─── Max Length: unlimited

Body Field
├─── Required: ✓
├─── Min Length: 10 chars
└─── Max Length: unlimited

Validation Trigger
├─── On Form Submit
└─── Shows error below field
```

---

## 📡 API Contract

### Request Format (POST/PUT)
```json
{
  "title": "string",
  "body": "string",
  "userId": 1
}
```

### Response Format (GET/POST/PUT)
```json
{
  "id": number,
  "userId": number,
  "title": "string",
  "body": "string"
}
```

### Status Codes
- `200` - Success (GET/PUT/DELETE)
- `201` - Created (POST)
- `4xx` - Client Error
- `5xx` - Server Error

---

## 🚀 Build & Deploy Flow

```
Development
    ↓
flutter pub get
    ↓
flutter run (debug)
    ↓
Testing
    ↓
flutter build [platform]
    ├─── apk (Android)
    ├─── ios (iOS)
    └─── web (Web)
    ↓
Deployment
```

---

## 📂 File Dependencies

```
article_screen.dart
├─── imports article_model.dart
├─── imports article_service.dart
├─── imports article_dialog.dart
└─── imports custom_text.dart

article_dialog.dart
└─── (No custom dependencies)

article_service.dart
├─── imports constants.dart
├─── imports article_model.dart
└─── imports http package

article_model.dart
└─── (No dependencies)

constants.dart
└─── imports flutter_dotenv
```

---

**Architecture by:** AI Assistant  
**Date:** October 17, 2025  
**Version:** 1.0


