import Controller from "@ember/controller";
import { action } from "@ember/object";
import { tracked } from "@glimmer/tracking";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";

export default class AdminPluginsGroupFlairAutoAssignController extends Controller {
  @tracked bulkAssignInProgress = false;
  @tracked lastBulkAssignResult = null;
  @tracked configuredGroups = [];

  init() {
    super.init(...arguments);
    this.loadConfiguredGroups();
  }

  loadConfiguredGroups() {
    const groupNames = this.siteSettings.group_flair_auto_assign_groups
      .split('|')
      .map(name => name.trim())
      .filter(name => name.length > 0);

    // Fetch group information
    if (groupNames.length > 0) {
      ajax('/groups.json', {
        data: { 
          filter: groupNames.join(','),
          include_everyone: false
        }
      }).then(result => {
        const existingGroups = result.groups || [];
        
        this.configuredGroups = groupNames.map(name => {
          const group = existingGroups.find(g => g.name === name);
          return {
            name: name,
            exists: !!group,
            user_count: group ? group.user_count : 0
          };
        });
      }).catch(error => {
        console.error('Failed to load group information:', error);
        this.configuredGroups = groupNames.map(name => ({
          name: name,
          exists: false,
          user_count: 0
        }));
      });
    } else {
      this.configuredGroups = [];
    }
  }

  @action
  performBulkAssign() {
    if (!this.siteSettings.group_flair_auto_assign_enabled) {
      return;
    }

    this.bulkAssignInProgress = true;
    this.lastBulkAssignResult = null;

    ajax('/admin/plugins/group-flair-auto-assign/bulk-assign', {
      type: 'POST'
    }).then(result => {
      this.lastBulkAssignResult = result;
      // Reload group information to get updated counts
      this.loadConfiguredGroups();
    }).catch(error => {
      popupAjaxError(error);
      this.lastBulkAssignResult = {
        success: false,
        message: error.jqXHR?.responseJSON?.message || 'An error occurred'
      };
    }).finally(() => {
      this.bulkAssignInProgress = false;
    });
  }
}
