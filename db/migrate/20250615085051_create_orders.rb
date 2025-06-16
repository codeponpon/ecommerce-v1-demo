class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status
      t.integer :total_cents
      t.datetime :confirmed_at
      t.string :payment_id
      t.string :payment_token

      t.timestamps
    end
  end
end
