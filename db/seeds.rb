# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end


# In rails console
user = User.create!(email: 'demo@example.com')
product = Product.create!(name: 'Demo Product', price_cents: 1000)

# Create inventory
10.times { product.inventory_items.create!(quantity: 1) }

# Create order (before payment)
order = user.orders.create!(status: 'cart')
order.order_items.create!(product: product, quantity: 3, unit_price_cents: 1000)

puts "Order created with ID: #{order.id}"
puts "Order status: #{order.status}"
puts "Inventory reserved: #{product.inventory_items.soft_reserved.count}"