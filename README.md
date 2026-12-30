# CarNote

Track vehicle maintenance and look up dashboard warning lights in one Flutter app. Save your car’s details, check service items such as engine oil and timing belts, and see what a warning light means.

![CarNote maintenance and dashboard screens](https://github.com/umrhsn/CarNote/assets/55505500/5ab13079-1b3a-40e1-a232-eed88e7732c4)

## How it works

- **Flutter and Dart** power the mobile interface.
- **BLoC** manages state and **Hive** stores data locally.
- **GetIt** provides dependency injection across the app’s architecture.

## Run locally

Install Flutter and start an emulator or connect a device. From a terminal, run the following commands.

```sh
git clone https://github.com/umrhsn/CarNote.git
cd CarNote
flutter pub get
flutter run
```

See [pubspec.yaml](pubspec.yaml) for dependencies and SDK constraints.

## Planned improvements

- Add tests for maintenance use cases.
- Provide default data for car models.

## Acknowledgements
- This project was inspired by my friend [Ahmed Yehia](https://www.linkedin.com/in/ahmed-yehia-63b2661a5/), a certified SAP Consultant.
- This project used clean architecture based on [this tutorial](https://www.udemy.com/course/clean-architecture-in-flutter-arabic).


## Contact
Created by [Omar Hasan](https://www.linkedin.com/in/umrhsn/) - feel free to contact me!
