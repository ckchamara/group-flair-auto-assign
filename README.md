# Group Flair Auto-Assign Plugin for Discourse

This plugin automatically sets the primary group for users when they are added to specific groups, allowing for automatic flair assignment in Discourse.

## Features

- **Automatic Primary Group Assignment**: When users are added to configured groups, their primary group is automatically set to enable flair display
- **Configurable Group List**: Admins can specify which groups should trigger automatic primary group assignment
- **Bulk Assignment Tool**: Process all existing members of configured groups with a single button click
- **Admin Interface**: Easy-to-use admin panel for configuration and bulk operations
- **Flexible Settings**: Options to override existing primary groups and remove primary groups when users leave

## Installation

1. Clone or download this plugin to your Discourse `plugins` directory:
   ```bash
   cd /var/discourse/plugins
   git clone https://github.com/discourse/group-flair-auto-assign.git
   ```

2. Rebuild your Discourse container:
   ```bash
   cd /var/discourse
   ./launcher rebuild app
   ```

3. Enable the plugin in your admin settings at `/admin/site_settings/category/plugins`

## Configuration

### Site Settings

Navigate to **Admin > Settings > Plugins** and configure:

- **group_flair_auto_assign_enabled**: Enable/disable the plugin
- **group_flair_auto_assign_groups**: Pipe-separated list of group names (e.g., `unverified_users|verified_students|premium_members`)
- **group_flair_auto_assign_override_existing**: Whether to override existing primary groups
- **group_flair_auto_assign_remove_on_leave**: Whether to remove primary group when user leaves the configured group

### Admin Interface

Access the plugin's admin interface at **Admin > Plugins > Group Flair Auto-Assign** to:

- View current plugin status and configuration
- See configured groups and their member counts
- Perform bulk assignment for existing group members
- Access quick links to modify settings

## Usage

### Automatic Assignment

Once configured, the plugin automatically:

1. Monitors when users are added to configured groups
2. Sets the group as the user's primary group (enabling flair display)
3. Optionally removes primary group when users leave configured groups

### Bulk Assignment

Use the "Assign Primary Group to All Members" button in the admin interface to:

- Process all existing members of configured groups
- Set primary groups for users who don't have one
- Optionally override existing primary group assignments

## How It Works

The plugin uses Discourse's event system to listen for group membership changes:

- `user_added_to_group`: Triggered when a user joins a group
- `user_removed_from_group`: Triggered when a user leaves a group

When these events occur for configured groups, the plugin automatically manages the user's primary group setting.

## Troubleshooting

### Button Not Appearing

If the "Assign Primary Group to All Members" button is not visible:

1. Ensure the plugin is enabled in **Admin > Settings > Plugins**
2. Check that `group_flair_auto_assign_enabled` is set to `true`
3. Verify that you have configured at least one group in `group_flair_auto_assign_groups`
4. Make sure you're accessing the admin interface at `/admin/plugins/group-flair-auto-assign`
5. Clear your browser cache and restart Discourse if needed

### Button Not Working

If the button appears but doesn't work:

1. Check the browser console for JavaScript errors
2. Verify the configured groups exist in your Discourse instance
3. Check the Discourse logs for any server-side errors
4. Ensure you have admin privileges

### Groups Not Found

If you see "Group does not exist" errors:

1. Verify the group names are spelled correctly in the settings
2. Ensure the groups exist in **Admin > Groups**
3. Use exact group names (case-sensitive)
4. Separate multiple group names with the pipe character `|`

## Requirements

- Discourse 2.7.0 or higher
- Admin access to configure plugin settings

## Support

For issues, feature requests, or contributions, please visit the plugin's repository or contact your Discourse administrator.

## License

This plugin is released under the same license as Discourse.
