class CreateFacturas < ActiveRecord::Migration[8.0]
  def change
    create_table :facturas do |t|
      t.integer :cliente_id, null: false
      t.string :numero_factura, null: false
      t.datetime :fecha_emision, null: false
      t.decimal :monto, precision: 12, scale: 2, null: false
      t.string :estado, null: false, default: 'PENDIENTE'
      t.text :descripcion

      t.timestamps
    end

    add_index :facturas, :numero_factura, unique: true
    add_index :facturas, :cliente_id
    add_index :facturas, :fecha_emision
    add_index :facturas, :estado
  end
end
