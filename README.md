##Matzel Hut

Matzel Hut is a mobile application developed using Flutter and Firebase. The application focuses on solving mathematical puzzles and riddles to improve logical thinking and problem-solving skills. Users can practice puzzles, participate in contests, and track their performance.

##Features

#User Features
Users can sign up and log in using email and password.
Users can practice math puzzles with multiple choice questions.
Users can participate in available contests.
Users can view their profile statistics including attempted puzzles, correct answers, accuracy and contest count.
Users can view About and Contact information from the app menu.

##Admin Features
Admin users can log in securely.
Admins can add new puzzles and disable existing puzzles.
Admins can create contests with custom start and end times.
Admins can choose the number of puzzles for a contest.

#Technology Used

Frontend: Flutter (Dart)
Backend: Firebase Authentication
Database: Cloud Firestore
IDE: Visual Studio Code
Version Control: Git and GitHub

##Database Structure

users
 └── uid
     ├── email
     ├── role
     ├── attemptedCount
     ├── correctCount
     ├── contestCount
     └── createdAt

puzzles
 └── puzzleId
     ├── question
     ├── options[4]
     ├── correctIndex
     └── createdAt

contests
 └── contestId
     ├── name
     ├── createdBy
     ├── startTime
     ├── endTime
     ├── durationMinutes
     ├── puzzleIds[]
     └── createdAt

contestRegistrations
 └── registrationId
     ├── contestId
     ├── uid
     └── registeredAt

contestResults
 └── resultId
     ├── contestId
     ├── uid
     ├── attempted
     ├── correct
     └── submittedAt


##How to Run the Project

Clone the project repository.
Open the project in Visual Studio Code.
Run flutter pub get to install dependencies.
Add the google-services.json file inside android/app.
Run the application using flutter run.

#Project Purpose

This project was developed as an academic project to demonstrate Flutter application development and Firebase integration. It includes role-based access control and real-time database usage.

#Contact

Developer: Nabid Hasan Omi
Email: nabid.hasan.omi@g.bracu.ac.bd