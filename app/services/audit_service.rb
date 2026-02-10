class AuditService
  def self.log(user:, record:, action:, metadata: {})
    AuditLog.create!(
      user: user,
      auditable: record,
      action: action.to_s,
      metadata: metadata
    )
  end
end