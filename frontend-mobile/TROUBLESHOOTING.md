# Troubleshooting Guide - No Articles Showing

## Quick Diagnostic Steps

Follow these steps in order to identify the issue:

### Step 1: Check the Console/Debug Output

When you run the app, look for debug messages in the console that start with 🔍:

```
🔍 DEBUG: HOST = https://advweb-backend.vercel.app
🔍 DEBUG: Full URL = https://advweb-backend.vercel.app/api/articles
🔍 DEBUG: Status Code = 200
🔍 DEBUG: Response Body = [...]
```

### Step 2: Check for Common Issues

#### Issue 1: HOST is null or undefined
**Console shows:** `🔍 DEBUG: HOST = null`

**Solution:**
1. Create the `.env` file at: `flutter_application_1/assets/.env`
2. Add this line:
   ```
   HOST=https://advweb-backend.vercel.app
   ```
3. Make sure `pubspec.yaml` includes:
   ```yaml
   flutter:
     assets:
       - assets/
       - assets/.env
   ```
4. Stop the app completely and run:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

#### Issue 2: API Returns Non-200 Status Code
**Console shows:** `🔍 DEBUG: Status Code = 404` or `🔍 DEBUG: Status Code = 500`

**Solution:**
- Check if the API endpoint is correct
- Test the API directly in your browser or Postman:
  - URL: `https://advweb-backend.vercel.app/api/articles`
  - Method: GET
  - Headers: `Accept: application/json`

#### Issue 3: Data Format Mismatch
**Console shows:** Error parsing article

**Solution:**
Check the API response format matches your Article model:

**Expected format:**
```json
[
  {
    "_id": "some-id",
    "name": "Author Name",
    "title": "Article Title",
    "content": ["Item 1", "Item 2"],
    "isActive": true
  }
]
```

**Your Article model expects:**
- `_id` (String) → maps to `aid`
- `name` (String) → maps to `name`
- `title` (String) → maps to `title`
- `content` (Array of strings) → maps to `content`
- `isActive` (Boolean) → maps to `isActive`

#### Issue 4: Empty Array Returned
**Console shows:** `🔍 DEBUG: Number of items = 0`

**Solution:**
- The API is working but has no data
- Try adding articles using the Add button
- Check your backend database

#### Issue 5: Network Error
**Console shows:** `❌ ERROR: Connection refused` or `❌ ERROR: SocketException`

**Solution:**
- Check your internet connection
- Check if the backend is running/accessible
- Try accessing the URL in a browser

#### Issue 6: CORS Error (Web only)
**Console shows:** `Access-Control-Allow-Origin` error

**Solution:**
- This is a backend issue
- The backend needs to allow CORS requests
- For local testing, run on mobile/desktop instead of web

---

## Testing the API Connection

### Test 1: Check Console Output
Run the app and check the console for the debug messages added to the code.

### Test 2: Manual API Test
Open your browser or Postman and test:
```
GET https://advweb-backend.vercel.app/api/articles
```

**Expected Response:** JSON array of articles

### Test 3: Check .env File
1. Navigate to: `flutter_application_1/assets/`
2. Check if `.env` file exists
3. Open it and verify:
   ```
   HOST=https://advweb-backend.vercel.app
   ```

### Test 4: Verify Imports
Check `lib/main.dart` has:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  await dotenv.load(fileName: "assets/.env");
  runApp(MyApp());
}
```

---

## Expected Debug Flow

When everything works correctly, you should see this in the console:

```
📱 ArticleScreen: Fetching articles...
🔍 DEBUG: HOST = https://advweb-backend.vercel.app
🔍 DEBUG: Full URL = https://advweb-backend.vercel.app/api/articles
🔍 DEBUG: Status Code = 200
🔍 DEBUG: Response Body = [{"_id":"...","name":"...","title":"...","content":[...],"isActive":true}]
🔍 DEBUG: Parsed data type = _GrowableList<dynamic>
🔍 DEBUG: Number of items = 5
🔍 DEBUG: First item = {_id: ..., name: ..., title: ..., content: [...], isActive: true}
📱 ArticleScreen: Got 5 items from API
📱 ArticleScreen: Successfully parsed 5 articles
```

---

## Common Error Messages Explained

### Error: "Error fetching articles: Exception: Failed to load data: 404"
- The API endpoint doesn't exist
- Check the URL is correct: `/api/articles` not `/posts`

### Error: "Error fetching articles: type 'Null' is not a subtype of type 'String'"
- The .env file is missing or HOST is not loaded
- See "Issue 1" above

### Error: "Error parsing article: ..."
- The API response format doesn't match your model
- Compare actual response with expected format
- Check field names in API response vs Article.fromJson()

### Error: "No equipment article to display..."
- API returned empty array (no errors, just no data)
- Backend database is empty
- Try adding articles

---

## Quick Fix Checklist

- [ ] `.env` file exists in `assets/` folder
- [ ] `.env` contains `HOST=https://advweb-backend.vercel.app`
- [ ] `pubspec.yaml` includes `assets/.env` in assets section
- [ ] Ran `flutter clean` and `flutter pub get`
- [ ] App completely restarted (not hot reload)
- [ ] Internet connection is working
- [ ] API endpoint is accessible (test in browser)
- [ ] API returns JSON array format
- [ ] API response fields match Article model

---

## Still Not Working?

If you've tried everything above, share these details:

1. **Console output** - Copy all messages starting with 🔍 or ❌
2. **API test result** - What you see when opening the URL in browser
3. **Error on screen** - Screenshot or exact error message
4. **Environment** - Android/iOS/Web, emulator or physical device

---

## Additional Tips

### Enable More Debugging
In `lib/main.dart`, ensure debug mode is enabled:
```dart
void main() {
  debugPrint('Starting app...');
  // Your existing code
}
```

### Check Network Permissions
For Android, ensure `AndroidManifest.xml` has:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### Test with Sample Data
Temporarily bypass the API to test the UI:
```dart
// In article_screen.dart, replace _getAllArticles with:
Future<void> _getAllArticles() async {
  // Test data
  final testArticles = [
    Article(
      aid: '1',
      name: 'Test Author',
      title: 'Test Article',
      content: ['Test content line 1', 'Test content line 2'],
      isActive: true,
    ),
  ];
  
  setState(() {
    _allArticles = testArticles;
    _filteredArticles = testArticles;
  });
}
```

If test data shows up, the issue is with the API connection, not the UI.

---

## Debug Code Added

The following debug statements have been added to help diagnose issues:

### In `ArticleService.getAllArticle()`:
- Prints HOST value
- Prints full URL
- Prints HTTP status code
- Prints response body
- Prints parsed data info

### In `ArticleScreen._getAllArticles()`:
- Prints fetch start
- Prints number of items received
- Prints parsing errors for each item
- Prints successful parse count

### On Screen:
- Shows actual error message instead of generic message
- Includes a Retry button
- Visual error indicator with icon

---

**Last Updated:** October 18, 2025

