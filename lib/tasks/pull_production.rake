namespace :db do
  desc "Copy data from the production Postgres database into the local SQLite dev database"
  task pull_production: :environment do
    raise "Only run this against development!" unless Rails.env.development?

    require "pg"
    production_url = ENV.fetch("PRODUCTION_DATABASE_URL")
    pg = PG.connect(production_url)

    tables_in_order = %w[
      active_storage_blobs
      admin_users
      carousel_images
      home_blocks
      merch_items
      releases
      shows
      videos
      active_admin_comments
      active_storage_attachments
      active_storage_variant_records
    ]

    connection = ActiveRecord::Base.connection
    connection.execute("PRAGMA foreign_keys = OFF")

    tables_in_order.each do |table|
      result = pg.exec("SELECT * FROM #{table}")
      columns = result.fields

      connection.execute("DELETE FROM #{table}")

      result.each do |row|
        values = columns.map { |col| connection.quote(row[col]) }
        connection.execute(
          "INSERT INTO #{table} (#{columns.join(', ')}) VALUES (#{values.join(', ')})"
        )
      end

      # keep sqlite's autoincrement counter in sync with the copied ids
      max_id = connection.select_value("SELECT MAX(id) FROM #{table}")
      if max_id
        connection.execute("UPDATE sqlite_sequence SET seq = #{max_id.to_i} WHERE name = #{connection.quote(table)}")
      end

      puts "Copied #{result.ntuples} rows into #{table}"
    end

    connection.execute("PRAGMA foreign_keys = ON")
    pg.close
    puts "Done."
  end
end
