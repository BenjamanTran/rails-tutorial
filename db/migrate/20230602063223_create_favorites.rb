class CreateFavorites < ActiveRecord::Migration[7.0]
  def change
    create_table :favorites do |t|
      t.timestamps
    end
    add_reference :favorites, :job, index:true
    add_reference :favorites, :user, index:true
  end
end
