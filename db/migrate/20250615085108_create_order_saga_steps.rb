class CreateOrderSagaSteps < ActiveRecord::Migration[8.0]
  def change
    create_table :order_saga_steps do |t|
      t.references :order, null: false, foreign_key: true
      t.string :step_name
      t.string :status
      t.jsonb :step_data

      t.timestamps
    end
  end
end
