
# GigTask

GigTask is a simple task management app built using Flutter and Firebase. The main idea behind this project is to help users manage their daily tasks in one place, keep track of deadlines, and stay organized.

The app allows users to create an account, log in, add tasks, update them, and track their progress.

## Features

- User registration and login using Firebase Authentication.
- Add new tasks with a title and description.
- Set a due date for each task.
- Choose task priority: Low, Medium, or High.
- Edit and delete existing tasks.
- Mark tasks as completed or incomplete.
- Filter tasks based on priority and completion status.
- Tasks are displayed according to their due dates.
- Each user can access their own tasks.

## Technologies Used

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- BLoC for state management
- Material Design

## Project Structure

The project is organized into different folders to keep the code easy to understand and maintain.

lib/
- blocs/ - Contains the BLoC files used for managing app state.
- models/ - Contains the task model.
- screens/ - Contains the app screens such as login, signup, and home.
- services/ - Contains Firebase authentication and task-related operations.
- utils/ - Contains common colors and other utility files.
- widget/ - Contains reusable UI components.
- main.dart - Entry point of the application.

## Firebase Setup

This project uses Firebase for authentication and storing task data.

Firebase Authentication is used for email and password login and registration.

Cloud Firestore stores each user's tasks separately under their user account.

To run the project with your own Firebase setup:

1. Create a Firebase project.
2. Enable Email/Password authentication.
3. Create a Cloud Firestore database.
4. Configure Firebase for your Flutter project using FlutterFire CLI.
5. Make sure the Firestore security rules allow users to access only their own tasks.

## Getting Started

To run this project on your system:

1. Clone the repository.

git clone https://github.com/Susmitv/Gig-Task

2. Open the project folder.

cd Gig-Task

3. Install the required packages.

flutter pub get

4. Make sure Firebase is properly configured.

5. Run the application.

flutter run

## Screenshots
![task completion](docs/1.jpeg)
![login and signup screen](docs/2.jpeg)
![Home screen](docs/3.jpeg)
![Task Creation screen](docs/4.jpeg)

## Purpose

This project was developed as part of a Flutter development assignment. It helped me understand Flutter UI development, Firebase integration, authentication, database operations, and state management using BLoC.

## Author

Developed as a Flutter project by Susmit Vaidya.
