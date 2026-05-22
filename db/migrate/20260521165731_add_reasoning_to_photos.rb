class AddReasoningToPhotos < ActiveRecord::Migration[8.1]
  def change
    add_column :photos, :reasoning, :text
  end
end
