# 🔔 Custom Notification Sound Setup Guide

## ✅ Code Changes: DONE

I've already updated your code to use custom notification sounds!

## 📂 Where to Put Your MP3 File

### For Android (Required):

1. **Folder created:** `android/app/src/main/res/raw/`
2. **Put your MP3 file there and rename it to:** `notification_sound.mp3`
   - ⚠️ **Important:**
     - Use lowercase letters only
     - No spaces in filename
     - Keep the name as `notification_sound.mp3`

**File path should be:**

```
android/app/src/main/res/raw/notification_sound.mp3
```

### For iOS (Required for iOS devices):

1. **Copy your sound file to:** `ios/Runner/notification_sound.mp3`
2. **Open Xcode:**
   - Navigate to `ios/` folder
   - Double-click `Runner.xcworkspace` to open in Xcode
   - Right-click on the `Runner` folder (yellow folder icon)
   - Select "Add Files to 'Runner'..."
   - Select your `notification_sound.mp3` file
   - ✅ Make sure "Copy items if needed" is checked
   - ✅ Make sure "Add to targets: Runner" is checked
   - Click "Add"

## 🎵 Sound File Requirements

### Android:

- ✅ Supported formats: MP3, WAV, OGG
- ✅ Recommended: MP3 or OGG
- 📏 Keep file size under 500KB for best performance
- ⏱️ Duration: 2-5 seconds recommended

### iOS:

- ✅ Supported formats: MP3, WAV, CAF, AIFF
- ✅ Recommended: CAF format (best for iOS)
- 📏 Keep file size small
- ⏱️ Duration: 2-5 seconds recommended

**💡 Tip:** If you want to convert MP3 to CAF for iOS:

```bash
# Run this in your ios/Runner/ folder
afconvert notification_sound.mp3 notification_sound.caf -d ima4 -f caff -v
```

## 🔧 What I Changed in Your Code

### 1. Notification Channel (Background notifications)

- Updated the channel with custom sound
- File: `lib/service/firebase_messaging_service.dart`
- Line ~126: Added `sound: RawResourceAndroidNotificationSound('notification_sound')`

### 2. Foreground Notifications (Android)

- Updated AndroidNotificationDetails with custom sound
- Line ~230: Added `sound: RawResourceAndroidNotificationSound('notification_sound')`

### 3. iOS Notifications

- Updated DarwinNotificationDetails with custom sound
- Line ~262: Changed from `'default'` to `'notification_sound.mp3'`

## ✅ Testing Your Custom Sound

### On Android:

1. Copy your `notification_sound.mp3` to `android/app/src/main/res/raw/`
2. Run: `flutter clean`
3. Run: `flutter pub get`
4. Build and run the app
5. Send a test notification

### On iOS:

1. Add the sound file to Xcode project (see steps above)
2. Run: `flutter clean`
3. Run: `flutter pub get`
4. Build and run the app on iOS device/simulator
5. Send a test notification

## 🚨 Troubleshooting

### Sound doesn't play on Android:

- ✅ Check file name is exactly `notification_sound.mp3`
- ✅ Check file is in `android/app/src/main/res/raw/` folder
- ✅ Run `flutter clean` and rebuild
- ✅ Make sure file size is under 500KB
- ✅ Uninstall app and reinstall

### Sound doesn't play on iOS:

- ✅ Make sure file is added to Xcode project target
- ✅ Check file name matches in code (`notification_sound.mp3`)
- ✅ Try converting to CAF format
- ✅ Run `flutter clean` and rebuild
- ✅ Check iOS device is not in silent mode

## 📝 Quick Checklist

- [ ] Copy `notification_sound.mp3` to `android/app/src/main/res/raw/`
- [ ] For iOS: Add file to Xcode project (see iOS steps above)
- [ ] Run `flutter clean`
- [ ] Run `flutter pub get`
- [ ] Rebuild and test the app
- [ ] Test notification sound (app closed)
- [ ] Test notification sound (app in foreground)

## 🎯 Current Configuration

Your app will now use `notification_sound.mp3` for:

- ✅ Foreground notifications (app open)
- ✅ Background notifications (app closed/minimized)
- ✅ Both Android and iOS platforms

---

**Need to change the sound file later?**
Just replace the `notification_sound.mp3` file in both folders and rebuild the app!
