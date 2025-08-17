# Test script for Group Flair Auto-Assign Plugin
# Run this in the Rails console to verify the plugin is working

puts "=== Group Flair Auto-Assign Plugin Test ==="

# Check if plugin is enabled
enabled = SiteSetting.group_flair_auto_assign_enabled
puts "Plugin enabled: #{enabled}"

if !enabled
  puts "❌ Plugin is disabled. Enable it in Admin > Settings > Plugins"
  exit
end

# Check configured groups
configured_groups = SiteSetting.group_flair_auto_assign_groups
puts "Configured groups: #{configured_groups}"

if configured_groups.blank?
  puts "❌ No groups configured. Set group_flair_auto_assign_groups in site settings"
  exit
end

# Validate groups exist
group_names = configured_groups.split('|').map(&:strip)
existing_groups = Group.where(name: group_names)
missing_groups = group_names - existing_groups.pluck(:name)

puts "Found groups: #{existing_groups.pluck(:name).join(', ')}"

if missing_groups.any?
  puts "❌ Missing groups: #{missing_groups.join(', ')}"
  puts "Create these groups in Admin > Groups"
else
  puts "✅ All configured groups exist"
end

# Check if there are users in the groups
total_users = 0
existing_groups.each do |group|
  user_count = group.users.count
  puts "Group '#{group.name}': #{user_count} users"
  total_users += user_count
end

if total_users == 0
  puts "⚠️  No users found in configured groups"
else
  puts "✅ Found #{total_users} total users in configured groups"
end

# Test the event hook (simulation)
puts "\n=== Testing Event Hook ==="
test_group = existing_groups.first
if test_group && test_group.users.any?
  test_user = test_group.users.first
  original_primary = test_user.primary_group_id
  
  puts "Testing with user '#{test_user.username}' in group '#{test_group.name}'"
  puts "Original primary group ID: #{original_primary}"
  
  # Simulate the event
  DiscourseEvent.trigger(:user_added_to_group, test_user, test_group)
  
  test_user.reload
  new_primary = test_user.primary_group_id
  puts "New primary group ID: #{new_primary}"
  
  if new_primary == test_group.id
    puts "✅ Event hook working correctly"
  else
    puts "❌ Event hook not working as expected"
  end
else
  puts "⚠️  Cannot test event hook - no users in groups"
end

puts "\n=== Test Complete ==="
