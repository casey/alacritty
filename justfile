bundle := 'target/release/osx/Alacritty.app'
icon-dir := 'target/icon'

icon:
  mkdir -p {{ icon-dir }}
  DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun actool extra/osx/alacritty.icon \
    --compile {{ icon-dir }} \
    --app-icon alacritty \
    --platform macosx \
    --target-device mac \
    --minimum-deployment-target 11.0 \
    --output-partial-info-plist {{ icon-dir }}/Info.plist \
    --output-format human-readable-text \
    --errors --warnings --notices

build: icon
  make app
  cp -fp {{ icon-dir }}/Assets.car {{ icon-dir }}/alacritty.icns {{ bundle }}/Contents/Resources
  plutil -replace CFBundleIconName -string alacritty {{ bundle }}/Contents/Info.plist
  codesign --force --deep --sign - {{ bundle }}

install: build
  rm -rf /Applications/Alacritty.app
  cp -fRp {{ bundle }} /Applications/Alacritty.app
  mkdir -p ~/.terminfo/61
  ln -sf /Applications/Alacritty.app/Contents/Resources/61/alacritty ~/.terminfo/61/alacritty
  ln -sf /Applications/Alacritty.app/Contents/Resources/61/alacritty-direct ~/.terminfo/61/alacritty-direct
