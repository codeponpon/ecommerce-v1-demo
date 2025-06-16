# app/services/payment_service.rb
class PaymentService
  class PaymentError < StandardError; end
  
  def self.charge(amount:, source:)
    new.charge(amount: amount, source: source)
  end
  
  def self.refund(payment_id)
    new.refund(payment_id)
  end
  
  def charge(amount:, source:)
    # Simulate Stripe integration
    begin
      charge = Stripe::Charge.create(
        amount: amount,
        currency: 'usd',
        source: source,
        description: 'E-commerce purchase'
      )
      
      OpenStruct.new(
        success?: true,
        payment_id: charge.id,
        error_message: nil
      )
    rescue Stripe::CardError => e
      OpenStruct.new(
        success?: false,
        payment_id: nil,
        error_message: e.message
      )
    end
  end
  
  def refund(payment_id)
    Stripe::Refund.create(charge: payment_id)
  end
end