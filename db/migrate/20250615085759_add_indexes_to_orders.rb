class AddIndexesToOrders < ActiveRecord::Migration[7.0]
  def change
    add_index :orders, [:user_id, :status]
    add_index :orders, :status
  end
end