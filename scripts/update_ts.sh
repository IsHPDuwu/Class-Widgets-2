#!/bin/bash

cd ..

pyside2-lupdate $(find src/ -name "*.py" -o -name "*.qml") -ts assets/locales/en_US.ts
pyside2-lupdate $(find src/ -name "*.py" -o -name "*.qml") -ts assets/locales/zh_CN.ts
pyside2-lupdate $(find src/ -name "*.py" -o -name "*.qml") -ts assets/locales/zh_HK.ts
pyside2-lupdate $(find src/ -name "*.py" -o -name "*.qml") -ts assets/locales/ja_JP.ts

pyside2-lrelease assets/locales/en_US.ts
pyside2-lrelease assets/locales/zh_CN.ts
pyside2-lrelease assets/locales/zh_HK.ts
pyside2-lrelease assets/locales/ja_JP.ts
