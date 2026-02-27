You are a senior Flutter engineer and product designer.

Build a production-ready Flutter application for Android + Windows called:
“SDCT Transcript GPA Calculator”.

Purpose:
This app is ONLY for transcript verification / correctness checking. It helps students/teachers enter transcript data (student info + courses) and calculates the correct GPA using the University of Swat / SDCT grading policy table. Then it generates an A4 PDF transcript-style document (UNOFFICIAL) that looks similar to an official transcript layout.

STRICT DISCLAIMER:
Every preview and PDF must clearly show:
“UNOFFICIAL / FOR VERIFICATION ONLY — NOT AN OFFICIAL TRANSCRIPT”
Also add a diagonal watermark “UNOFFICIAL”.

Platforms:
- Android
- Windows (desktop)

Tech Constraints:
- Flutter stable (latest)
- State management: Riverpod
- Local storage: Hive (preferred for speed) OR SQLite (sqflite). Choose ONE and implement cleanly.
- PDF: `pdf` + `printing`
- Share: `share_plus` (WhatsApp via system share sheet)
- File saving:
  - Android: save to Downloads or app documents (use path_provider + proper permissions / SAF if needed)
  - Windows: user selects folder (file_picker) then save there

Core Features

1) Grading Scale (Admin-like Management)
- Preload default grading scale EXACTLY as SDCT policy:
  - 85+ => 4.0 (A)
  - 84 => 3.9
  - 83 => 3.8
  - 82 => 3.7
  - 81 => 3.6
  - 80 => 3.5
  - 79 => 3.4
  - 78 => 3.4
  - 77 => 3.3
  - 76 => 3.3
  - 75 => 3.2
  - 74 => 3.2
  - 73 => 3.1
  - 72 => 3.0
  - 71 => 2.9
  - 70 => 2.8
  - 69 => 2.7
  - 68 => 2.6
  - 67 => 2.5
  - 66 => 2.5
  - 65 => 2.4
  - 64 => 2.4
  - 63 => 2.3
  - 62 => 2.2
  - 61 => 2.1
  - 60 => 2.0
  - 59 => 1.9
  - 58 => 1.8
  - 57 => 1.7
  - 56 => 1.6
  - 55 => 1.5
  - 54 => 1.4
  - 53 => 1.3
  - 52 => 1.2
  - 51 => 1.1
  - 50 => 1.0
  - 49 and below => 0.0 (F)
- Include special grade types:
  - I = Incomplete (excluded from GPA)
  - W = Withdraw (excluded from GPA)
  - P = Pass (excluded from GPA OR treated as NC; implement as excluded)
- Provide UI to edit scale rows (advanced users), plus:
  - “Reset to Default” button
  - “Lock Scale” toggle (optional) to prevent accidental edits

2) Subject Templates (Editable + Program-wise)
- Provide a “Subject Template Picker”:
  A) BS Computer Science (default list editable)
  B) BS English (default list editable)
  C) Custom Template (user-built)
- Each template contains:
  - Course Title (string)
  - Default Credit Hours (int)
  - Default GPA-inclusion flag (includeInGpa bool)
  - Optional tag: Core / General / NC
- Allow:
  - Add new subject, edit subject name, change CH, reorder, delete
  - Save template to local storage
  - Load template into a new transcript with one tap

3) Transcript Input Screen
Student fields (editable):
- Name, Father Name, Roll No, Registration No
- Program, Session, Semester Title (e.g., Semester-I Fall)
Fixed labels:
- University: “University of Swat, Khyber Pakhtunkhwa, Pakistan”
- Affiliated College: “Swat Degree College of Technology Kabal, Swat”

Courses list (dynamic):
- Course Title
- Credit Hours (CH)
- Marks % (0–100)
- Grade type dropdown: Normal / I / W / P
- Toggle: “Ignore in GPA (NC)” (when ON, do not include CH in GPA)
Auto-calc per row:
- Letter grade (A/B/C/D/F) for Normal only
- Grade point value (from grading table)
- GPxCH

