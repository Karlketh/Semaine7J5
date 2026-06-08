# Branche Devise sur la table users existante.
# email et encrypted_password sont déjà créés par la migration de J1,
# on n'ajoute donc QUE les colonnes Devise manquantes.
class AddDeviseToUsers < ActiveRecord::Migration[8.1]
  def change
    change_table :users do |t|
      ## Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Rememberable
      t.datetime :remember_created_at
    end

    add_index :users, :reset_password_token, unique: true
  end
end
