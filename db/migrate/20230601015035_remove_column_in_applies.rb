class RemoveColumnInApplies < ActiveRecord::Migration[7.0]
  def change
    remove_column :applies, :job_id
    remove_column :applies, :user_id
  end
end