Validation rules:
- Marks must be 0–100 for Normal
- CH must be > 0 for Normal included courses
- If I/W/P OR Ignore in GPA => excluded from GPA calculation
- If marks missing => block PDF generation and show error

GPA Calculation (MUST be correct):
- For each included course:
  GP = gradePointFromMarks(marks)
  Contribution = GP * CH
- GPA = Σ(GP*CH) / Σ(CH)
- Round GPA to 2 decimal places
- Show:
  - Included CH total
  - Σ grade points total
  - GPA (rounded)
Status:
- If GPA >= 2.00 => “Promoted”
- Else => “Review”
(Do not assume additional fail rules unless specified; keep simple and transparent)

4) Preview Screen (Transcript-like UI)
- Looks similar to official transcript layout:
  Header:
   University name
   Affiliated college
   Program + Session
   Title: “TRANSCRIPT (UNOFFICIAL)”
  Student info block
  Table:
   Course | CH | Marks% | Grade | Value(GP) | GPxCH
  Footer:
   Total Credit Hours (Included)
   Total Grade Points Σ(GPxCH)
   GPA
   Status
   Generated date/time
   Disclaimer line (big + clear)
- “Generate PDF” button

5) PDF Generation + Download + Share
- Generate a single-page A4 PDF matching preview
- Add diagonal watermark “UNOFFICIAL”
- Add disclaimer in footer
- Save flow:
  - Android: save to Downloads (or app documents if Downloads not possible)
  - Windows: prompt folder selection
- After saving:
  - Show file path and “Open” button (if possible)
- Share:
  - Share PDF via share_plus, user can select WhatsApp

6) History + Templates
- Save each generated transcript locally (metadata + JSON + file path)
- History screen:
  - Search by name / roll no / reg no
  - View / regenerate PDF
  - Duplicate transcript as template
  - Delete record
- Optional:
  - Export transcript JSON
  - Import transcript JSON

7) About / Developer Branding
Add an About screen:
- App name + version
- Purpose text: “Verification only, not official transcript”
- Developer:
  - “Developed by: Rashid Zada (Software Engineer)”
  - WhatsApp: 03470983567
  - Email: rashidzada6@gmail.com
- Buttons:
  - “Contact on WhatsApp” (open WhatsApp or share intent)
  - “Send Email” (mailto link)
(Do not store personal user data online; keep offline-only.)

UI/UX Requirements
- Material 3, clean and fast
- Responsive:
  - Windows: split view (left form, right preview)
  - Android: stepper (Info -> Courses -> Preview)
- Provide “Load Sample Data” for quick testing
- Provide “Quick Add from Template” for course list

Project Structure (must follow)
lib/
  main.dart
  app.dart
  core/
    constants/
    utils/
    theme/
  features/
    grading_scale/
    transcript/
    pdf/
    history/
    about/
    templates/
  models/
  services/
  storage/
  widgets/

Deliverables
1) Full Flutter source code.
2) README:
   - Setup
   - Build Android APK
   - Build Windows exe
   - Permissions notes (Android storage/sharing)
3) Unit test:
   - GPA calculation correctness
   - Exclusion rules correctness
   - Rounding correctness

Implementation Plan (do in this order)
A) Data models:
 - StudentInfo
 - CourseEntry
 - GradingScaleRow
 - SubjectTemplate
 - TranscriptRecord
B) GPA calculation service + tests
C) Storage service (Hive/SQLite) with repositories
D) UI screens (Android stepper + Windows split)
E) PDF generator service
F) Share + Save flows
G) History + Templates + About screens

Critical:
- Follow grading table EXACTLY.
- Exclusion rules for I/W/P/Ignore must be correct.
- Always show UNOFFICIAL disclaimers.
- Offline-first only; no server, no auth, no cloud.
Proceed to code now.