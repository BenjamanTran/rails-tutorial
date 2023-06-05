class CreateHistories < ActiveRecord::Migration[7.0]
  def change
    create_table :histories do |t|
      t.timestamps
    end
    add_reference :histories, :job, index: true
    add_reference :histories, :user, index: true
  end
end
