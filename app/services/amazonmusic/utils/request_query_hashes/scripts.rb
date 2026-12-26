module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Scripts < AmazonMusic::Base
        THREADS_COUNT = 8
        IDLE_SECONDS = 0.01

        def call
          data
        end

        private

        def data
          @scripts_data = {}
          @known_links = Set.new
          @pending_links = page_links.select { |link| @known_links.add?(link) }
          @active_links_count = 0
          @mutex = Mutex.new

          raise not_found_error if @pending_links.empty?

          Array.new(THREADS_COUNT) do
            Thread.new { process_links }
          end.each(&:join)

          @scripts_data
        end

        def page_links
          AmazonMusic::Utils::RequestQueryHashes::Links.call(
            base_url: page_url,
            text: page_text,
            is_html: true
          )
        end

        def page_url
          @args[:page_url] || "#{WEB_BASE_URL}/"
        end

        def page_text
          AmazonMusic::Utils::RequestQueryHashes::Page.call(
            page_url: @args[:page_url]
          )
        end

        def process_links
          while (link = next_link)
            process_link(
              link:
            )
          end
        end

        def next_link
          loop do
            link = take_link

            return link if link
            return if finished?

            sleep(IDLE_SECONDS)
          end
        end

        def take_link
          @mutex.synchronize do
            @pending_links.shift.tap do |link|
              @active_links_count += 1 if link
            end
          end
        end

        def finished?
          @mutex.synchronize do
            @pending_links.empty? &&
              @active_links_count.zero?
          end
        end

        def process_link(
          link:
        )
          script_text = response_text(link:)

          return if script_text.lstrip.start_with?('<')

          save_script(
            link:,
            script_text:,
            new_links: script_links(link:, script_text:)
          )
        rescue Faraday::Error
          nil
        ensure
          @mutex.synchronize do
            @active_links_count -= 1
          end
        end

        def response_text(
          link:
        )
          AmazonMusic::Utils::RequestQueryHashes::Response.call(
            url: link
          )
        end

        def script_links(
          link:,
          script_text:
        )
          AmazonMusic::Utils::RequestQueryHashes::Links.call(
            base_url: link,
            text: script_text
          )
        end

        def save_script(
          link:,
          script_text:,
          new_links:
        )
          @mutex.synchronize do
            @scripts_data[link] = script_text

            new_links.each do |new_link|
              @pending_links << new_link if @known_links.add?(new_link)
            end
          end
        end
      end
    end
  end
end
