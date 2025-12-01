#!/usr/bin/env ruby
require 'xcodeproj'

puts "🔧 Adding MapKitViewController.swift to Xcode project..."

# Open the Xcode project
project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find the Runner target
runner_target = project.targets.find { |t| t.name == 'Runner' }
unless runner_target
  puts "❌ Error: Could not find Runner target"
  exit 1
end

# Find the Runner group (folder in Xcode)
runner_group = project.main_group.find_subpath('Runner', true)
unless runner_group
  puts "❌ Error: Could not find Runner group"
  exit 1
end

# Check if the file already exists in the project
file_name = 'MapKitViewController.swift'
existing_file = runner_group.files.find { |f| f.display_name == file_name }

if existing_file
  puts "⚠️  File already exists in project structure"
  
  # Check if it's in the build phase
  build_files = runner_target.source_build_phase.files
  is_in_build = build_files.any? { |bf| bf.file_ref == existing_file }
  
  if is_in_build
    puts "✅ File is already properly configured!"
    puts "🤔 If you're still getting errors, try:"
    puts "   1. Clean: flutter clean"
    puts "   2. Open Xcode: open ios/Runner.xcworkspace"
    puts "   3. Product → Clean Build Folder (⌘⇧K)"
    puts "   4. Product → Build (⌘B)"
  else
    puts "➕ Adding file to build phase..."
    runner_target.source_build_phase.add_file_reference(existing_file)
    project.save
    puts "✅ File added to build phase!"
  end
else
  puts "➕ Adding new file reference..."
  
  # Create file reference
  file_ref = runner_group.new_file(file_name)
  
  # Add to build phase (compile sources)
  runner_target.source_build_phase.add_file_reference(file_ref)
  
  # Save the project
  project.save
  
  puts "✅ Successfully added MapKitViewController.swift to Xcode project!"
end

puts ""
puts "📝 Next steps:"
puts "   1. Run: flutter clean"
puts "   2. Run: cd ios && pod install && cd .."
puts "   3. Run: flutter build ios --no-codesign"
puts ""

