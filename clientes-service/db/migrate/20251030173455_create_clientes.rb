class CreateClientes < ActiveRecord::Migration[7.1]
  def change
    create_table :clientes do |t|
      t.string :nombre_razon_social
      t.string :identificacion
      t.string :correo
      t.text :direccion
      t.string :estado
      t.datetime :fecha_registro

      t.timestamps
    end
  end
end
