class User < ApplicationRecord
  # Devise : authentification complète
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable

  # Photo de profil (Active Storage)
  has_one_attached :avatar

  # Événements administrés (créés) par cet utilisateur
  has_many :administrated_events,
           class_name: "Event",
           foreign_key: "admin_id",
           dependent: :destroy

  # Participations de cet utilisateur à des événements
  has_many :attendances, dependent: :destroy
  has_many :participated_events, through: :attendances, source: :event

  # Devise gère déjà la présence et l'unicité de l'email.
  validates :first_name, presence: true
  validates :last_name,  presence: true

  validate :avatar_content_type
  validate :avatar_size

  after_create :send_welcome_email

  # Variante carrée 200x200 pour l'affichage
  def avatar_thumbnail
    return nil unless avatar.attached?
    avatar.variant(resize_to_fill: [200, 200]).processed
  end

  # Alias plus lisible que `admin` (qui se confond avec admin d'event)
  def administrator?
    admin == true
  end

  private

  def send_welcome_email
    UserMailer.welcome_email(self).deliver_now
  end

  def avatar_content_type
    return unless avatar.attached?
    return if avatar.content_type.in?(%w[image/png image/jpeg image/jpg image/webp])

    errors.add(:avatar, "doit être un PNG, JPG ou WEBP")
  end

  def avatar_size
    return unless avatar.attached?
    return if avatar.byte_size <= 5.megabytes

    errors.add(:avatar, "doit faire moins de 5 Mo")
  end
end
