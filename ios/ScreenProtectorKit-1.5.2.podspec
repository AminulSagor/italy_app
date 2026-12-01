Pod::Spec.new do |s|
  s.name = 'ScreenProtectorKit'
  s.version = '1.5.2'
  s.summary = 'Safe Data Leakage via Application Background Screenshot and Prevent Screenshot for iOS.'
  s.homepage = 'https://github.com/prongbang/ScreenProtectorKit'
  s.license = 'MIT'
  s.author = 'prongbang'
  s.source = {
    :git => 'https://github.com/prongbang/ScreenProtectorKit.git',
    :tag => '1.5.2',
  }
  s.social_media_url = 'https://github.com/prongbang'
  s.platform = :ios, '12.0'
  # The 1.5.2 sources advertise Swift 6 support upstream but are not strict-
  # concurrency safe. Compile this iOS-only pod in its supported Swift 5.9 mode.
  s.swift_version = '5.9'
  s.module_name = 'ScreenProtectorKit'
  s.source_files = 'Sources', 'Sources/**/*.{h,m,swift}'
  s.vendored_frameworks = 'Frameworks/ScreenPreventerKit.xcframework'
end
