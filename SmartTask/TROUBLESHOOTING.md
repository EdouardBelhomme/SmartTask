# Troubleshooting Guide

## Common Issues

### 1. "Manual Mode" / Location Features Disabled

**Symptom:** The "Magic Switch" loop icon is crossed out or missing; lists do not update when moving between Home/Work.
**Cause:** Location permission was denied by the user.
**Resolution:**

1. Open iOS Settings.
2. Scroll down to **SmartTask**.
3. Tap **Location**.
4. Change setting to **"Always"** (Required for background switching) or **"While Using"** (Foreground only).
5. Relaunch the app.

### 2. Widget Not Updating

**Symptom:** Widget shows old tasks or says "No tasks" when tasks exist.
**Cause:** System reload budget exhausted or background task failure.
**Resolution:**

- Open the main app to force a timeline reload.
- Verify "Background App Refresh" is enabled for SmartTask.

### 3. "No saved location" in Settings

**Symptom:** User cannot use "Work" or "Home" filters.
**Cause:** Saved locations in `UserDefaults` are empty.
**Resolution:**

- Go to **Settings > My Configured Places**.
- Tap **Edit on map**.
- Set the pin and tap "Save" for Home and Work.

## Debugging

### Resetting Onboarding

To restart the onboarding flow for testing:

1. Delete the app from the Simulator/Device.
2. Re-install via Xcode.
   _Note: `UserDefaults` flag `hasCompletedOnboarding` is cleared on deletion._

### Simulator Location Testing

To test geofencing without moving:

1. Run app in Simulator.
2. In Simulator Menu: **Features > Location**.
3. Select **Custom Location...**
4. Enter coordinates for a saved "Work" location.
5. Watch the app UI for a "You're in Work" notification or list filter change.
