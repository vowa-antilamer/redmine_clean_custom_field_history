module CleanCustomFieldHistoryPatch
  extend ActiveSupport::Concern

  included do
    after_commit :enqueue_clean_custom_field_history_for_issue
  end

  private

  def enqueue_clean_custom_field_history_for_issue
    issue = journalized
    return unless issue.is_a?(Issue)

    fields_to_clean = Setting.plugin_clean_custom_field_history['fields_to_clean'] || []
    return if fields_to_clean.empty?

    fields_to_clean.each do |field_id|
      CleanCustomFieldHistoryJob.perform_later(issue.id, field_id.to_i)
    end
  end
end
