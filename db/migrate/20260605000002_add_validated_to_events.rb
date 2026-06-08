class AddValidatedToEvents < ActiveRecord::Migration[8.1]
  def change
    # nil  = en attente de validation
    # true = validé (visible publiquement)
    # false = refusé
    add_column :events, :validated, :boolean, default: nil
    add_index  :events, :validated
  end
end
