# Lesson content implementation

The Flutter client includes a structured, in-app lesson experience for three sample courses:

- English A1: 16 lessons across 5 units, covering introductions, everyday sentences, family/home/food/shopping, daily routines, time, weather, and clothes.
- Grammar basics: 10 lessons across 3 units, including articles, future with will, and place prepositions.
- Conversation: 9 lessons across 3 units, including phone calls, polite requests for help, and arranging meetings.

The current sample catalogue therefore contains 35 lessons in total. The English A1 extension adds practical vocabulary for everyday situations, including shopping, routines, weather, and clothing; it remains original sample learning content, not a licensed or accredited curriculum.

Each lesson includes a learning objective, key points, a worked example, and a multiple-choice knowledge check. Learners receive answer feedback, can retry an incorrect answer, and can mark a lesson complete after selecting the correct answer. Course screens show unit groupings and completion progress.

## Progress storage

- Completed lesson identifiers are stored locally with `SharedPreferences`, scoped by course ID.
- Progress is restored when the learner reopens a course.
- The dashboard reads the same saved values and refreshes after the learner returns from a course.
- Storage is device-local. It is not linked to a user account and does not synchronize between devices.
- If local preferences are unavailable, the lesson experience remains usable for the current session, but persistence cannot be guaranteed.

## Current scope and limitations

- Lesson content is authored sample material intended to make the learning flow functional; it is not a complete accredited curriculum or a substitute for licensed course materials.
- Video/audio playback, downloadable resources, instructor tools, authentication, and server-managed course administration are not included in this milestone.
- The course catalogue is local Flutter data. A future backend milestone should migrate the catalogue and learner progress to a repository/API layer with access controls.

## Verification

Flutter widget tests cover dashboard rendering, navigation, search, opening a course, displaying lesson content, quiz feedback/retry, lesson completion, and saved progress reflected in the dashboard.
