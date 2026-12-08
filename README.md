# Practice Diary

Personal Android app (Flutter) for recording short daily practice videos, finding them on a calendar and comparing progress over weeks. Everything stays on the phone.

## Status

- [x] 1. Skeleton: drift DB (skills, clips), Riverpod, go_router
- [x] 2. Calendar home (month swipe, skill dots) and day view (clip list, delete, jump 1/4 weeks back)
- [ ] 3. Import from gallery, storage in Movies/PracticeDiary, thumbnails, trimmed playback
- [ ] 4. Trimmer
- [ ] 5. Recorder with countdown
- [ ] 6. Settings (skills, resolution, storage size)

Debug builds have an "Add demo data" item in the calendar's menu to fill the last 10 weeks with fake clips.

## Develop

```bash
flutter pub get
dart run build_runner build   # after changing lib/data/db.dart
flutter test
flutter run
```
