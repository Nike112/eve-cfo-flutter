# FlutLab Setup Guide

Yes! You can absolutely use **FlutLab** (https://flutlab.io) to work on this project online without installing Flutter locally. Here's how to upload your project:

## Method 1: Upload via ZIP (Recommended)

### Step 1: Create a ZIP file of your project

1. **Navigate to the FlutterApp folder**:
   ```bash
   cd "/Users/nike/Desktop/Nike/codes/Hackathons/Neural dao/FlutterApp"
   ```

2. **Create a ZIP file** (excluding unnecessary files):
   ```bash
   # On Mac/Linux:
   zip -r eve_cfo_app.zip . -x "*.git*" "*.dart_tool*" "build/*" ".flutter-plugins*" ".flutter-plugins-dependencies*" ".packages*" ".pub-cache*"
   
   # Or manually zip the folder, excluding:
   # - .dart_tool/
   # - build/
   # - .flutter-plugins
   # - .flutter-plugins-dependencies
   # - .packages
   # - .pub-cache/
   ```

### Step 2: Upload to FlutLab

1. **Go to FlutLab**: https://flutlab.io
2. **Sign up/Login** (free account)
3. **Click "New Project"** or **"Import Project"**
4. **Select "Upload ZIP"** option
5. **Upload your `eve_cfo_app.zip` file**
6. **Wait for upload and extraction** (may take a few minutes)

### Step 3: Install Dependencies

1. Once uploaded, FlutLab will automatically detect `pubspec.yaml`
2. Click **"Get Dependencies"** or **"Pub Get"** button
3. Wait for dependencies to install (usually 1-2 minutes)

## Method 2: Git Repository (Alternative)

If you have the project on GitHub/GitLab:

1. **Push to GitHub** (if not already):
   ```bash
   cd FlutterApp
   git init
   git add .
   git commit -m "Initial Flutter app"
   # Create repo on GitHub and push
   ```

2. **In FlutLab**:
   - Click "New Project" → "Import from Git"
   - Enter your repository URL
   - FlutLab will clone and set up automatically

## Method 3: Manual File Upload

1. **Create a new project** in FlutLab
2. **Delete the default files**
3. **Upload files one by one** using the file browser:
   - Upload all files from `lib/` folder
   - Upload `pubspec.yaml`
   - Upload `assets/` folder (create it first if needed)
   - Upload `README.md` and other config files

## Important Notes for FlutLab

### 1. Assets Folder
Make sure the `assets/` folder is uploaded with:
- `financial-formulas.json`
- `prediction-formulas.json`

And verify `pubspec.yaml` has:
```yaml
flutter:
  assets:
    - assets/financial-formulas.json
    - assets/prediction-formulas.json
```

### 2. Dependencies
FlutLab will automatically install these from `pubspec.yaml`:
- provider
- http
- dio
- excel
- csv
- shared_preferences
- flutter_markdown
- intl

### 3. API Configuration
After uploading, update `lib/services/chat_service.dart`:
- Change `baseUrl` to your Next.js backend URL
- Or use direct Gemini API with `sendMessageDirect()`

### 4. Running the App
- Click **"Run"** button in FlutLab
- Choose platform: Web, Android, or iOS
- The app will compile and run in the browser/emulator

## Quick Checklist

- [ ] ZIP file created (excluding build files)
- [ ] Uploaded to FlutLab
- [ ] Dependencies installed (check pubspec.yaml)
- [ ] Assets folder uploaded with JSON files
- [ ] API endpoint configured in `chat_service.dart`
- [ ] App runs without errors

## Troubleshooting

### If dependencies fail:
1. Check `pubspec.yaml` syntax
2. Try "Clean" then "Get Dependencies" again
3. Check FlutLab console for error messages

### If assets not loading:
1. Verify `pubspec.yaml` has correct asset paths
2. Check file names match exactly (case-sensitive)
3. Run "Clean" and rebuild

### If import errors:
1. Check all files are uploaded
2. Verify file paths match imports
3. Check for missing `prediction_result.dart` (should be in `lib/models/`)

## FlutLab Features You'll Love

- ✅ No local Flutter installation needed
- ✅ Runs in browser
- ✅ Real-time code editing
- ✅ Built-in emulator
- ✅ Easy sharing and collaboration
- ✅ Free tier available

## Alternative: DartPad (For Quick Testing)

For quick code testing, you can also use:
- **DartPad**: https://dartpad.dev (but limited - no packages)

But **FlutLab is better** for full Flutter projects with dependencies!

---

**Ready to go!** Once uploaded, you can code, test, and run your app entirely in the browser. 🚀
