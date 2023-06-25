require "nokogiri"
require "net/http"
require "uri"

base_url = "https://careerbuilder.vn/viec-lam/tat-ca-viec-lam-trang-"
page = 0
number_crawl_job = 176
job_links = {}
job_list = []
cities = City.all
industries = Industry.all
hash_city = {}
hash_industry = {}
cities.each { |city| hash_city[city.name.downcase] = city.id }
industries.each { |industry| hash_industry[industry.name.downcase] = industry.id }

while job_links.size <= number_crawl_job
  url = URI.parse("#{base_url}#{page + 1}-vi.html")
  page += 1

  begin
    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true
    request = Net::HTTP::Get.new(url.path)
    response = http.request(request)
    html = Nokogiri::HTML(response.body)

    job_listings = html.css(".job-item")
    job_listings.each do |listing|
      link = listing.css(".job_link").attr("href").value
      name = listing.css(".job_link").attr("title").value
      company_name = listing.css(".company-name").text
      salary = listing.css(".salary").text
      location = listing.css(".location ul li").first.text
      hash_city[location.downcase].nil? ? (id = 0) : (id = hash_city[location.downcase])
      job = Job.new(name: name, company_name: company_name, salary: salary, city_id: id)
      job_links[link] = job
      break if job_links.size == number_crawl_job
    end
  rescue StandardError => e
    puts "Error accessing #{url}: #{e.message}"
    next
  end

  break if job_links.size >= number_crawl_job
end

job_links.each do |link, job|
  url = URI.parse(link)

  begin
    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true
    request = Net::HTTP::Get.new(url.path)
    response = http.request(request)
    html = Nokogiri::HTML(response.body)

    job_listings = html.css(".job-detail-content")
    job_listings.each do |listing|
      benefit = listing.css(".welfare-list").text
      location_elements = listing.css(".map p a")
      locations = location_elements.map { |element| element.text.strip }
      industry_elements = listing.css('.detail-box strong:contains("Ngành nghề") + p a')
      industries_name = industry_elements.map { |element| element.text.strip }
      industries = industries_name.flatten.map! { |item| item.include?("/") ? item.split(" / ") : item }
      industries = industries.flatten
      type = listing.css('.detail-box strong:contains("Hình thức") + p').text.strip
      level = listing.css('.detail-box strong:contains("Cấp bậc") + p').text.strip
      requirement_element = listing.css(".detail-row")[2].to_s.concat(locations.to_s)
      description_element = listing.css(".detail-row.reset-bullet")[0]
      unless description_element.nil?
        description_element = description_element.to_s.concat(industries.to_s)
      end
      id = 27
      industries.each do |industry|
        if !hash_industry[industry.downcase].nil?
          id = hash_industry[industry.downcase]
          break
        end
      end

      job.benefit = benefit
      job.industry_id = id
      job.type_job = type
      job.level = level
      job.description = description_element
      job.requirement = requirement_element
      job_list << job
    end
  rescue StandardError => e
    puts "Error accessing #{url}: #{e.message}"
    next
  end
end

# Process the job_list as needed

Job.import job_list, :on_duplicate_key_ignore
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
p 'DONE CRAWL DATA FROM CAREERBUILDER.VN'