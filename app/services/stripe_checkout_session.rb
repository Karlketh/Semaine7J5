# Service PORO : crée une session Stripe Checkout pour payer un événement.
#
# Usage :
#   session = StripeCheckoutSession.new(event: @event, user: current_user,
#                                       success_url: ..., cancel_url: ...).perform
#   redirect_to session.url, allow_other_host: true
class StripeCheckoutSession
  def initialize(event:, user:, success_url:, cancel_url:)
    @event       = event
    @user        = user
    @success_url = success_url
    @cancel_url  = cancel_url
  end

  def perform
    Stripe::Checkout::Session.create(
      mode: "payment",
      customer_email: @user.email,
      line_items: [{
        quantity: 1,
        price_data: {
          currency: "eur",
          unit_amount: (@event.price * 100), # Stripe veut des centimes
          product_data: {
            name: @event.title,
            description: "Inscription à l'événement « #{@event.title} »"
          }
        }
      }],
      success_url: "#{@success_url}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url:  @cancel_url,
      metadata: {
        event_id: @event.id,
        user_id:  @user.id
      }
    )
  end
end
