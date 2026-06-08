class Admin::BaseController < ApplicationController
  layout "admin"

  before_action :authenticate_user!
  before_action :ensure_admin!

  private

  def ensure_admin!
    return if current_user&.administrator?

    flash[:alert] = "Accès réservé aux administrateurs."
    redirect_to root_path
  end
end
