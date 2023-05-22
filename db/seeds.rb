require "zip"
require "csv"
require "net/ftp"
require "unicode_utils"

ActiveRecord::Base.connection.execute('TRUNCATE TABLE cities')
ActiveRecord::Base.connection.execute('TRUNCATE TABLE jobs')
ActiveRecord::Base.connection.execute('TRUNCATE TABLE industries')

job_list = []
city_list = []
orthers_city = { "16": "Hà Nội", "Xã Xuân Giao": "Lào Cai" }
industry_list = []
cities = Country[:VN].subdivision_names_with_codes("vi")
cities.each do |city|
  city_list << City.new(name: city[0].gsub(/(Thành phố |Tỉnh )/, ""), slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(city[0].gsub(/(Thành phố |Tỉnh )/, "").gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/[-\s]+/, "_")))
end
city_list << City.new(name: "Khác", slug: "khac", id: 0)
City.import city_list, :on_duplicate_key_ignore
# import file in server
# ftp = Net::FTP.new
# ftp.connect(ENV["FTP_HOST"], ENV["FTP_PORT"])
# ftp.login(ENV["FTP_USER"], ENV["FTP_PASSWORD"])
# ftp.get("jobs.zip", "jobs.zip")
# ftp.close
# Zip::File.open("jobs.zip") do |file|
#   file.each do |item|
#     if File.extname(item.name) == ".csv"
#       csv_data = item.get_input_stream.read
#       csv_data.force_encoding("ISO-8859-1")
#       csv_data.encode!("UTF-8", "UTF-8", :invalid => :replace)
#       csv_objects = CSV.parse(csv_data, headers: true).map(&:to_hash)
#       csv_objects.each_with_index do |row, index|
#         industry_list << Industry.new(name: row["category"], slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(row["category"].gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/\/|\,|\s|\-/, "_")))
#       end
#     end
#   end
# end
# IMPORT DATA INDUSTRY
# Industry.import industry_list, :on_duplicate_key_ignore
# IMPORT DATA JOBS
# Zip::File.open("jobs.zip") do |file|
#   file.each do |item|
#     if File.extname(item.name) == ".csv"
#       csv_data = item.get_input_stream.read
#       csv_data.force_encoding("ISO-8859-1")
#       csv_data.encode!("UTF-8", "UTF-8", :invalid => :replace)
#       csv_objects = CSV.parse(csv_data, headers: true).map(&:to_hash)
#       csv_objects.each_with_index do |row, index|
#         translate = String.new
#         if orthers_city.include?(row["work place"].gsub(/[\[\]"]/, ""))
#           translate=orthers_city[row["work place"].gsub(/[\[\]"]/, "")]
#         else
#           translate=row["work place"].gsub(/[\[\]"]/, "")
#         end
#         job_list << Job.new(
#           benefit: row["benefit"],
#           company_address: row["company address"],
#           company_district: row["company district"],
#           company_id: row["company id"],
#           company_name: row["company name"],
#           description: row["description"],
#           level: row["level"],
#           name: row["name"],
#           requirement: row["requirement"],
#           salary: row["salary"],
#           type_job: row["type"],
#           contact_email: row["contact email"],
#           contact_name: row["contact name"],
#           contact_phone: row["contact phone"],
#           industry_id: Industry.find_by(name: row["category"]).id,
#           city_id: City.find_by(name: translate).nil? ? 0 : City.find_by(name: translate).id,
#           company_province: row["company province"],
#         )
#       end
#     end
#   end
# end
# Job.import job_list, :on_duplicate_key_ignore
# Job.reindex
# city_list = City.all
# industry_list = Industry.all
# result_city = {}
# result_industry = {}
# city_list.each do |city|
#   jobs_in_city = Job.search do
#     text = city.name.to_s
#     if text == "Khác"
#       fulltext "\"#{text}\"" do
#         fields(:work_name, :company_province)
#       end
#     else
#       fulltext "\"#{text}\"" do
#         fields(:name, :work_name, :requirement, :benefit, :description, :company_province)
#       end
#     end
#   end
#   result_city[city.id] = jobs_in_city.total
# end

