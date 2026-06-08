class Admin::DashboardController < Admin::BaseController
  def index
    @users_count            = User.count
    @events_count           = Event.count
    @pending_count          = Event.pending.count
    @validated_count        = Event.validated_only.count
    @rejected_count         = Event.rejected.count
    @attendances_count      = Attendance.count
    @recent_pending_events  = Event.pending.order(created_at: :desc).limit(5)
    @recent_users           = User.order(created_at: :desc).limit(5)
  end
end
