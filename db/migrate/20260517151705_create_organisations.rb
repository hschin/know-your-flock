class CreateOrganisations < ActiveRecord::Migration[8.1]
  def change
    create_table :organisations do |t|
      t.string :name, null: false
      t.string :subdomain

      t.timestamps
    end
    add_index :organisations, :subdomain, unique: true
  end
end
