# Lesson content implementation

The Flutter client now includes a structured, in-app lesson experience for the three sample courses:

- English A1: 8 lessons across 3 units.
- Grammar basics: 7 lessons across 3 units.
- Conversation: 6 lessons across 3 units.

Each lesson includes a learning objective, key points, a worked example, and a short multiple-choice knowledge check. A learner can retry after an incorrect answer and mark a lesson complete after selecting the correct answer. Course screens display unit groupings and session progress.

## Current scope and limitations

- Lesson content is authored sample material intended to make the learning flow functional; it is not a complete accredited curriculum or a substitute for licensed course materials.
- Completion state is held in the current in-memory screen session. It is not yet synchronized to an account or persisted to a backend.
- Video, audio playback, downloadable resources, instructor tools, authentication, and server-managed course administration are not included in this milestone.
- The course catalogue is local Flutter data. A future backend milestone should migrate the catalogue and learner progress to a repository/API layer with access controls.

## Verification

The Flutter widget tests cover dashboard rendering, navigation, search, opening a course, displaying lesson content, answering a quiz, and marking a lesson complete.
