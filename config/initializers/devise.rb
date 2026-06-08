# frozen_string_literal: true

# Configuration minimale de Devise pour EventFreeka.
# La doc complète : https://github.com/heartcombo/devise

Devise.setup do |config|
  # Adresse d'envoi des emails Devise (reset password, etc.)
  config.mailer_sender = "no-reply@eventfreeka.fr"

  # ORM
  require "devise/orm/active_record"

  # Authentification : on accepte les requêtes sur la clef :email
  config.case_insensitive_keys = [:email]
  config.strip_whitespace_keys = [:email]

  # Sessions
  config.skip_session_storage = [:http_auth]

  # Cryptage
  config.stretches = Rails.env.test? ? 1 : 12

  # Reload routes when reloading classes in dev
  config.reload_routes = true

  # Validatable : longueur du mot de passe
  config.password_length = 6..128
  config.email_regexp = /\A[^@\s]+@[^@\s]+\z/

  # Reset password
  config.reset_password_within = 6.hours
  config.sign_out_via = :delete
end
