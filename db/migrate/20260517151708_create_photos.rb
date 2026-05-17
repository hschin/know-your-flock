class CreatePhotos < ActiveRecord::Migration[8.1]
  def change
    create_table :photos do |t|
      t.references :service, null: false, foreign_key: true
      t.integer :status
      t.integer :ai_count
      t.integer :manual_count
      t.float :accuracy_delta
      t.string :provider_used
      t.string :error_message

      t.timestamps
    end
  end
end
