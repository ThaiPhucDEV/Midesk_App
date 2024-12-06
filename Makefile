.PHONY: apk
apk:
	@fvm flutter build apk --release
	@cp ./build/app/outputs/flutter-apk/app-release.apk ../Build-Prod/MiCall-Release-Testing.apk

.PHONY: run-android
run-android:
	@fvm flutter run -d HYC6595TOJDATOHM

.PHONY: rarl
rarl:
	@fvm flutter run --release -d HYC6595TOJDATOHM

.PHONY: run-ios
run-ios:
	@fvm flutter run -d 00008101-001931110C83001E

.PHONY: rirl
rirl:
	@fvm flutter run --release -d 00008101-001931110C83001E

.PHONY: aab
aab:
	@fvm flutter build appbundle --release
	@cp ./android/app/release/app-release.aab ../Build-Prod/MiDesk-Release.aab
