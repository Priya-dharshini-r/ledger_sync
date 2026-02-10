class AuditService
  def self.log(user:, record:, action:, metadata: {})
    Rails.logger.info(
      "[AUDIT] action=#{action} user_id=#{user.id} " \
      "record=#{record.class}(#{record.id}) metadata=#{metadata}"
    )
  end
end