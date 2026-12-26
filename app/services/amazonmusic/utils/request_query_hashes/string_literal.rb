module AmazonMusic
  module Utils
    class RequestQueryHashes
      class StringLiteral < AmazonMusic::Base
        QUOTES = %w[" ' `].freeze
        ESCAPE_REGEXP = /\\(u\{\h+\}|u\h{4}|x\h{2}|\r\n|.)/m
        CODE_POINT_REGEXP = /\A(?:u\{(\h+)\}|u(\h{4})|x(\h{2}))\z/
        ESCAPES_DATA = {
          'n' => "\n",
          't' => "\t",
          'r' => "\r",
          'b' => "\b",
          'f' => "\f",
          'v' => "\v",
          '0' => "\0",
          "\n" => '',
          "\r\n" => ''
        }.freeze

        def call
          check_args

          return if opening_index.nil?
          return if template_with_substitutions?

          data
        end

        private

        def required_args
          %i[
            text
            position
          ]
        end

        def data
          {
            value: unescaped_value,
            closing_index:
          }
        end

        def opening_index
          return @opening_index if defined?(@opening_index)

          @opening_index = find_opening_index
        end

        def find_opening_index
          index = position

          while index.positive?
            index -= 1

            return index if quote_at?(index:)
          end

          nil
        end

        def quote_at?(
          index:
        )
          QUOTES.include?(text[index]) &&
            text[index - 1] != '\\'
        end

        def closing_index
          @closing_index ||= find_closing_index
        end

        def find_closing_index
          index = position

          while index < text.length
            if text[index] == '\\'
              index += 2

              next
            end

            break if text[index] == quote

            index += 1
          end

          index
        end

        def quote
          text[opening_index]
        end

        def raw_value
          @raw_value ||= text[(opening_index + 1)...closing_index]
        end

        def template_with_substitutions?
          quote == '`' && raw_value.include?('${')
        end

        def unescaped_value
          raw_value.gsub(ESCAPE_REGEXP) do
            escape_value(
              escape: Regexp.last_match(1)
            )
          end
        end

        def escape_value(
          escape:
        )
          code_point_match = escape.match(CODE_POINT_REGEXP)

          return ESCAPES_DATA.fetch(escape, escape) if code_point_match.nil?

          [
            code_point_match.captures.compact.first.hex
          ].pack('U')
        end

        def text
          @args[:text]
        end

        def position
          @args[:position]
        end
      end
    end
  end
end
