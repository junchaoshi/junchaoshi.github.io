require 'yaml'

site = File.expand_path('../_site', __dir__)

def assert(condition, message)
  raise message unless condition
end

%w[index research team publications repositories photos contact news cv].each do |page|
  english = page == 'index' ? 'index.html' : "#{page}/index.html"
  chinese = page == 'index' ? 'zh/index.html' : "zh/#{page}/index.html"
  assert File.file?(File.join(site, english)), "missing #{english}"
  assert File.file?(File.join(site, chinese)), "missing #{chinese}"
end

home = File.read(File.join(site, 'zh/index.html'), encoding: 'UTF-8')
assert home.include?('<html lang="zh-CN">'), 'Chinese lang attribute is missing'
assert home.include?('hreflang="en"'), 'English alternate link is missing'
assert home.include?('>工具</a>'), 'Chinese navigation must use 工具'
assert home.include?('>相册</a>'), 'Chinese navigation must include 相册'
assert !home.include?('>软件</a>'), 'Chinese navigation must not use 软件'
assert home.index('>工具</a>') < home.index('>相册</a>') && home.index('>相册</a>') < home.index('>联系我们</a>'), '相册 must appear between 工具 and 联系我们'

members = Dir.glob(File.join(site, 'zh/members/*/index.html'))
assert members.length == 13, "expected 13 Chinese member pages, found #{members.length}"

xiang = File.read(File.join(site, 'members/XiangLi/index.html'), encoding: 'UTF-8')
assert xiang.include?('Xiang Li'), 'English profile must display Xiang Li'

current_year = Time.now.year
recent_years = (current_year - 4)..current_year
Dir.glob(File.join(site, '{members,zh/members}/*/index.html')).each do |profile|
  html = File.read(profile, encoding: 'UTF-8')
  years = html.scan(/<div class="periodical">(.*?)<\/div>/m).flatten.map { |citation| citation[/\d{4}\s*\z/].to_i }
  assert years.all? { |year| recent_years.cover?(year) }, "#{profile} lists a publication outside #{recent_years}"
end

albums = YAML.safe_load_file(File.join(__dir__, '../_data/photo_albums.yml'))
%w[photos zh/photos].each do |gallery|
  index = File.read(File.join(site, gallery, 'index.html'), encoding: 'UTF-8')
  albums.each do |album|
    id = album.fetch('id')
    assert index.include?("/#{gallery}/#{id}/"), "missing link to #{gallery}/#{id}"
    assert File.file?(File.join(site, album.fetch('cover'))), "missing cover for #{id}"

    html = File.read(File.join(site, gallery, id, 'index.html'), encoding: 'UTF-8')
    events = album.fetch('events')
    assert html.scan('class="photo-grid"').length == events.length, "wrong event count for #{gallery}/#{id}"
    photos = events.flat_map { |event| event.fetch('photos') }
    assert html.scan('data-photo-src=').length == photos.length, "wrong photo count for #{gallery}/#{id}"
    assert !html.include?('data-zoomable'), "album #{id} must not zoom the square thumbnail"

    photos.each do |photo|
      path = photo.fetch('path')
      thumbnail = photo.fetch('thumbnail', path)
      assert File.file?(File.join(site, path)), "missing image #{path}"
      assert File.file?(File.join(site, thumbnail)), "missing thumbnail #{thumbnail}"
      assert html.include?("data-photo-src=\"/#{path}\""), "missing full-frame image #{path}"
      assert html.include?(" src=\"/#{thumbnail}\""), "missing preview #{thumbnail}"
    end
  end
end

puts 'Bilingual site checks passed.'
