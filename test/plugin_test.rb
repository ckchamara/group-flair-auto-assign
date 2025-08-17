require 'rails_helper'

describe 'Group Flair Auto-Assign Plugin' do
  let(:user) { Fabricate(:user) }
  let(:group) { Fabricate(:group, name: 'test_group') }
  
  before do
    SiteSetting.group_flair_auto_assign_enabled = true
    SiteSetting.group_flair_auto_assign_groups = 'test_group'
  end

  describe 'automatic primary group assignment' do
    it 'sets primary group when user is added to configured group' do
      expect(user.primary_group_id).to be_nil
      
      group.add(user)
      DiscourseEvent.trigger(:user_added_to_group, user, group)
      
      user.reload
      expect(user.primary_group_id).to eq(group.id)
    end

    it 'does not set primary group when plugin is disabled' do
      SiteSetting.group_flair_auto_assign_enabled = false
      
      group.add(user)
      DiscourseEvent.trigger(:user_added_to_group, user, group)
      
      user.reload
      expect(user.primary_group_id).to be_nil
    end

    it 'does not set primary group for unconfigured groups' do
      other_group = Fabricate(:group, name: 'other_group')
      
      other_group.add(user)
      DiscourseEvent.trigger(:user_added_to_group, user, other_group)
      
      user.reload
      expect(user.primary_group_id).to be_nil
    end
  end

  describe 'primary group removal' do
    before do
      SiteSetting.group_flair_auto_assign_remove_on_leave = true
      user.update!(primary_group_id: group.id)
    end

    it 'removes primary group when user leaves configured group' do
      group.remove(user)
      DiscourseEvent.trigger(:user_removed_from_group, user, group)
      
      user.reload
      expect(user.primary_group_id).to be_nil
    end

    it 'does not remove primary group when setting is disabled' do
      SiteSetting.group_flair_auto_assign_remove_on_leave = false
      
      group.remove(user)
      DiscourseEvent.trigger(:user_removed_from_group, user, group)
      
      user.reload
      expect(user.primary_group_id).to eq(group.id)
    end
  end
end
