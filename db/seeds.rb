require "zip"
require "csv"
require "net/ftp"
require "unicode_utils"
City.delete_all
Job.delete_all
Industry.delete_all
ftp = Net::FTP.new
ftp.connect(ENV["FTP_HOST"], ENV["FTP_PORT"])
ftp.login(ENV["FTP_USER"], ENV["FTP_PASSWORD"])
ftp.get("jobs.zip", "jobs.zip")
ftp.close
job_list = []
city_list = []
orthers_city = ["16", "Xã Xuân Giao", "Khác"]
industry_list = []
cities = Country[:VN].subdivision_names_with_codes("vi")
cities.each do |city|
  city_list << City.new(name: city[0].gsub(/(Thành phố |Tỉnh )/, ""), slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(city[0].gsub(/(Thành phố |Tỉnh )/, "").gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/[-\s]+/, "_")))
end
orthers_city.each { |city|
  city_list << City.new(name: city.gsub(/(Thành phố |Tỉnh )/, ""), slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(city.gsub(/(Thành phố |Tỉnh )/, "").gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/[-\s]+/, "_")))
}
# IMPORT DATA CITY
City.import city_list, :on_duplicate_key_ignore
Zip::File.open("jobs.zip") do |file|
  file.each do |item|
    if File.extname(item.name) == ".csv"
      csv_data = item.get_input_stream.read
      csv_data.force_encoding("ISO-8859-1")
      csv_data.encode!("UTF-8", "UTF-8", :invalid => :replace)
      csv_objects = CSV.parse(csv_data, headers: true).map(&:to_hash)
      csv_objects.each_with_index do |row, index|
        industry_list << Industry.new(name: row["category"], slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(row["category"].gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/\/|\,|\s|\-/, "_")))
      end
    end
  end
end
# IMPORT DATA INDUSTRY
Industry.import industry_list, :on_duplicate_key_ignore
# IMPORT DATA JOBS
Zip::File.open("jobs.zip") do |file|
  file.each do |item|
    if File.extname(item.name) == ".csv"
      csv_data = item.get_input_stream.read
      csv_data.force_encoding("ISO-8859-1")
      csv_data.encode!("UTF-8", "UTF-8", :invalid => :replace)
      csv_objects = CSV.parse(csv_data, headers: true).map(&:to_hash)
      csv_objects.each_with_index do |row, index|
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
          city_id: City.find_by(name: row["work place"].gsub(/[\[\]"]/, "")).nil? ? 0 : City.find_by(name: row["work place"].gsub(/[\[\]"]/, "")).id,
          company_province: row["company province"],
        )
      end
    end
  end
end
Job.import job_list, :on_duplicate_key_ignore
Job.reindex
# IMPORT COUNT JOB FOR CITY AND INDUSTRY
city_list = City.all.where.not(name: "Khac")
industry_list = Industry.all.where.not(name: "Khac")
result_city = {}
result_industry = {}
city_list.each do |city|
  jobs_in_city = Job.search do
    text = city.name.to_s
    fulltext "\"#{text}\"" do
      fields(:name, :work_name, :requirement, :benefit, :description, :company_province)
    end
  end
  result_city[city.id] = jobs_in_city.total
end

industry_list.each do |industry|
  jobs_in_industry = Job.search do
    text = industry.name.to_s
    fulltext "\"#{text}\"" do
      fields(:industry_name, :name, :requirement, :benefit, :description)
    end
  end
  result_industry[industry.id] = jobs_in_industry.total
end
result_city.each do |key, value|
  City.where(id: key).update(count_job: value)
end
result_industry.each do |key, value|
  Industry.where(id: key).update(count_job: value)
end
count_industry_other = Job.search do
  fulltext '"Khác"' do
    fields(:industry_name)
  end
end
count_city_other = Job.search do
  fulltext '"Khác"' do
    fields(:work_name)
  end
end
Industry.where(name: "Khac").update(count_job: count_industry_other.total)
City.where(name: "Khac").update(count_job: count_city_other.total)
# IMPORT DATA WITH LOCAL FILE

# CSV.foreach("/home/tantt/Documents/jobs.csv", headers: true) do |row|
#   industry_list << Industry.new(name: row["category"], slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(row["category"].gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/\/|\,|\s|\-/, "_")))
# end
# Industry.import industry_list, :on_duplicate_key_ignore
# ids = Industry.select("MIN(id) as id").group(:name).collect(&:id)
# Industry.where("id NOT IN (?)", ids).destroy_all

# CSV.foreach("/home/tantt/Documents/jobs.csv", headers: true) do |row|
#   job_list << Job.new(
#     benefit: row["benefit"],
#     company_address: row["company address"],
#     company_district: row["company district"],
#     company_id: row["company id"],
#     company_name: row["company name"],
#     description: row["description"],
#     level: row["level"],
#     name: row["name"],
#     requirement: row["requirement"],
#     salary: row["salary"],
#     type_job: row["type"],
#     contact_email: row["contact email"],
#     contact_name: row["contact name"],
#     contact_phone: row["contact phone"],
#     # work_place: row["work place"].gsub(/[\[\]"]/,''),
#     industry_id: Industry.find_by(name: row["category"]).id,
#     city_id: City.find_by(name: row["work place"].gsub(/[\[\]"]/, "")).nil? ? 0 : City.find_by(name: row["work place"].gsub(/[\[\]"]/, "")).id,
#     company_province: row["company province"],
#   )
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
#     fulltext "\"#{text}\"" do
#       fields(:name, :work_name, :requirement, :benefit, :description, :company_province)
#     end
#   end
#   result_city[city.id] = jobs_in_city.total
# end

# industry_list.each do |industry|
#   jobs_in_industry = Job.search do
#     text = industry.name.to_s
#     fulltext "\"#{text}\"" do
#       fields(:industry_name, :name, :requirement, :benefit, :description)
#     end
#   end
#   result_industry[industry.id] = jobs_in_industry.total
# end

# result_city.each do |key, value|
#   City.where(id: key).update(count_job: value)
# end
# result_industry.each do |key, value|
#   Industry.where(id: key).update(count_job: value)
# end
