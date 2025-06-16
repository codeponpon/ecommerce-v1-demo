# Important: Make order_item_id nullable in InventoryItem
class FixInventoryItemOrderItemReference < ActiveRecord::Migration[7.0]
  def change
    change_column_null :inventory_items, :order_item_id, true
  end
end