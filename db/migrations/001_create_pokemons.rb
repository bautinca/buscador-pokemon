# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:pokemons) do
      String :name, primary_key: true
      Integer :number, null: false
      String :image_url
      Integer :height_dm, null: false
      Integer :weight_hg, null: false
      Integer :base_experience
      column :types, :jsonb, null: false
      column :abilities, :jsonb, null: false
      column :stats, :jsonb, null: false
      column :moves, :jsonb, null: false
      column :species, :jsonb, null: false
      column :discovered_at, :timestamptz, null: false, default: Sequel::CURRENT_TIMESTAMP
    end
  end
end
