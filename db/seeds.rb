require "zip"
require "csv"
require "net/ftp"
require "unicode_utils"

ActiveRecord::Base.connection.execute("TRUNCATE TABLE jobs")
job_list = []
city_list = []
orthers_city = { "16": "Hà Nội", "Xã Xuân Giao": "Lào Cai" }
industry_list = []
cities = Country[:VN].subdivision_names_with_codes("vi")
cities.each do |city|
  city_list << City.new(name: city[0].gsub(/(Thành phố |Tỉnh )/, ""), slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(city[0].gsub(/(Thành phố |Tỉnh )/, "").gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/[-\s]+/, "_")))
end
city_list << City.new(name: "Khác", slug: "khac", id: 0)
City.import city_list, on_duplicate_key_ignore: true

# IMPORT DATA WITH LOCAL FILE

CSV.foreach("/home/tantt/Documents/jobs.csv", headers: true) do |row|
  industry_list << Industry.new(name: row["category"], slug: UnicodeUtils.downcase(UnicodeUtils.nfkd(row["category"].gsub("Đ", "D").gsub("đ", "d")).gsub(/[^\x00-\x7F]/, "").gsub(/\/|\,|\s|\-/, "_")))
end
Industry.import industry_list, on_duplicate_key_ignore: true
city_list = City.pluck(:name, :id).to_h
industry_list = Industry.pluck(:name, :id).to_h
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
    industry_id: industry_list[row["category"]],
    city_id: city_list[translate].nil? ? 0 : city_list[translate],
    company_province: row["company province"],
  )
end
# Job.import job_list, on_duplicate_key_update: [:benefit, :company_address, :company_district,
#                                                :company_id, :company_name, :description, :level,
#                                                :name, :requirement, :salary, :type_job, :contact_email,
#                                                :contact_name, :contact_phone, :industry_id, :city_id, :company_province]
Job.import job_list, on_duplicate_key_ignore: true
Job.reindex

cities = City.all.each do |city|
  jobs_in_city = Job.search do
    text = city.name
    if text == "Khác"
      fulltext "\"#{text}\"" do
        fields(:work_name, :company_province)
      end
    else
      keywords "\"#{text}\""
    end
  end
  city.count_job = jobs_in_city.total
end

industries = Industry.all.each do |industry|
  jobs_in_industry = Job.search do
    text = industry.name.to_s
    if text == "Khác"
      fulltext "\"#{text}\"" do
        fields(:industry_name)
      end
    else
      fulltext "\"#{text}\""
    end
  end
  industry.count_job = jobs_in_industry.total
end

City.import cities, on_duplicate_key_update: [:count_job]
Industry.import industries, on_duplicate_key_update: [:count_job]
