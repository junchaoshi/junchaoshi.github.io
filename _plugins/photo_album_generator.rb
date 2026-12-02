module Jekyll
  class PhotoAlbumPage < PageWithoutAFile
    def initialize(site, album, lang)
      chinese = lang == 'zh-CN'
      directory = [chinese ? 'zh/photos' : 'photos', album['id']].join('/')
      title = album.fetch('title')[lang] || album.fetch('title')['en']

      super(site, site.source, directory, 'index.html')
      self.content = "{% include photo_album.html %}"
      self.data = {
        'layout' => 'page',
        'title' => title,
        'description' => album['date'] || album['year'].to_s,
        'lang' => lang,
        'translation_key' => "photo-album-#{album['id']}",
        'alternate_url' => chinese ? "/photos/#{album['id']}/" : "/zh/photos/#{album['id']}/",
        'alternate_lang' => chinese ? 'en' : 'zh-CN',
        'album' => album
      }
    end
  end

  class PhotoAlbumGenerator < Generator
    safe true

    def generate(site)
      site.data.fetch('photo_albums', []).each do |album|
        %w[en zh-CN].each { |lang| site.pages << PhotoAlbumPage.new(site, album, lang) }
      end
    end
  end
end
