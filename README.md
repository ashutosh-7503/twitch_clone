# Twitch Clone - Flutter Live Streaming App

A **Twitch-inspired live streaming app** built with **Flutter** and **Agora RTC**, allowing users to **broadcast**, **watch live streams**, and **chat in real-time**.

![app_screenshots](twitch_clone.png)

---

## Features

- **Live Broadcasting**: Broadcasters can start live streams using their camera.
- **Audience View**: Watchers can join live streams and view the broadcaster’s camera or screen share.
- **Real-time Chat**: Integrated chat system for interaction during streams.
- **Dynamic Token System**: Secure RTC token generation via a backend server.
- **Cross-platform**: Works on Android and iOS devices.
- **User Authentication**: Simple user authentication system (can be extended with Firebase/Supabase).

---

## Screenshots



---

## Tech Stack

- **Frontend**: Flutter, Provider for state management
- **Backend**: Node.js server for Agora token generation
- **Live Streaming & RTC**: Agora SDK
- **HTTP Requests**: `http` package
- **Permissions**: `permission_handler`
- **Database**: Firebase / Firestore (optional for chat, viewers count)
- **Real-time Updates**: Provider + Streams

---
