class CreateInventoryItems < ActiveRecord::Migration[8.0]
  def change
    create_table :inventory_items do |t|
      t.references :product, null: false, foreign_key: true
      t.integer :quantity
      t.string :status
      t.references :order_item, null: false, foreign_key: true

      t.timestamps
    end
  end
end
