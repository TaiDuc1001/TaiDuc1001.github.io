require "active_support/all"
require 'nokogiri'
require 'open-uri'

module Helpers
  extend ActiveSupport::NumberHelper
end

module Jekyll
  class GoogleScholarCitationsTag < Liquid::Tag
    Citations = {}
    LoadedProfiles = {}

    def initialize(tag_name, params, tokens)
      super
      splitted = params.split(" ").map(&:strip)
      @scholar_id = splitted[0]
      @article_id = splitted[1]
    end

    def load_profile(scholar_id)
      return if LoadedProfiles[scholar_id]

      LoadedProfiles[scholar_id] = true
      profile_url = "https://scholar.google.com/citations?user=#{scholar_id}&hl=en&pagesize=100"
      doc = Nokogiri::HTML(URI.open(profile_url, "User-Agent" => "Mozilla/5.0", open_timeout: 5, read_timeout: 5))

      rows = doc.css("tr.gsc_a_tr")
      if rows.empty?
        LoadedProfiles[scholar_id] = :failed
        return
      end

      rows.each do |row|
        link = row.at_css("a.gsc_a_at")
        next unless link && link["href"]

        match = link["href"].match(/citation_for_view=#{Regexp.escape(scholar_id)}:([^&]+)/)
        next unless match

        aid = match[1]
        cites_text = row.at_css("td.gsc_a_c a.gsc_a_ac")&.text.to_s.strip
        count = cites_text.empty? ? 0 : cites_text.gsub(",", "").to_i
        Citations["#{scholar_id}:#{aid}"] = Helpers.number_to_human(
          count,
          format: "%n%u",
          precision: 2,
          units: { thousand: "K", million: "M", billion: "B" }
        ).to_s
      end
    rescue Exception => e
      LoadedProfiles[scholar_id] = :failed
      puts "Error fetching Google Scholar profile #{scholar_id}: #{e.class} - #{e.message}"
    end

    def render(context)
      article_id = context[@article_id.strip].to_s.strip
      scholar_id = context[@scholar_id.strip].to_s.strip
      cache_key = "#{scholar_id}:#{article_id}"

      return Citations[cache_key] if Citations.key?(cache_key)

      load_profile(scholar_id)
      return Citations[cache_key] if Citations.key?(cache_key)
      if LoadedProfiles[scholar_id] == :failed
        Citations[cache_key] = "N/A"
        return "N/A"
      end

      article_url = "https://scholar.google.com/citations?view_op=view_citation&hl=en&user=#{scholar_id}&citation_for_view=#{scholar_id}:#{article_id}"

      begin
        sleep(rand(1.5..3.5))
        doc = Nokogiri::HTML(URI.open(article_url, "User-Agent" => "Ruby/#{RUBY_VERSION}"))
        citation_count = 0

        description_meta = doc.css('meta[name="description"]')
        og_description_meta = doc.css('meta[property="og:description"]')

        if !description_meta.empty?
          cited_by_text = description_meta[0]["content"]
          matches = cited_by_text.match(/Cited by (\d+[,\d]*)/)
          citation_count = matches[1].sub(",", "").to_i if matches
        elsif !og_description_meta.empty?
          cited_by_text = og_description_meta[0]["content"]
          matches = cited_by_text.match(/Cited by (\d+[,\d]*)/)
          citation_count = matches[1].sub(",", "").to_i if matches
        end

        citation_count = Helpers.number_to_human(
          citation_count,
          format: "%n%u",
          precision: 2,
          units: { thousand: "K", million: "M", billion: "B" }
        ).to_s
      rescue Exception => e
        citation_count = "N/A"
        puts "Error fetching citation count for #{article_id}: #{e.class} - #{e.message}"
      end

      Citations[cache_key] = citation_count
      citation_count
    end
  end
end

Liquid::Template.register_tag('google_scholar_citations', Jekyll::GoogleScholarCitationsTag)
