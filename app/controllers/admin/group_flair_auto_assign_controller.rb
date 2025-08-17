class Admin::GroupFlairAutoAssignController < Admin::AdminController
  def bulk_assign
    return render_json_error(I18n.t('group_flair_auto_assign.plugin_disabled')) unless SiteSetting.group_flair_auto_assign_enabled
    
    begin
      # Get configured groups
      configured_group_names = SiteSetting.group_flair_auto_assign_groups.split('|').map(&:strip)
      
      # Validate that all configured groups exist
      existing_groups = Group.where(name: configured_group_names)
      missing_groups = configured_group_names - existing_groups.pluck(:name)
      
      if missing_groups.any?
        return render_json_error(I18n.t('group_flair_auto_assign.invalid_groups', groups: missing_groups.join(', ')))
      end
      
      processed_count = 0
      
      existing_groups.each do |group|
        # Get all users in this group
        group.users.find_each do |user|
          # Set primary group if user doesn't have one or if override is enabled
          if user.primary_group_id.nil? || SiteSetting.group_flair_auto_assign_override_existing
            user.update!(primary_group_id: group.id)
            processed_count += 1
            Rails.logger.info "Group Flair Auto-Assign Bulk: Set primary group '#{group.name}' for user '#{user.username}'"
          end
        end
      end
      
      if processed_count > 0
        render json: { 
          success: true, 
          message: I18n.t('group_flair_auto_assign.bulk_assign_success', count: processed_count),
          processed_count: processed_count
        }
      else
        render json: { 
          success: true, 
          message: I18n.t('group_flair_auto_assign.no_users_processed'),
          processed_count: 0
        }
      end
      
    rescue => e
      Rails.logger.error "Group Flair Auto-Assign Bulk Assignment Error: #{e.message}"
      render_json_error(I18n.t('group_flair_auto_assign.bulk_assign_error', error: e.message))
    end
  end
  
  private
  
  def render_json_error(message)
    render json: { success: false, message: message }, status: 422
  end
end
