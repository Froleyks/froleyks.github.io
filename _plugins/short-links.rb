require 'bibtex'

# Generates /publications/<short>/ redirect pages for every bib entry with a
# `short` and a `pdf` field, e.g. froleyks.de/publications/cav25 -> the PDF.
module Jekyll
  class ShortLinksGenerator < Generator
    safe true
    priority :low

    def generate(site)
      scholar = site.config['scholar'] || {}
      bib = File.join(site.source, scholar['source'] || '_bibliography', scholar['bibliography'] || 'papers.bib')
      return unless File.exist?(bib)

      seen = {}
      BibTeX.open(bib).entries.each_value do |entry|
        next unless entry.field?(:short) && entry.field?(:pdf)

        short = entry[:short].to_s.strip
        pdf = entry[:pdf].to_s.strip
        raise "Duplicate short link '#{short}' (#{seen[short]}, #{entry.key})" if seen[short]
        seen[short] = entry.key

        target = pdf.include?('://') ? pdf : "#{site.config['baseurl']}/assets/pdf/#{pdf}"
        target = target.gsub(' ', '%20')

        page = PageWithoutAFile.new(site, site.source, "publications/#{short}", 'index.html')
        page.content = <<~HTML
          <!DOCTYPE html>
          <html lang="en">
            <head>
              <meta charset="utf-8">
              <title>Redirecting…</title>
              <link rel="canonical" href="#{target}">
              <meta http-equiv="refresh" content="0; url=#{target}">
              <meta name="robots" content="noindex">
              <script>location.replace(#{target.to_json});</script>
            </head>
            <body><a href="#{target}">#{target}</a></body>
          </html>
        HTML
        page.data['layout'] = nil
        page.data['sitemap'] = false
        site.pages << page
      end
    end
  end
end
