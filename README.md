# Flutter Todo List Application

## 1. Project Overview

The Flutter Todo List Application is a simple and modern task management application developed using Flutter and Dart.

It allows users to organize daily activities, track task completion, and manage their tasks through a clean and interactive interface.

The application contains two main screens:
- Todo Dashboard
- Add/Edit Task Screen

## 2. Features

- Create new tasks
- Edit existing tasks
- Delete tasks
- Undo task deletion
- Mark tasks as completed or incomplete
- Automatically calculate task completion progress
- Display daily progress using a progress bar
- Light and Dark theme switching
- Two-screen navigation
- Animated task list
- Save tasks locally using SharedPreferences
- Responsive Material Design interface

## 3. Technologies Used

- Flutter
- Dart
- Material Design 3
- SharedPreferences
- Navigator
- StatefulWidget
- setState()

## 4. Application Screens

### Dashboard Screen

The Dashboard provides:
- Greeting section
- Remaining task count
- Daily progress card
- Task list
- Task completion checkboxes
- Edit and Delete options
- Add Task button
- Theme toggle

### Add/Edit Task Screen

The Task Details screen provides:
- Task title input
- Task description input
- Save or Update button
- Cancel navigation

## 5. Installation

### Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

### Navigate to the Project

```bash
cd todo_app
```

### Install Dependencies

```bash
flutter pub get
```

### Run the Application

```bash
flutter run
```

### Run in Chrome

```bash
flutter run -d chrome
```

## 6. Local Storage

The application uses SharedPreferences to store task information locally.

Tasks include:
- Title
- Description
- Completion status

This allows task information to remain available after refreshing or restarting the application in the same browser environment.

## 7. State Management

The application uses Flutter's StatefulWidget and setState() for basic state management.

The UI updates when:
- A task is added
- A task is edited
- A task is deleted
- A task is marked complete
- A deleted task is restored

## 8. AI Usage Statement

AI tools were used as learning and development assistance for code explanations, debugging guidance, application structure, and implementation suggestions.

The developer reviewed, integrated, tested, and modified the code while learning Flutter and Dart concepts.

AI was used as a supporting tool rather than a replacement for understanding the application's implementation.

## 9. Developer

Thomas Kiflu

## 10. Project Purpose

This project was developed as a Flutter practical assignment to demonstrate mobile application development concepts, including UI design, navigation, state management, animations, and theme configuration.