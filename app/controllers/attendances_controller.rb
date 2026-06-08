class AttendancesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event, except: []
  before_action :ensure_can_join,    only: [:new, :create]
  before_action :ensure_admin,       only: [:index]

  # GET /events/:event_id/attendances
  # Liste des participants — réservée à l'admin de l'événement.
  def index
    @attendances = @event.attendances.includes(:user)
  end

  # GET /events/:event_id/attendances/new
  # Page d'inscription : pour un event gratuit on a juste un bouton "Confirmer".
  # Pour un event payant on redirige vers Stripe Checkout.
  def new
    if @event.free?
      # Pas de paiement nécessaire : rendre la view avec bouton de confirmation
      @attendance = @event.attendances.build
    else
      session = StripeCheckoutSession.new(
        event:       @event,
        user:        current_user,
        success_url: checkout_success_url(event_id: @event.id),
        cancel_url:  checkout_cancel_url(event_id: @event.id)
      ).perform

      redirect_to session.url, allow_other_host: true, status: :see_other
    end
  end

  # POST /events/:event_id/attendances
  # Utilisé uniquement pour les événements GRATUITS.
  def create
    if @event.free?
      attendance = @event.attendances.create(
        user: current_user,
        stripe_customer_id: "free_#{SecureRandom.hex(6)}"
      )
      if attendance.persisted?
        flash[:notice] = "Tu participes maintenant à « #{@event.title} » !"
      else
        flash[:alert] = "Impossible de t'inscrire : #{attendance.errors.full_messages.to_sentence}"
      end
      redirect_to event_path(@event)
    else
      # Sécurité : on ne crée pas de participation payante via POST direct.
      redirect_to new_event_attendance_path(@event)
    end
  end

  # GET /checkout/success/:event_id?session_id=cs_xxx
  # Stripe redirige ici après un paiement réussi.
  def success
    @event = Event.find(params[:event_id])
    stripe_session = Stripe::Checkout::Session.retrieve(params[:session_id])

    if stripe_session.payment_status == "paid"
      # Crée la participation seulement si elle n'existe pas déjà (idempotence)
      attendance = @event.attendances.find_or_create_by(user: current_user) do |a|
        a.stripe_customer_id = stripe_session.customer.presence ||
                                stripe_session.customer_details&.email ||
                                stripe_session.id
      end

      if attendance.persisted?
        flash[:notice] = "Paiement validé ! Tu participes à « #{@event.title} »."
      else
        flash[:alert] = "Erreur lors de la création de la participation."
      end
    else
      flash[:alert] = "Le paiement n'a pas pu être validé."
    end

    redirect_to event_path(@event)
  rescue Stripe::StripeError => e
    flash[:alert] = "Erreur Stripe : #{e.message}"
    redirect_to event_path(@event)
  end

  # GET /checkout/cancel/:event_id
  # Stripe redirige ici si l'utilisateur annule.
  def cancel
    @event = Event.find(params[:event_id])
    flash[:alert] = "Paiement annulé. Tu n'as pas été inscrit à l'événement."
    redirect_to event_path(@event)
  end

  private

  def set_event
    return if params[:event_id].blank? && params[:id].blank?
    @event = Event.find(params[:event_id] || params[:id])
  end

  def ensure_can_join
    return if @event.joinable_by?(current_user)

    flash[:alert] = "Tu ne peux pas rejoindre cet événement."
    redirect_to event_path(@event)
  end

  def ensure_admin
    return if @event.admin == current_user

    flash[:alert] = "Seul le créateur peut voir la liste des invités."
    redirect_to event_path(@event)
  end
end
