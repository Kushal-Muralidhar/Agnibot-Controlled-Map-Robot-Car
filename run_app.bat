@echo off
set FLUTTER_PATH="C:\Program Files\flutter\bin\flutter.bat"

%FLUTTER_PATH% clean
%FLUTTER_PATH% pub get
%FLUTTER_PATH% run -d chrome
