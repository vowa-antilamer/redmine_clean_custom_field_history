class CleanCustomFieldHistoryJob < ActiveJob::Base
  queue_as :default

  def perform(issue_id, custom_field_id)
    issue = Issue.find_by(id: issue_id)
    unless issue
      Rails.logger.warn "[CleanCustomFieldHistory] Issue #{issue_id} not found, skipping."
      return
    end

    journal_details = JournalDetail
      .joins(:journal)
      .where(property: 'cf', prop_key: custom_field_id.to_s)
      .where('journals.journalized_id = ?', issue.id)
      .order('journals.created_on DESC')

    if journal_details.empty?
      Rails.logger.info "[CleanCustomFieldHistory] No journal details for cf #{custom_field_id} in issue #{issue_id}"
      return
    end

    last_journal_id = journal_details.first.id
    removed_count = journal_details.where.not(id: last_journal_id).delete_all

    Rails.logger.info "[CleanCustomFieldHistory] Issue #{issue_id}: removed #{removed_count} old entries for cf #{custom_field_id}"
  rescue => e
    Rails.logger.error "[CleanCustomFieldHistory] Failed for issue #{issue_id}: #{e.message}\n#{e.backtrace.join("\n")}"
  end
end
