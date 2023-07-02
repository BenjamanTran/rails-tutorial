class Apply < ApplicationRecord
  belongs_to :job
  belongs_to :user

  validates :full_name, length: { maximum: 200 }, presence: true
  validates :email, presence: true
  validates :cv, presence: true
  validate :unique_job_id_within_user_id_and_time
  validate :user_not_register_done

  private

  def unique_job_id_within_user_id_and_time
    three_months_ago = 3.months.ago
    return unless Apply.exists?(job_id: job_id, user_id: user_id)

    errors.add(:job_id, 'has already been taken within the scope of user_id') unless Apply.where(job_id: job_id, user_id: user_id).where(
'created_at > ?', three_months_ago
).count.zero?
  end

  def user_not_register_done
    return unless user.full_name == 'update_later'

    errors.add(:base, "Cannot apply if full_name is 'update_later'")
  end
end
