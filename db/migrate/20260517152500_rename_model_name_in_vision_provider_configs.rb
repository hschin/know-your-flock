class RenameModelNameInVisionProviderConfigs < ActiveRecord::Migration[8.1]
  def change
    rename_column :vision_provider_configs, :model_name, :vision_model_name
  end
end
