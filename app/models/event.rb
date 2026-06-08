class Event < ApplicationRecord
  # L'utilisateur qui a créé l'événement
  belongs_to :admin, class_name: "User"

  # Participations à cet événement
  has_many :attendances, dependent: :destroy
  has_many :participants, through: :attendances, source: :user

  # --- Validation par l'administrateur du site ---
  # validated == nil   => en attente
  # validated == true  => publié
  # validated == false => refusé
  scope :validated_only, -> { where(validated: true) }
  scope :pending,        -> { where(validated: nil) }
  scope :rejected,       -> { where(validated: false) }

  def pending?
    validated.nil?
  end

  def approved?
    validated == true
  end

  def rejected?
    validated == false
  end

  def validation_status
    return "En attente" if pending?
    return "Publié"     if approved?
    "Refusé"
  end

  # Image de couverture de l'événement (Active Storage)
  has_one_attached :cover_image

  validates :start_date,
            presence: true

  validates :duration,
            presence: true,
            numericality: { only_integer: true, greater_than: 0 }

  validates :title,
            presence: true,
            length: { minimum: 5, maximum: 140 }

  validates :description,
            presence: true,
            length: { minimum: 20, maximum: 1000 }

  # Bonus J3 : on autorise les événements gratuits (price = 0)
  validates :price,
            presence: true,
            numericality: { only_integer: true,
                            greater_than_or_equal_to: 0,
                            less_than_or_equal_to: 1000 }

  validates :location, presence: true

  validate :start_date_cannot_be_in_the_past
  validate :duration_must_be_multiple_of_five
  validate :cover_image_content_type
  validate :cover_image_size

  # Variante pour la card index (400x250)
  def cover_thumbnail
    return nil unless cover_image.attached?
    cover_image.variant(resize_to_fill: [400, 250]).processed
  end

  # Variante pour la show (1200x500)
  def cover_banner
    return nil unless cover_image.attached?
    cover_image.variant(resize_to_fill: [1200, 500]).processed
  end

  # Méthode d'instance : date de fin = date de début + durée en minutes
  def end_date
    return nil if start_date.blank? || duration.blank?
    start_date + duration.minutes
  end

  # Bonus : un événement gratuit n'a pas besoin de Stripe
  def free?
    price.to_i.zero?
  end

  def joinable_by?(user)
    return false if user.nil?
    return false if user == admin
    !participants.include?(user)
  end

  private

  def start_date_cannot_be_in_the_past
    return if start_date.blank?
    errors.add(:start_date, "ne peut pas être dans le passé") if start_date < Time.current
  end

  def duration_must_be_multiple_of_five
    return if duration.blank?
    errors.add(:duration, "doit être un multiple de 5") unless (duration % 5).zero?
  end

  def cover_image_content_type
    return unless cover_image.attached?
    return if cover_image.content_type.in?(%w[image/png image/jpeg image/jpg image/webp])

    errors.add(:cover_image, "doit être un PNG, JPG ou WEBP")
  end

  def cover_image_size
    return unless cover_image.attached?
    return if cover_image.byte_size <= 5.megabytes

    errors.add(:cover_image, "doit faire moins de 5 Mo")
  end
end
