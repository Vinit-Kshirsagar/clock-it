# Setup

## Open the project

```bash
git clone https://github.com/Vinit-Kshirsagar/clock-it.git
cd clock-it
open ClockIt.xcodeproj
```

## Signing

The desktop widget only appears after the app and widget extension are signed with an Apple development team.

1. Select the **ClockIt** target.
2. Open **Signing & Capabilities**.
3. Enable automatic signing and choose your team.
4. Repeat for the **ClockItWidget** target.
5. Confirm both targets use the app group `group.com.vinitk.clockit`.

## API key

AI style generation needs a SpaceXSI key.

- In the app: **Clock It → Settings**, paste the key, then save.
- Or launch from a shell with `XAI_API_KEY` exported.

Do not commit the key. `.env` is ignored by git.

## Build from the terminal

```bash
xcodebuild \
  -project ClockIt.xcodeproj \
  -scheme ClockIt \
  -configuration Debug \
  -destination 'platform=macOS' \
  -allowProvisioningUpdates \
  build
```

## First run

1. Launch Clock It.
2. The studio reads the current wallpaper and prepares four clock designs.
3. Switch **Analog** or **Digital**, or pick a design from the gallery.
4. Type an iteration prompt and click **Iterate**.
5. Click **Update Desktop Widget**.
6. Add the native widget from the desktop widget gallery.
