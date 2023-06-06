class RemoveAndAddToAdmin < ActiveRecord::Migration[7.0]
  def change
    remove_column :admins, :password
    add_column :admins, :password_digest, :string
  end
end