# industry_list.each do |industry|
#   jobs_in_industry = Job.search do
#     text = industry.name.to_s
#     if text == "Khác"
#       fulltext "\"#{text}\"" do
#         fields(:industry_name)
#       end
#     else
#       fulltext "\"#{text}\"" do
#         fields(:industry_name, :name, :requirement, :benefit, :description)
#       end
#     end
    
#   end
#   result_industry[industry.id] = jobs_in_industry.total
# end

# cities_update = []
# result_city.each do |id_city, total|
# 	city = City.find(id_city)
#     if city.present?
#     	city.count_job = total
#       cities_update << city
#     end
# end
# City.import cities_update, on_duplicate_key_update: [:total_job]

# industries_update = []
# result_industry.each do |id_industry,total|
# 	industry = Industry.find(id_industry)
#     if industry.present?
#     	industry.count_job = total
#       industries_update << industry
#     end
# end
# Industry.import industries_update, on_duplicate_key_update: [:count_job]


# IMPORT DATA WITH LOCAL FILE

CSV.foreach("/home/tantt/Documents/jobs.csv", headers: true) do |row|
  industry_list << Industry.new(name: row["category"], slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(row["category"].gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/\/|\,|\s|\-/, "_")))
end
Industry.import industry_list, :on_duplicate_key_ignore
ids = Industry.select("MIN(id) as id").group(:name).collect(&:id)
Industry.where("id NOT IN (?)", ids).destroy_all

CSV.foreach("/home/tantt/Documents/jobs.csv", headers: true) do |row|
  translate = String.new
  if orthers_city.include?(row["work place"].gsub(/[\[\]"]/, ""))
    translate = orthers_city[row["work place"].gsub(/[\[\]"]/, "")]
  else
    translate = row["work place"].gsub(/[\[\]"]/, "")
  end
  job_list << Job.new(
    benefit: row["benefit"],
    company_address: row["company address"],
    company_district: row["company district"],
    company_id: row["company id"],
    company_name: row["company name"],
    description: row["description"],
    level: row["level"],
    name: row["name"],
    requirement: row["requirement"],
    salary: row["salary"],
    type_job: row["type"],
    contact_email: row["contact email"],
    contact_name: row["contact name"],
    contact_phone: row["contact phone"],
    # work_place: row["work place"].gsub(/[\[\]"]/,''),
    industry_id: Industry.find_by(name: row["category"]).id,
    city_id: City.find_by(name: translate).nil? ? 0 : City.find_by(name: translate).id,
    company_province: row["company province"],
  )
end
Job.import job_list, :on_duplicate_key_ignore
Job.reindex

city_list = City.all
industry_list = Industry.all
result_city = {}
result_industry = {}
city_list.each do |city|
  jobs_in_city = Job.search do
    text = city.name.to_s
    if text == "Khác"
      fulltext "\"#{text}\"" do
        fields(:work_name, :company_province)
      end
    else
      keywords "\"#{text}\"" 
    end
  end
  result_city[city.id] = jobs_in_city.total
end

industry_list.each do |industry|
  jobs_in_industry = Job.search do
    text = industry.name.to_s
    if text == "Khác"
      fulltext "\"#{text}\"" do
        fields(:industry_name)
      end
    else
      fulltext "\"#{text}\"" do
        fields(:industry_name, :name, :requirement, :benefit, :description)
      end
    end
    
  end
  result_industry[industry.id] = jobs_in_industry.total
end

cities_update = []
result_city.each do |id_city, total|
	city = City.find(id_city)
    if city.present?
    	city.count_job = total
      cities_update << city
    end
end
City.import cities_update, on_duplicate_key_update: [:count_job]

industries_update = []
result_industry.each do |id_industry,total|
	industry = Industry.find(id_industry)
    if industry.present?
    	industry.count_job = total
      industries_update << industry
    end
end
Industry.import industries_update, on_duplicate_key_update: [:count_job]