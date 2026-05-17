class CreateVisionProviderConfigs < ActiveRecord::Migration[8.1]
  def change
    create_table :vision_provider_configs do |t|
      t.references :organisation, null: false, foreign_key: true
      t.integer :provider
      t.string :encrypted_api_key
      t.string :encrypted_api_key_iv
      t.string :model_name
      t.string :endpoint_url
      t.boolean :active

      t.timestamps
    end
  end
end
