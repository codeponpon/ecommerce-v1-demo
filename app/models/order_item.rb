# app/models/order_item.rb
class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product
  has_many :inventory_items
  
  monetize :unit_price_cents
  
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  
  def total_price_cents
    quantity * unit_price_cents
  end
end