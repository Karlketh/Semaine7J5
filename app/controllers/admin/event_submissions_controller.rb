# Resource "fictive" — pas de model EventSubmission, on travaille directement
# sur Event mais en filtrant sur les événements en attente.
class Admin::EventSubmissionsController < Admin::BaseController
  before_action :set_event, only: [:show, :edit, :update]

  # Liste des événements en attente de validation
  def index
    @events = Event.pending.order(created_at: :asc)
  end

  def show
  end

  def edit
  end

  # Le formulaire d'édition envoie un decision = "approve" ou "reject".
  def update
    case params[:decision]
    when "approve"
      @event.update!(validated: true)
      EventMailer.approved_email(@event).deliver_now
      flash[:notice] = "Événement « #{@event.title} » publié et créateur notifié."
    when "reject"
      @event.update!(validated: false)
      EventMailer.rejected_email(@event).deliver_now
      flash[:notice] = "Événement « #{@event.title} » refusé et créateur notifié."
    else
      flash[:alert] = "Décision invalide."
      redirect_to edit_admin_event_submission_path(@event) and return
    end

    redirect_to admin_event_submissions_path
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end
end
