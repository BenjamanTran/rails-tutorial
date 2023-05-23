class AddUnique < ActiveRecord::Migration[7.0]
  def change
    add_index :industries, :name, unique: true
    add_index :cities, :name, unique: true
  end
end
