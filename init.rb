require_relative 'lib/clean_custom_field_history_job'
require_relative 'lib/clean_custom_field_history_patch'

Redmine::Plugin.register :clean_custom_field_history do
  name 'Clean Custom Field History Plugin'
  author 'Terekhin Vladimir'
  description 'Очистка истории для выбранных пользовательских полей'
  version '0.1'
  url 'https://github.com/vowa-antilamer/redmine_clean_custom_field_history/'

  settings default: { 'fields_to_clean' => [] },
           partial: 'settings/clean_custom_field_history_settings'
end

Rails.application.config.after_initialize do
  unless Journal.included_modules.include?(CleanCustomFieldHistoryPatch)
    Journal.send(:include, CleanCustomFieldHistoryPatch)
  end
end
