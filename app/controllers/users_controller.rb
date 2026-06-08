class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user
  before_action :authorize_self!

  def show
  end

  def edit
  end

  def update
    if @user.update(user_params)
      flash[:notice] = "Profil mis à jour."
      redirect_to user_path(@user)
    else
      flash.now[:alert] = "Impossible de mettre à jour le profil."
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  # Seul l'utilisateur lui-même peut accéder à sa page profil
  def authorize_self!
    return if @user == current_user

    flash[:alert] = "Tu n'as pas accès à ce profil."
    redirect_to root_path
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :description, :avatar)
  end
end
