# Web Apps

You can add your own web apps using _Install > Web App_ in the Cuore menu (`Super + Space`). It'll ask you for the app name, app URL, and the icon URL, if it can't retrieve it via favicon. [Dashboard Icons](https://dashboardicons.com) has PNG icons for many web apps.

They'll then be accessible through the app launcher (`Super + Space`), and use the frameless web-app window. Web apps open in a Chromium-based browser (Chromium, Chrome or Brave), so you need one of those installed.

To remove a web app, go to _Remove > Web App_ in the Cuore menu.

Sign in to your accounts in the browser itself first: the web app window doesn't show password manager extensions, and it shares the browser's sign-ins.

All the keyboard hotkeys for these web apps can be changed in `~/.config/hypr/bindings.lua`.

When you're in a web app, you can copy the current URL to the clipboard using `Shift + Alt + L`.

Cuore doesn't install any web apps for you. These ones can be chosen, and come with a shortcut:

## Claude

[Claude](https://claude.ai/) is Anthropic's AI assistant.

You can start Claude using `Super + Shift + A`.

## Google apps

Google Messages, Google Photos, Google Maps, and Google Contacts.

You can start Google Messages using `Super + Shift + Ctrl + G`, Google Photos using `Super + Shift + P`, and Google Maps using `Super + Shift + S`. Google Contacts is available through the app launcher (`Super + Space`).

## YouTube

[YouTube](https://youtube.com/) is Google's video platform.

You can start YouTube using `Super + Shift + Y`.

## Zoom

[Zoom](https://zoom.us/) is a video meeting service. Cuore wraps Zoom's web client, and Zoom meeting links will open straight into it.

You start Zoom using the application launcher (`Super + Space`).

## Discord

[Discord](https://discord.com/) is a chat service where many gaming and open source communities meet.

You start Discord using the application launcher (`Super + Space`).
