module ImagesHelper
  # Affiche l'avatar de l'user, ou un placeholder avec l'initiale.
  def user_avatar(user, size: :sm)
    css = "ef-avatar #{size == :lg ? "ef-avatar-lg" : ""}"

    if user&.avatar&.attached?
      image_tag user.avatar_thumbnail, class: css, alt: user.first_name
    else
      letter = (user&.first_name.presence || user&.email.to_s).first.to_s.upcase
      content_tag :div, letter,
                  class: "#{css} ef-avatar-placeholder",
                  style: ("font-size: 2.4rem;" if size == :lg)
    end
  end

  # Affiche l'image de couverture d'un event ou un dégradé fallback.
  def event_cover(event, variant: :thumb)
    css = variant == :banner ? "ef-event-banner" : "ef-event-cover"

    if event.cover_image.attached?
      img = variant == :banner ? event.cover_banner : event.cover_thumbnail
      image_tag img, class: css, alt: event.title
    else
      content_tag :div, "",
                  class: "#{css} bg-gradient",
                  style: "background: linear-gradient(135deg, #2c7be5, #1f2d3d);"
    end
  end
end
