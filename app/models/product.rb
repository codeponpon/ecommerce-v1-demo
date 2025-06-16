# app/models/product.rb
class Product < ApplicationRecord
  has_many :inventory_items, dependent: :destroy
  has_many :order_items, dependent: :destroy
  
  monetize :price_cents
  
  validates :name, presence: true
  validates :price_cents, presence: true, numericality: { greater_than: 0 }
  
  def available_quantity
    inventory_items.available.sum(:quantity)
  end
  
  def reserved_quantity
    inventory_items.soft_reserved.sum(:quantity) + 
    inventory_items.hard_reserved.sum(:quantity)
  end
end