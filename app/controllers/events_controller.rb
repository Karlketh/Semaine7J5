class EventsController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_event,          only: [:show, :edit, :update, :destroy]
  before_action :authorize_admin!,   only: [:edit, :update, :destroy]

  def index
    # Seuls les événements validés sont visibles publiquement
    @events = Event.validated_only.order(start_date: :asc)
  end

  def show
    # Bloque l'accès aux événements en attente / refusés
    # sauf pour le créateur ou un admin du site.
    unless @event.approved? || @event.admin == current_user || current_user&.administrator?
      flash[:alert] = "Cet événement n'est pas encore validé."
      redirect_to root_path
    end
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    @event.admin = current_user

    if @event.save
      flash[:notice] = "Ton événement « #{@event.title} » a été créé et est en attente de validation par l'équipe."
      redirect_to event_path(@event)
    else
      flash.now[:alert] = "Impossible de créer l'événement."
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @event.update(event_params)
      flash[:notice] = "Événement mis à jour."
      redirect_to event_path(@event)
    else
      flash.now[:alert] = "Impossible de mettre à jour l'événement."
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @event.destroy
    flash[:notice] = "Événement supprimé."
    redirect_to root_path
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def authorize_admin!
    return if @event.admin == current_user

    flash[:alert] = "Tu n'es pas autorisé à modifier cet événement."
    redirect_to event_path(@event)
  end

  def event_params
    params.require(:event).permit(
      :start_date, :duration, :title, :description, :price, :location, :cover_image
    )
  end
end
