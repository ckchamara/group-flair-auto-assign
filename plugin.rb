# name: group-flair-auto-assign
# about: Automatically sets the primary group for users when they are added to specific groups
# version: 1.0.0
# authors: Discourse Plugin Developer
# url: https://github.com/discourse/group-flair-auto-assign
# required_version: 2.7.0

enabled_site_setting :group_flair_auto_assign_enabled

register_asset "stylesheets/group-flair-auto-assign.scss"

# Add admin route for plugin settings
add_admin_route 'group_flair_auto_assign.title', 'group-flair-auto-assign'

# Define the admin route
Discourse::Application.routes.append do
  get '/admin/plugins/group-flair-auto-assign' => 'admin/plugins#index', constraints: StaffConstraint.new
  post '/admin/plugins/group-flair-auto-assign/bulk-assign' => 'admin/group_flair_auto_assign#bulk_assign', constraints: StaffConstraint.new
end

after_initialize do
  # Load plugin files
  require_dependency File.expand_path('../app/controllers/admin/group_flair_auto_assign_controller.rb', __FILE__)
  
  # Hook into group membership changes
  DiscourseEvent.on(:user_added_to_group) do |user, group|
    next unless SiteSetting.group_flair_auto_assign_enabled
    
    # Get the list of configured groups from site settings
    configured_groups = SiteSetting.group_flair_auto_assign_groups.split('|').map(&:strip)
    
    # Check if the group is in our configured list
    if configured_groups.include?(group.name)
      # Set this group as the user's primary group if they don't already have one
      # or if the setting allows overriding existing primary groups
      if user.primary_group_id.nil? || SiteSetting.group_flair_auto_assign_override_existing
        user.update!(primary_group_id: group.id)
        Rails.logger.info "Group Flair Auto-Assign: Set primary group '#{group.name}' for user '#{user.username}'"
      end
    end
  end
  
  # Hook into group membership removal to potentially clear primary group
  DiscourseEvent.on(:user_removed_from_group) do |user, group|
    next unless SiteSetting.group_flair_auto_assign_enabled
    next unless SiteSetting.group_flair_auto_assign_remove_on_leave
    
    # If the user's primary group is the one they're being removed from, clear it
    if user.primary_group_id == group.id
      configured_groups = SiteSetting.group_flair_auto_assign_groups.split('|').map(&:strip)
      
      if configured_groups.include?(group.name)
        user.update!(primary_group_id: nil)
        Rails.logger.info "Group Flair Auto-Assign: Cleared primary group '#{group.name}' for user '#{user.username}'"
      end
    end
  end
end
