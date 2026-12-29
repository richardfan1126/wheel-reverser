# Wheel Reverser

A macOS menu bar app that reverses scrolling from a wheel mouse and leaves the
trackpad alone.

## Build

You need the Xcode Command Line Tools. Xcode itself is not required.

1. Create a local signing certificate. You only need to do this once:

   ```sh
   scripts/create-signing-cert.sh
   ```

2. Build the app:

   ```sh
   scripts/build.sh
   ```

   The result is `build/Wheel Reverser.app`.

The certificate is stored in your login keychain as "Wheel Reverser Local
Signing". It gives every build the same identity, so macOS can recognise a
rebuilt copy as the same app. On macOS 26.7, Accessibility access was kept after
a rebuild with changed code.

Run the tests with:

```sh
scripts/test.sh
```

## Install

1. Quit Wheel Reverser if it is running.
2. Move `build/Wheel Reverser.app` to `/Applications`, replacing any older copy.
3. Open it. A mouse icon appears in the menu bar.
4. Choose **Grant access...** from its menu and turn on **Wheel Reverser** in the
   Accessibility list. Reversal starts within a few seconds.

Install the app in `/Applications` before turning on **Start at login**, so the
login item points to a permanent location.

## Use

- **Reverse mouse wheel** turns reversal on or off. The choice is remembered.
- **Start at login** opens the app when you log in. If macOS asks for approval,
  turn on Wheel Reverser under **System Settings > General > Login Items &
  Extensions**.

The wheel always scrolls opposite to the system setting. Use **Natural
scrolling** in System Settings to choose the trackpad direction, and the wheel
gets the other one.

## Known limits

- Magic Mouse is not reversed, because it looks like a trackpad to the app. The
  same can happen with mouse software that adds smooth scrolling.
- Scrolling that other software generates, such as remote control tools, may be
  reversed too.
- Swipe gestures, and apps that scroll using gestures, are not affected.
- Running another scroll-reversing app at the same time can cancel this one out.

## Uninstall

1. Turn off **Start at login**, then choose **Quit**.
2. Move `/Applications/Wheel Reverser.app` to the Trash.
3. Remove **Wheel Reverser** from the Accessibility list in System Settings.
4. Optional: delete the saved setting with
   `defaults delete local.wheel-reverser`, and delete the "Wheel Reverser Local
   Signing" certificate and its key in Keychain Access.

## License

[MIT](LICENSE)
