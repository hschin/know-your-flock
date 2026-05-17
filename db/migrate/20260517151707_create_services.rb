class CreateServices < ActiveRecord::Migration[8.1]
  def change
    create_table :services do |t|
      t.references :organisation, null: false, foreign_key: true
      t.string :name
      t.date :service_date
      t.text :notes

      t.timestamps
    end
  end
end
